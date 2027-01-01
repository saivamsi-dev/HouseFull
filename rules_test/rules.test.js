import { after, before, beforeEach, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails as no,
  assertSucceeds as ok,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { get, ref, remove, serverTimestamp, set, update } from 'firebase/database';

const now = serverTimestamp();
const ROOM = 'rooms/K7M2QX';
const at = (p) => `${ROOM}/${p}`;
let env;
const as = (uid) => env.authenticatedContext(uid).database();
const admin = (fn) => env.withSecurityRulesDisabled((c) => fn(c.database()));

const player = (uid, extra = {}) => ({ uid, name: uid, photo: '', connected: true, ...extra });
const meta = (extra = {}) => ({ hostSlot: 'p0', status: 'lobby', createdAt: now, seconds: 7, tickets: 1, ...extra });
const room = (uid) => ({ meta: meta(), players: { p0: player(uid) } });
const live = (extra = {}) => ({ by: 'p0', n: 0, called: '', at: now, over: false, ...extra });
const game = (l = live()) => ({ id: 'g1', tickets: { p0: '1,2', p1: '3,4' }, live: l });
const ago = (ms) => Date.now() - ms;
const two = { p0: player('ann'), p1: player('bob') };

const lobby = () => admin((db) => set(ref(db, ROOM), { meta: meta(), players: two }));
const playing = (l) => admin((db) => set(ref(db, ROOM), {
  meta: meta({ status: 'playing' }), players: two, game: game(l),
}));

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-housefull',
    database: { host: '127.0.0.1', port: 9000, rules: readFileSync('../database.rules.json', 'utf8') },
  });
});
beforeEach(() => env.clearDatabase());
after(() => env.cleanup());

test('reading needs sign-in, and rooms cannot be listed', async () => {
  await lobby();
  await no(get(ref(env.unauthenticatedContext().database(), ROOM)));
  await no(get(ref(as('ann'), 'rooms')));
  await ok(get(ref(as('zed'), ROOM)));
});

test('creating a room, only for yourself', async () => {
  await no(set(ref(as('bob'), ROOM), room('ann')));
  await no(set(ref(as('ann'), ROOM), { meta: meta(), players: two }));
  await no(set(ref(as('ann'), ROOM), { ...room('ann'), meta: meta({ seconds: 1 }) }));
  await ok(set(ref(as('ann'), ROOM), room('ann')));
  await no(set(ref(as('bob'), ROOM), room('bob')));
});

test('there are 20 seats, each taken once, and only in the lobby', async () => {
  await lobby();
  await no(set(ref(as('cat'), at('players/p1')), player('cat')));
  await no(set(ref(as('cat'), at('players/p20')), player('cat')));
  await ok(set(ref(as('cat'), at('players/p19')), player('cat')));
  await no(set(ref(as('cat'), at('players/p1/name')), 'rude'));
  await playing();
  await no(set(ref(as('cat'), at('players/p2')), player('cat')));
});

test('only the host sets up and starts the game', async () => {
  await lobby();
  const start = { 'meta/status': 'playing', game: game() };
  await no(set(ref(as('bob'), at('meta/seconds')), 5));
  await ok(set(ref(as('ann'), at('meta/seconds')), 5));
  await no(set(ref(as('ann'), at('meta/tickets')), 4));
  await ok(set(ref(as('ann'), at('meta/tickets')), 3));
  await no(update(ref(as('bob'), ROOM), start));
  await no(update(ref(as('ann'), ROOM), { ...start, game: game(live({ wins: { house: 'p0' } })) }));
  await ok(update(ref(as('ann'), ROOM), start));
  await no(set(ref(as('ann'), at('meta/seconds')), 10));
});

test('numbers come one at a time, and not too early', async () => {
  const old = ago(8000);
  const next = (extra = {}) => live({ by: 'p1', n: 2, called: '5,90,', ...extra });
  await playing(live({ n: 1, called: '5,', at: ago(2000) }));
  await no(set(ref(as('bob'), at('game/live')), next()));
  await playing(live({ n: 1, called: '5,', at: old }));
  await no(set(ref(as('zed'), at('game/live')), next()));
  await no(set(ref(as('bob'), at('game/live')), next({ by: 'p0' })));
  await no(set(ref(as('bob'), at('game/live')), next({ called: '6,90,' })));
  await no(set(ref(as('bob'), at('game/live')), next({ n: 3, called: '5,90,7,' })));
  await no(set(ref(as('bob'), at('game/live')), next({ at: old })));
  await ok(set(ref(as('bob'), at('game/live')), next()));
});

test('claims are for yourself, and a prize stays won', async () => {
  const old = ago(1000);
  const base = { n: 1, called: '5,', at: old };
  await playing(live(base));
  const claim = (uid, extra) => set(ref(as(uid), at('game/live')), live({ ...base, ...extra }));
  await no(claim('bob', { by: 'p1', wins: { top: 'p0' } }));
  await no(claim('bob', { by: 'p1', blocked: { p0: 90 } }));
  await no(claim('bob', { by: 'p1', over: true }));
  await ok(claim('bob', { by: 'p1', wins: { top: 'p1' } }));
  await no(claim('ann', { wins: { top: 'p0' } }));
  await no(claim('ann', { wins: { corners: 'p0' } }));
  await ok(claim('ann', { wins: { top: 'p1' }, blocked: { p0: 4 } }));
  await ok(claim('ann', { wins: { top: 'p1', house: 'p0' }, over: true }));
  await no(claim('bob', { by: 'p1', wins: { top: 'p1', house: 'p0', corners: 'p1' }, over: true }));
});

test('only the host starts over, and only after the end', async () => {
  const again = { 'meta/status': 'lobby', game: null, chat: null };
  await playing();
  await no(update(ref(as('ann'), ROOM), again));
  await playing(live({ over: true, wins: { house: 'p1' } }));
  await no(update(ref(as('bob'), ROOM), again));
  await ok(update(ref(as('ann'), ROOM), again));
});

test('the host changes only after the old one is gone for 30 seconds', async () => {
  await playing();
  const host = (v) => set(ref(as('bob'), at('meta/hostSlot')), v);
  await no(host('p1'));
  const gone = (ms) => admin((db) => update(ref(db, at('players/p0')), { connected: false, seenAt: ago(ms) }));
  await gone(5000);
  await no(host('p1'));
  await gone(31000);
  await ok(host('p1'));
});

test('chat is signed with your own seat', async () => {
  await lobby();
  await no(set(ref(as('bob'), at('chat/m1')), { slot: 'p0', text: 'hi', at: now }));
  await ok(set(ref(as('bob'), at('chat/m1')), { slot: 'p1', text: 'hi', at: now }));
  await no(remove(ref(as('bob'), at('chat/m1'))));
});

test('scores are private, and within limits', async () => {
  const mine = (uid, points) =>
    set(ref(as(uid), 'users/ann/results/g1'), { points, house: true, at: now });
  await ok(mine('ann', 100));
  await no(mine('ann', 101));
  await no(mine('bob', 10));
  await no(get(ref(as('bob'), 'users/ann')));
});
