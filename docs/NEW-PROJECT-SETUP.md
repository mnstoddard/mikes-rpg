# Starting the new Emberfall project

A checklist for moving Emberfall into a fresh Claude project, so the new project starts tidy and
knows the rules from day one. `CLAUDE.md` (in the top folder) holds the rules every Claude session
reads by itself; this page is the setup around it.

## 1. Make the project

1. On claude.ai, make a new project called **Emberfall**.
2. Add the repository **mnstoddard/mikes-rpg** to it (Project settings, Resources).
3. Paste this into the project instructions:

   > Mike is new to coding and GitHub; explain steps simply. Follow CLAUDE.md in the repository:
   > it has the standing rules (merge tested PRs into main yourself, a version number and history
   > entry for every update, keep the Emberfall Wiki current, original designs only).
   > The Emberfall Wiki is the source of truth for the story and the game's facts.

4. If you'd like Claude to remember things between threads, turn memory on in your Claude settings.

## 2. Links to keep

These pages are all private to you and keep working from any project. Pin the ones you use most.

| Page | What it's for |
|---|---|
| Emberfall Wiki: https://claude.ai/artifact/VCLVMsiJ1uVzdFApngjWJP | The story and every game fact. Source of truth. |
| Report Review: https://claude.ai/artifact/GqZQDWpit2ssmcHhrysyZ4 | 🐞 reports and the version history. |
| Emberfall Story Map: https://claude.ai/artifact/RpWgTDB582yq5suEYVtz3D | What the player believes vs the truth, act by act, plus open story questions. |
| Emberfall app (Godot) plan: https://claude.ai/artifact/CUHZYVd52DrbLdnsmsu6f6 | The plan for the app version. |
| Emberfall Art Style: https://claude.ai/artifact/DJdEXgjjFuyhtexGELLGPg | The art rules for the app. |
| Emberfall Cast: https://claude.ai/artifact/XP4tW2uEGFNmrsQHcp47t1 | The people. |
| Lifelike Heroes: https://claude.ai/artifact/4GXFZAvRe1oHJkKr1vY3Uy | The character look and motions. |
| Embervale World Map: https://claude.ai/artifact/4ZB8bugesvk7SgEzFUndZz | The map of the land. |

The **Emberfall Lore Bible** page (from 25 November) is older than the wiki. Use the wiki instead;
anything in the lore bible that the wiki disagrees with is out of date.

## 3. Files from the old project

Everything the game needs is in the repository, so nothing has to be copied. The old project's shared
folder has some leftovers that are **not** needed any more:

- `rpg/` and `rpg-prototype.zip`: the very first prototype, before it went on GitHub.
- `godot-art/`: an early copy of the Godot textures and materials. The newer ones are in the
  repository under `godot/`.
- `3d/render-preview-steps.md`: steps for an old 3D preview site.
- The screenshots in the top folder (`fishing.png`, `mining.png` ...) and the older
  `character-creator/lifelike-v*.png` pictures: progress shots from earlier updates.

## 4. Working well in the new project

- **One thread per goal** ("Build the Act 2 Arrival quests", "Fix the Safari login"). Small threads
  finish faster and are easier to find again.
- **Story first, then the wiki, then the game.** Settle a story idea in the wiki (or the Story Map's
  open questions), then build it. That keeps the game and the lore matching.
- **Use the 🐞 button** in the game for bugs and change ideas. They go to Report Review with a
  screenshot, and each fix names the report it closed.
- **One version per pull request.** Every update that goes live gets the next number, so the history
  shows exactly what changed when.
- **The Render move:** follow `docs/RENDER-SWITCH.md` to put the live game on the `emberfall` service.
