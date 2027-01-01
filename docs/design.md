# HouseFull: design

Date: 2027-01-02. Status: approved by the owner in chat.

Items marked **(my call)** were not discussed and are easy to change.

## What it is

Live Tambola with friends in the browser. Sign in with Google, open a room, share the
link. Numbers are called aloud with funny Tinglish lines. It must feel lively: a sound
and a movement for every action, and a race to claim.

Never: real money, betting, or anything that looks like it.

## Look

The "HOUSE FULL" board outside a single-screen theatre **(my call)**: red curtain, chasing
bulbs, and Tambola tickets drawn as old coloured cinema tickets that you stamp.

## Approaches considered

| Choice | Picked | Why not the other |
|---|---|---|
| Own site or inside Ludo Adda | Own site | Own name, look and link |
| Flutter like Ludo, or a plain web app | Flutter | Login, rooms and install guide already work there |
| Own Firebase project or Ludo's | Ludo's (`ludo-ec2e0`) | Same login and player name, no new setup |
| Server draws numbers, or players' devices | Players' devices | A server needs a paid plan |

## Rules

- 2 to 20 players. The host picks 1 to 3 tickets each and the speed: 10, 7 or 5 seconds.
- A ticket has 3 rows of 9. Each row has 5 numbers. Every column has 1 to 3 numbers,
  rising downwards: 1-9, 10-19, ... 80-90.
- Players tap called numbers to stamp them. Uncalled numbers cannot be stamped.
- The first correct claim wins each prize. All numbers must be on one ticket.

| Prize | Needs | Points |
|---|---|---|
| Early Five | Any 5 numbers | 10 |
| Four Corners | First and last number of the top and bottom rows | 10 |
| Top, Middle, Bottom Line | All 5 numbers of that row | 15 each |
| House Full | All 15 numbers | 35 |

- A prize can be claimed any time after its numbers are called, until someone takes it
  **(my call)**.
- A wrong claim is a **bogey**: no claims until 3 more numbers are called.
- If the numbers were called but not stamped, the player is told so, without a penalty
  **(my call)**.
- The game ends at House Full, or 30 seconds after the 90th number **(my call)**.

## Online

- Rooms, codes, host handover and presence work as in Ludo Adda.
- The host's device draws each number. If it is silent, another player's device steps in.
- Every call and claim is a database transaction, so two people cannot win one prize.
- Leaving mid-game keeps the seat: opening the link again returns to the same tickets.
- Accepted trade-off: a technical player could cheat, because no server checks the draw.

## Data

Everything is under `housefull/` in Ludo's database, except the player's name, which both
games share at `users/{uid}/name`.

- `housefull/rooms/{code}/meta`: hostSlot, status, createdAt, seconds, tickets
- `housefull/rooms/{code}/players/{slot}`: uid, name, photo, connected, seenAt
- `housefull/rooms/{code}/game`: id, tickets/{slot}, live
- `housefull/rooms/{code}/game/live`: by, n, called, at, wins, blocked, over
- `housefull/rooms/{code}/chat`
- `housefull/users/{uid}`: currentRoom, results

A Firebase database has one rules file, so the rules stay in `LUDO/database.rules.json`.
