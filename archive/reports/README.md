# Report Review gallery

- Gallery (Artifact, private to Mike): https://claude.ai/artifact/GqZQDWpit2ssmcHhrysyZ4
  - Source: report-review.html in this folder. db collections: `reports/<site>-<id>` (Claude writes),
    `reviews/<same key>` = { decision: "implement" | "defer" | "reject" | null, note, updatedAt } (Mike writes).
  - Screenshots go in the artifact's asset store; the report doc's `shot` field holds the asset url.
- Reports live on the game server: https://mikes-rpg.onrender.com/admin/api/reports (Basic auth, any username,
  password = ADMIN_PASSWORD on Render, copy in `.gallery-key` here). Screenshots: /admin/reports/<id>/screenshot.
- The cloud container can't reach onrender.com. Fetch from the Claude browser pane on Mike's computer:
  open https://mikes-rpg.onrender.com/health, then run fetch() with the Authorization header in javascript_tool.
- "Build the next update" = read `reviews` where decision == "implement", use Mike's notes, then mark those
  reports done on the server (POST /admin/api/reports/<id> {status:"done"}).
- Screenshots (Mike OK'd this, 2026-11-23): in the browser pane, fetch /admin/reports/<id>/screenshot with the auth
  header and click a download link named mikes-rpg-report-<id>.jpg (lands in C:\Users\mnsto\Downloads).
  Request folder access to ~/Downloads, device_stage_files it, copy into reports/screenshots/report-<id>.jpg,
  upload a scratchpad copy as an artifact asset, set the report doc's `shot` to the /_blob/ url, then delete
  the Downloads copy (Mike asked for that). Only touch mikes-rpg-report-*.jpg files.
- Updates / version history (Mike asked to keep this going for every update, 2026-11-23):
  - In the repo: add the new version at the TOP of `shared/version.ts` UPDATES and `CHANGELOG.md`
    (each update +0.1: 0.3, 0.4...; 1.0 is reserved for the Steam release).
  - In the gallery db: `updates/v0-<n>` = { version, order, date, title, changes: [{ text, reports: ["main-<id>"] }] },
    and set `fixedIn: "<version>"` on each fixed report doc. Then mark those reports done on the server.

Note: the browser pane saves each download as a uuid-named .tmp file in Downloads (not the given name). Match each file to its report by exact byte size, then delete only those files after copying.
