# Emberfall: notes for Claude

Emberfall is Mike's online fantasy RPG. One game server, two ways to play: a light web game
(three.js, in the browser) and the Emberfall app (Godot, for Windows, Mac, iPhone, iPad and Android).
Both log in to the same accounts and play in the same world together.

Read this before every task. These are Mike's standing rules.

## How to work with Mike

- **Mike is new to coding and GitHub.** Explain steps simply, in plain words, one step at a time.
  Say what a command does before asking him to run it. No jargon without a one-line explanation.
- **Merge tested pull requests into `main` yourself.** Don't ask Mike to click Merge. Render
  auto-deploys `main` to the live game a few minutes later, so test first (see "Before you merge").
  Keep doing this until Mike says otherwise.
- **Original designs only.** Every name, character, place, monster, item, story beat and piece of
  art is our own. Don't copy or closely imitate another game's names, art, music, maps or story,
  even renamed.
- Lead replies with the result. Show pictures (screenshots, gallery pages) when something looks
  different, because Mike judges by eye.

## Every update: version number + history

Every change that goes live gets the **next version number** (each update adds 0.1: 0.25, 0.26 ...
0.99; **1.0 is saved for the finished game on Steam**).
The web game and the app share **one** version number.

In the same pull request:

1. Add an entry at the **top** of `UPDATES` in `shared/version.ts` (`GAME_VERSION` follows it).
   Put the 🐞 report numbers each change came from in `reports: [12, 15]`.
2. Add the same entry at the top of `CHANGELOG.md`, in words for people.
3. Title the PR `Version 0.NN: <short title>`.
4. After merging, add the update to the **Report Review** page's version history
   (https://claude.ai/artifact/GqZQDWpit2ssmcHhrysyZ4, database collection `updates`, document id
   `v0-NN`, fields `version`, `date`, `title`, `order` (the NN as a number), `changes: [{text, reports}]`,
   where `reports` holds report keys like `main-12`). Mark the fixed reports there with `fixedIn`.

Other threads work at the same time. Check `main` and open PRs for the newest version just before
merging, and take the next free number.

## The wiki is the source of truth

The **Emberfall Wiki** (https://claude.ai/artifact/VCLVMsiJ1uVzdFApngjWJP) is where the lore and the
game's facts are kept consistent. Any change to mechanics, items, skills, spells, monsters, quests,
people, places or lore **also updates the matching wiki pages in the same PR**:

- Game facts (items, monsters, skills, quests, shops, books, version history) are read from `shared/`
  automatically. Run `npm run wiki` to rebuild `wiki/emberfall-wiki.html`.
- Lore, places, factions and people are hand-written in `wiki/pages/*.md` (format in `wiki/README.md`).
- When a name changes, change it in the game and the wiki together, and add the old name to the
  Names page. Code ids keep their old spelling so saved games keep working.
- After merging, republish `wiki/emberfall-wiki.html` to the **same** wiki link.

Check new story or world ideas against the wiki before writing them, and don't bring back old story
elements the wiki no longer has.

## Where things live

| Folder / file | What it is |
|---|---|
| `shared/` | The game's rules and data, used by the server, the web game and (via export) the app: world map, items, skills, quests, NPCs, lore, `version.ts`. Change game content here. |
| `server/` | The game server (Node + Colyseus). `WorldRoom.ts` runs the world. `jsonGateway.ts` is the `/json` door the Godot app uses. Admin pages: `/admin/reports`, `/admin/logins`, `/admin/crashes`. |
| `client3d/` | The web game (three.js). Also builds the galleries (`npm run gallery`, `gallery:armor` ...). |
| `client/` | The older 2D web game (shown only if Render's `CLIENT=2d` is set). |
| `godot/` | The Emberfall app (Godot 4.7). `scripts/app/` is the game client, `assets/` the textures, materials and characters, `art/style-guide.json` the art rules, `data/world.json` the exported world. See `godot/README.md`. |
| `tools/` | Checks and helpers: `reach-check.ts`, `check-world.ts`, `playtest.ts`, `json-door-test.mjs`, `export-godot-data.ts`, `godot-art/`. |
| `wiki/` | The Emberfall Wiki: `pages/*.md`, `build.ts`, built `emberfall-wiki.html`. |
| `archive/` | Files saved from the old Claude project (Lifelike Heroes source, Story Map builder, Report Review page, sound candidates, screenshots). See `archive/README.md`. Not part of the game. |
| `docs/` | `DESIGN.md` (the mechanics design and the reasons behind it), `AUDIO-CREDITS.md`, `RENDER-SWITCH.md` (moving the live game to the `emberfall` Render service), `NEW-PROJECT-SETUP.md` (setting up a Claude project for Emberfall). The story lives in the wiki, not here. |
| `CHANGELOG.md`, `shared/version.ts` | The version history. |
| `render.yaml` | The Render service (still `mikes-rpg` until the move to `emberfall` in `docs/RENDER-SWITCH.md` is done): free web service, auto-deploys `main`. Secrets `DATABASE_URL` and `ADMIN_PASSWORD` are set in the Render dashboard, never in code. |

Galleries and review pages Mike uses (published privately on claude.ai, always republish to the same
link): Report Review, Emberfall Wiki, Emberfall Story Map, Emberfall Cast, Emberfall Art Style,
Emberfall Materials, Lifelike Heroes, Scenery Workshop, Item Forge, and the web game's Tree, Ore,
Weapon, Armor, Items, Food, Monster and Environment galleries.

## The two versions share one server

- Game content lives once, in `shared/`. The web game imports it directly. The app gets it from
  `godot/data/*.json`, made by `cd server && npx tsx ../tools/export-godot-data.ts`. Re-run the
  export whenever the map or world data changes, and commit the result.
- The app talks to the server through the `/json` door. The server treats app and web players the
  same, so rules are written once, on the server.
- When a change only affects one version, say so in the version entry ("Nothing changes in the web game").

## Before you merge

Run what fits the change, and fix failures before merging:

- `npm run typecheck` (always, for any TypeScript change).
- `npm run build` (anything in `client3d/`, `client/` or `shared/`).
- `npx tsx tools/reach-check.ts` and `npx tsx tools/check-world.ts` (map, doors, NPCs, quests).
- Story or quest changes: start the server (`cd server && PORT=2567 npx tsx src/index.ts`), then
  `npx tsx tools/playtest.ts prologue`.
- Server door or app changes: `node tools/json-door-test.mjs` with the server running.
- Visual changes: take screenshots (Chromium and Playwright are installed in cloud sessions) and show them.

## Running it on Mike's PC (Windows)

- Code syncs with **GitHub Desktop**: Fetch origin, then Pull, to get the newest `main`.
- Web game: `npm install` once, then `npm run dev`, open http://localhost:5174.
- App: open **Godot 4.7**, Import `godot/project.godot`, press Play. To test against a local server,
  type `ws://localhost:2567/json` as the server on the login screen.
