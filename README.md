# HouseFull

Live Tambola with friends in the browser, with Tinglish number calls. Sign in with Google,
create a room, share the link.

- Design and rules of the game: `docs/design.md`
- Game rules in code: `lib/engine/tambola.dart`
- Number calls, easy to edit: `lib/engine/calls.dart`
- Sounds and the caller's voice: `web/housefull.js`

It has its own Firebase project, `housefull-tambola`. The database rules are in
`database.rules.json` and their tests in `rules_test` (run `npm install` there once).

## Test

```
flutter analyze
flutter test
cd rules_test && npm test
```

## Play locally with fake players

```
cd rules_test && npm run emulators
flutter build web --no-wasm-dry-run -o build/web_emulator --dart-define=EMULATOR=true
node tool/serve.mjs build/web_emulator 5070
```

Open `http://localhost:5070/?as=Ravi` and `http://localhost:5070/?as=Sita` in two tabs.

## Publish

Every push to `main` on GitHub goes live at https://housefull-psi.vercel.app through Vercel.

- Rules changed? Publish them: `rules_test/node_modules/.bin/firebase deploy --only database`
- New web address? Add it in Firebase under Authentication > Settings > Authorized domains.
