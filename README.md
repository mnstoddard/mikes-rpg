# Emberfall

Mike's online fantasy RPG. Rules for working on it are in `CLAUDE.md`; the story and every
game fact are in the Emberfall Wiki (`wiki/`).

Players click a tile to walk there, and everyone connected sees each other move.
The server is authoritative: clients only say "I want to walk to this tile",
and the server finds the path (A*) and moves players one tile per 600ms tick.

## Run it on your computer

1. Install **Node.js 22 LTS** from https://nodejs.org (the big green button).
2. Open a terminal in this folder (on Windows: right-click the folder → "Open in Terminal").
3. Run once:  `npm install`
4. Run:       `npm run dev`  (the 3D game; `npm run dev:2d` runs the older 2D game on port 5173)
5. Open http://localhost:5174 in two browser tabs, click **Create account** in each
   (pick any username and a password of 6+ characters), and click around.

Other people on your home Wi-Fi can join too: the terminal prints a "Network" address
like `http://192.168.1.20:5174`; open that on their device.

## Controls

- **Walk / chop:** click or tap a tile or a tree.
- **Zoom:** pinch with two fingers, scroll the mouse wheel, or use the + / − buttons (top right). Your zoom is remembered.
- **Quests / Skills / Inventory:** the 📜, 📊 and 🎒 buttons (bottom right) open each panel; tap again to close. On phones they start closed so they don't cover the map.
- **Messages:** tap the message box (bottom left) to see every message since you logged in, with times.
- **Settings:** the ⚙️ button (top right, under the zoom buttons) lets you change your name (it's your login too), your password (needs the old one) and your character's colour, or **Sign out**.
- **Moving and sorting your bag:** drag an item onto another slot to swap them (a slot of several axes moves together) (mouse or finger; a short tap still opens the item). The ⇅ button at the top left of the inventory sorts it: tools, weapons, armor, food, potions, bars, logs, ore, fish, then everything else. Locks and uses left move with the item.

## How the game plays

Everything about how the game works (skills, combat, quests, items, shops, the Tithe ...) is in the
**Emberfall Wiki**, built from the game's own code so it's always current. See the last section.

## 🐞 Reporting bugs and noting changes

While playing, tap the 🐞 button (top right, under ⚙️). It takes a screenshot of
the game exactly as it is, then asks for a note: pick **Bug** or **Change idea**,
type what happened or what should change, and tap **Send**. The server adds who
you are, where you're standing, the game version, your recent messages and any
recent errors, and stores it all in the database.

To read them, open `/admin/reports` on the game's address (for example
`https://<your-game>.onrender.com/admin/reports`). It asks for a password: any
username, and the password is the `ADMIN_PASSWORD` set in the Render dashboard
(Environment tab). Tick reports off with **Mark done**. The same list as JSON is at
`/admin/api/reports?status=new`. Other clients (like the 3D game) send reports the
same way: see the top of `server/src/reports.ts`.

## 🔑 Login log (admin only)

The server writes down every login: who, when, whether it was a brand-new account or
a wrong password, what kind of device (e.g. "Chrome on Windows"), and when they left
(so you can see how long they played). Open `/admin/logins` on the game's address
(the same `ADMIN_PASSWORD` as the reports page; there's a link at the top of each page).
**Every login** lists them newest first; **By player** shows each player's last login,
number of logins and total time played. Anyone playing right now is listed at the top.
Lines older than a year are cleared out when the server starts. The JSON version is at
`/admin/api/logins`. See `server/src/logins.ts`.

## 💥 Crash reports (admin only)

When the game breaks, it sends a crash report by itself (`client/src/crash.ts`): an
uncaught error, the 3D drawing being lost (WebGL context lost), losing the server for
good, or the page stopping without closing (noticed the next time it opens; on an iPad
that's usually Safari running out of memory). Each has the error and stack, the version,
device, memory, what was being drawn, where the player was and the last things that
happened. The server records its own uncaught errors (and keeps running) and every start,
flagging a restart without a new deploy. Open `/admin/crashes` (same `ADMIN_PASSWORD`).
Each report says which server sent it (`live`, `dev` or `local`, from Render's branch,
or set `SERVER_NAME`). JSON at `/admin/api/crashes`. See `server/src/crashes.ts`.

## How it's laid out

The folder map is in `CLAUDE.md` ("Where things live"). In short: game rules and data in
`shared/`, the server in `server/`, the web game in `client3d/` (the older 2D game in `client/`),
the Emberfall app in `godot/`, the wiki in `wiki/`.

## Production-style run (one port)

`npm run build` then `npm start`, and open http://localhost:2567. This is how Render runs it.

## Tech

TypeScript, three.js (web game), Colyseus 0.16 (multiplayer server), Vite (dev server),
Godot 4 (the Emberfall app).

## Online on Render

`render.yaml` sets the game up as one free Render web service. Render runs
`npm ci --include=dev && npm run build` (builds the web game), then `npm start`
(the game server, which also serves the client and WebSockets on the same address).
Every push to `main` redeploys it automatically. Moving it to the new `emberfall` service:
see `docs/RENDER-SWITCH.md`. The free plan sleeps after about
15 minutes with no visitors, so the first visit after that takes ~30-60 seconds to wake.

## Versions and updates

Every update that goes live gets a version number (0.2, 0.3, ...; 1.0 is saved for the Steam
release). The list is in `shared/version.ts` and, in words, in `CHANGELOG.md`: add the new
update at the top of both. The game shows its version at the bottom of Settings, and each 🐞
report records the version it was sent from.

## The Emberfall Wiki

`wiki/` holds the team's wiki: lore, places, factions and people, plus a page for every
monster, item, skill, spell, quest, shop and book, made straight from the code in `shared/`.
It's published at https://claude.ai/artifact/VCLVMsiJ1uVzdFApngjWJP (private to Mike).

**Every update that changes the world updates the wiki in the same pull request:** run
`npm run wiki` (game pages rebuild themselves), edit or add the story pages in `wiki/pages/`,
commit `wiki/emberfall-wiki.html`, and republish it to the same link. See `wiki/README.md`.
