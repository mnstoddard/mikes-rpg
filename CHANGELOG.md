# Mike's RPG updates

Each update gets a version number. The newest is at the top. The game shows its version at the
bottom of Settings, and every 🐞 report records which version it came from. The same list lives
in `shared/version.ts` (the game reads it from there), so update both together.
Each update adds 0.1 to the number. Version 1.0 is saved for the finished game on Steam.

## 0.33 · 28 November 2026 · Saving the project's files for the move

- Files that only lived in the old Claude project are now saved in the archive folder: the Lifelike Heroes source and body models, the Story Map builder, the Report Review page and its screenshots, every sound and music candidate, and progress pictures. archive/README.md says what each one is, so the new Emberfall project can use them.
- Nothing changes in the web game or the app.

## 0.32 · 28 November 2026 · The Cinder Creed

- Story: the old way of life is now the Cinder Creed, a philosophy rather than a people: "Give the land more than you take." Book 1 of the Four Books (Aldmera, the Old Kingdom) names it, and gives its first rule, carved over old doorways, instead of the old Tenders line.
- Wiki: new Cinder Creed page (its three tenets, how people lived it, its history, and how it ties to the Withering, Vale, the Ashbound and the Ember Seed). The Tenders page is gone (old links still find the Creed), and the Aldmera, ember, Greyspine, Mending, Ashbound, Odo, Ember Seed, History and Names pages use the Creed.
- Wiki: Wick's story has a new arc. He grew up in a Creed family, lost his way in the Circle, went along with Vale for centuries, and came back to his roots when his own land began to wither. That is what led him to the truth about the Ceremony and the Sundering War.
- Nothing else changes in how the web game or the app plays.

## 0.31 · 28 November 2026 · Lifelike creatures in the Emberfall app

- Emberfall app (Godot): all 20 creatures are remodelled to look like real animals, a little stylised so they sit next to the lifelike people. No more round cartoon heads and big eyes: real proportions, small lifelike eyes with a proper iris and pupil, and fur, feather and hair streaks in their coats.
- Town animals: a brown hen with separate tail feathers and a bobbing head, a brown rat with a bare tail, a wild boar with a heavy front, bristle ridge and tusks, and a black and white dairy cow with horns and an udder.
- Wolves are long-legged timber wolves with pale cheeks and throat and a dark saddle. The hollow wolf keeps its glowing cracks, the alpha wolf has a pale ruff, and the dire wolf a shaggy dark mane and fangs.
- Cave creatures: the giant bat has leathery wings on long fingers, big ears and fangs; spiders have a flat front body, a big hairy abdomen, eight eyes, fangs and banded legs (wolf-spider stripes on the cave spider, a red hourglass on the giant spider); the fire beetle has wing cases split down the back, jaws and feelers.
- Slime, wisp and graveyard ghost lose their cartoon smiles and blush. The bosses (Thornmother, Primeval beast, Frost Wyrm, Deep One, Dust Titan) get lifelike eyes, scales, shaggy fur or mottled skin.
- Each creature's steps now play at the speed that matches its new legs, so their feet don't skate.
- Nothing changes in the web game.

## 0.30 · 28 November 2026 · The Emberhall becomes a cathedral

- The Emberhall in the app is now a great white cathedral instead of a castle: a tall nave with a steep gold roof, side aisles with flying buttresses, a transept with rose windows at both ends, two spired towers with the Emberguard's red and gold banners on the front, a deep pointed doorway with the oak doors, and a big glowing rose window over them that is the ring-of-fire mark. The Heart's flame burns in an open lantern under a tall gold spire over the middle, and your room is at the top of the slender north-east tower, the tallest of all.
- Nothing changes in the web game yet: it still shows the older castle shape.

## 0.29 · 28 November 2026 · Who leads the Emberguard

- Keeper Tomas now explains the Emberguard the way the story has it: the ranks you earn are Initiate, Ember, Flame, Blaze and Radiant, and the Emberguard is led by the six Emberwardens (one at each great shrine) and High Keeper Aldric at the Heart Shrine. The Emberwardens are leaders, not a rank above Radiant. The wiki's Emberwardens and Keeper Tomas pages match.
- Tidying for the new project: old files that aren't needed any more were removed from the project's shared folder (the first prototype, an early copy of the app's textures, old screenshots).
- Nothing else changes in the web game or the app.

## 0.28 · 28 November 2026 · Clean-up: old story leftovers, and getting ready for the emberfall server

- Story clean-up in the wiki: Archmage Vale's page now tells the same official story as everywhere else (nobody knows why the fire woke; Wick is blamed for the Sundering War, not the Emberfall). The Sundering War, Mages' Guild and History pages match. The Wick page no longer says the plinth shows an S. The Main questline lists The Training Ground instead of the old name The Old Sweeper.
- Old story documents removed: the first story plan (the Wellspring, the Lighthall and the Lightkeepers), its quest list, and the three.js Version 1.0 plan. The wiki is the one place for the story now. The design doc uses today's names (refined emberstone and Ember trap, not soul gem and soul trap).
- In the Emberfall app's item gallery, the Tithe tonic, Ember trap potion and filled emberstone descriptions use today's names.
- Getting ready to move the live game to a new Render service called emberfall: step-by-step guide in docs/RENDER-SWITCH.md. The app already knows the old address, so once the new one is set, app players switch over by themselves. Nothing moves until the new service is running.
- New docs/NEW-PROJECT-SETUP.md: how to set up a fresh Claude project for Emberfall, the pages to keep, and which old files aren't needed. The README is shorter and points to the wiki for how the game plays.
- Nothing changes in how the web game or the app plays.

## 0.27 · 28 November 2026 · Emberhold and the Emberhall in the app

This update is for the Emberfall app (the Godot version). The web game is unchanged.

- Emberhold is built properly in the app. Every house in the town plan has stone, timber-framed or plank walls, windows with frames, shutters and flower boxes, a front door, a pitched roof (red tiles, slate, dark tiles or thatch) and chimneys. Shops you can enter get a hanging sign, a lantern and barrels by the door.
- The Emberhall looks like the castle the story describes: white walls with battlements, round corner towers with gold roofs (the north-east one tallest, with your lit window at the top), two gate towers with the Emberguard's red and gold banners, arched oak doors with gold bands, the glowing ring-of-fire mark over the door, and the Heart's flame burning on its spire.
- Around town: the bell tower, round towers and battlements on the city wall, a stone arch over each gate, the Glass River with moving water, stone banks and mooring posts, bridge walls, the Light the Way lanterns, the Extinguished statues in the garden, the Training Ground's crafting stations, and grass, flowers and bushes on the lawns.
- Inside the Emberhall: a polished marble floor, white walls with gold trim, marble columns, the Heart Shrine on a round stepped dais with a real flame, burning braziers, gold wall lamps, the Ember Circle's white statues, bookcases full of books, and embers drifting up through the air.
- Going indoors switches to warm lamplight (and caves to a dim, cool light); stepping back outside brings back Heartvale's bright sunny daylight.

## 0.26 · 28 November 2026 · A guide for building Emberfall

- New CLAUDE.md in the game's folder: the rules for how Claude builds Emberfall (simple explanations for Mike, test then merge, a version number and history entry for every update, keep the wiki current, original designs only), where every part of the game lives, and how the web game and the Emberfall app share one server, one set of game data and one version number.
- Nothing changes in the web game or the app.

## 0.25 · 28 November 2026 · Lifelike walking, people, light and ground in the Emberfall app

- Emberfall app (Godot): everyone has the new walk from the Lifelike Heroes page. Feet stay close together instead of waddling, heel then toe, knees bend, hips and shoulders turn against each other and the arms swing loosely. The steps now play at the speed people really move, so feet no longer skate, and starting and stopping eases in.
- Emberfall app: people look more real. Skin lets light soak in so it looks soft and warm, eyes are glassy, hair has strand highlights, beards are matte, cloth weave is finer, and skin no longer pokes through clothes.
- Emberfall app: townsfolk look around, chat or have a drink while standing, and turn to face you when you talk to them. People and monsters flinch when hit.
- Emberfall app: brighter, more natural sunlight. The sun comes from the side so faces and shapes have depth, light bounces off the ground, shadows are crisper, and colours are filmic instead of oversaturated.
- Emberfall app: new ground textures. Grass is thousands of single blades, dirt has pebbles and dry cracks, paths have packed gravel, sand has grains and shells, and the forest floor has leaves, needles, twigs and moss. Textures stay sharp when seen at a low angle.
- Nothing changes in the web game.

## 0.24 · 28 November 2026 · The door for the Emberfall app

- The game server now has a second way in for the coming Emberfall app (made with Godot, for Windows, Mac, iPhone, iPad and Android). App players log in with the same accounts and play in the same world as the web game, so web and app players see each other and play together. Nothing changes for the web game.
- The first test version of the app is in the godot folder: log in, walk around Emberhold and Heartvale (click, tap or W A S D), see other players, townsfolk and monsters, and talk to people.

## 0.23 · 28 November 2026 · Simpler characters far away

- Characters far from the camera are drawn with simpler shapes, so towns and the Emberhall run smoother with lots of people around. At normal camera distance a person takes about 12,000 triangles to draw instead of 30,000, and far away about 7,000. Up close (and in the Character Workshop) they're exactly as detailed as before, and from a distance they look the same.
- The stone statues in the Emberhall and the garden use the same simpler shapes when you're not near them.

## 0.22 · 27 November 2026 · Ember Hill, your room in the tower, and the first lessons reworked

- Everyone starts fresh: with 0.22 going live, every account and character (and everyone's farm plots) was erased, so all players begin again with the new opening and lessons. A copy was saved first, in case anything needs bringing back. Bug reports are kept.
- Fixed: the cobblestones and the city walls vanishing for good after you left the Emberhall. When a phone or iPad runs short of memory it throws away the game's pictures on the graphics chip; the game now notices and builds them again.
- The cobblestones are simpler: one flat painted stone pattern instead of thousands of separate stones, much lighter for an iPad.
- The Emberhall now stands on Ember Hill: a raised stone terrace with battlements, and a wide white stairway down to the plaza. The six Light the Way lanterns stand on the stairway's side walls, three each side.
- The Emberhall looks like a castle: round towers with gold roofs at the corners, two gate towers with red banners either side of the entrance, and battlements along the walls. The front door is now a pair of tall arched oak doors with gold bands, in a carved stone arch, and they swing open as you walk up.
- Your room: a door in the north-east corner of the great hall climbs the Emberhall's tall tower to your own room at the top, with a bed, a fire, books and an enchanted chest. It's the same storage as every other enchanted chest, and you can buy more space in it.
- Robes and skirts cover your legs properly when you stride: a leg lifted forward used to poke out through the cloth.
- Standing trees no longer show a line where they'll be cut.
- Inside doors dip out of the way along with the walls, and a door out of a building shows daylight behind it instead of a black hole. Walls only fade when they're actually between the camera and you, not just because they're near you.
- Keeper Lisette's Four Books are on the library shelves now, not on lecterns. The one you're on glows on its shelf and you walk over to take it down.
- The restricted section is packed with shelves, row after row, and the only way in is the iron grille gate from the library (no more door off the great hall).
- Old Maren's lesson: when your first rod breaks she explains that every tool wears down, and shows you how to throw a broken one away (🗑️ Trash in your bag). Then she lends you her good oak rod: catch her 10 more fish with it and it's yours to keep.
- Eating your first stew with full stamina: the game now tells you to catch a few fish first, to use some stamina up.
- One tool per quest: every quest gives you one tool, at full durability. Maren gives one pot, Holt and Greta no longer give spare tools, and Brann doesn't hand out tools at all (you make your own).
- Smithing: Smith Brann teaches first now (Holt and Greta come after him). At Smithing level 1 the only thing you can make is the hammer; every level unlocks one more thing, in this order: tongs (2), fishing rod (3), axe (4), pickaxe (5), dagger (6), shovel (7), pot (8), sling (9), helmet (10), boots (11), sword (12), platelegs (13), shield (14), darts (15), mace (16), spear (17), platebody (18), greatsword (20). The anvil shows what you can make, plus the next thing and the level it unlocks at.
- Woodcutting is slower to start with and steadier: no more two trees in a flash and then a long wait. Your log's Mastery matters much more: about twice as fast by Mastery 50, and a little faster again by 99.
- Tool hints say what helps instead of what hurts, with no numbers: "Chopping a tree is much faster with a hatchet."
- New Mastery upgrade in every skill's tree: 🔍 Keen eye. It shows that skill's exact odds, speeds and XP (cooking's burn chance, for example). Without it the game describes them in words.
- Running turns off when you're carrying too much, and the run button greys out until you put something down.
- Repairing works by kind now, and it's magic: everything comes from the land and holds a little ember. Any axe can mend an axe, any pickaxe a pickaxe, and so on, but a plainer one only mends a little of a better one (a bronze axe barely helps a mithril one). Mend and Repairer Oswin both use a spare of the same kind from your bag, so it's worth making extra tools to keep your best ones going.
- The cooking menu only shows what you can cook at your level, plus the next dish to look forward to. The bag side only shows ingredients that fit, and the fuel list only logs you have and can use.
- Keeper Oren walks you round the statues himself: you follow him from the king to Archmage Vale to the empty plinth and he tells the story at each one. Walking off on your own pauses the tour; talk to him again to carry on.
- The quest log has tabs: Main, Side and Completed. Tap a finished quest for a recap of what happened. Quests you haven't found yet stay hidden, and the log fits on a phone screen.
- The story, all consistent: King Aldemar held the fire back for about forty years (not one) while the Ember Circle built the shrines. Keeper Tomas names the six Emberwardens as the highest rank of all. Enchanter Vale is now Enchanter Corwen.

## 0.21 · 27 November 2026 · The Four Books, and a better first day

- A new opening scene. It starts on a wide view of the Heart Shrine. A burst of embers flies out of its flame and circles the steps, and as they fade a body of glowing light forms there and slowly turns into your character. Then Sister Celene walks over, reaches out her hand, and helps you stand.
- Getting dressed teaches one thing at a time. While you put on the robe, only the glowing 🎒 bag button works (anything else just wiggles the bag). Open it and the robe top glows; click it and the Equip button glows. Then the same for the robe skirt.
- New item pictures. Every item in your bag, gear, shops and crafting lists now shows its own 3D model from the game, lit like the Emberhall, instead of an emoji. Weapons, armor, tools, bars, logs, fish, finds, potions, gems, rings and the story's keepsakes all have one. (Ores and a few others still use their emoji for now.)
- Quest steps you can do in any order now show a checklist in the quest box, ticked as you go: the robe pieces, the two glowing marks, Brother Oren's tour, the three Emberguard you meet, the lanterns, and every other quest like them. Steps where order matters still show one step at a time.
- New side quest from Sister Lisette in the library: The Four Books. She teaches how quests work, then asks you to read four history books on the lecterns by the library's east wall, in order: Aldmera, the Old Kingdom; The Emberfall; On the Shrines; and The Lands of Embervale. Only the next book glows, and a later one won't come off the shelf. Finishing it pays 20 bronze and ticks Lisette off The Hall of Embers.
- The three Emberguard you meet each teach part of the game. Lisette teaches quests. Brother Tomas, a true believer, teaches skills, levels, your total level, the Emberguard's ranks and the Radiance Ceremony ("Build your flame"). Sister Wynne teaches what happens when you fall.
- The new official story: the land's fire woke under Heartvale, and King Aldemar gave his life to hold it back for a year while the Ember Circle built the shrines. Brother Oren's tour, the king's and Vale's plaques and the library's books tell it this way now. Wick's crime is the Sundering War.
- "Hopeful" is now "Initiate" everywhere: your first Emberguard rank, the gate guards and the quest text.
- The Emberhall's old stores and ledger room are now the restricted section: tall shelves and locked glass cases behind an iron grille at the south end of the library. Its door off the great hall is barred. Walk up to the grille and Sister Lisette hurries over with a reason it's closed today (a different one each time), and if you keep trying she gets flustered.
- Brother Tomas has moved out into the great hall, by the restricted section's barred door, and so has Enchanter Vale (east of the Heart Shrine).
- The Emberhall's inside doors no longer poke up through the top of the walls, there's no wall section over them any more (it blocked the view from above), and there's no black panel behind a door when it opens.

## 0.20 · 27 November 2026 · Emberhold, the walled city, and Heartvale outside it

- Emberhold, the walled capital, is built (on the dev test server first). A great stone wall with towers runs round the whole city, with four gates: the North Gate, the West Gate, the Saltmere Gate and the River Gate. The gates stay shut until you've sworn the Oath of the Flame, then open onto Heartvale.
- The Emberhall now stands on Ember Hill in the middle of the city, with a spire and a flame you can see from everywhere. Below it is a plaza, then Market Square with stalls, the well, the bell tower, the General Store and the bounty board.
- The city has districts: Forge Row to the west (Holt, Greta, the smithy and Rook's workshop), the Glass River and its docks to the east (with a fish market), and the Lower Town to the south (the Hearthstone Inn, the Mages' Guild, Kael's lodge, Wren's hut and the allotments). Hundreds of houses fill the streets, light enough for an iPad.
- New: the Emberhall Training Ground, just east of the Emberhall behind a hedge. Every trainer teaches there: Old Maren by the pond, Holt by the practice trees, Greta by the practice rocks, Brann at the furnace and anvil, Rook, Wren, Moss, Archmage Rowan, Kael by the chicken coop and rat pit, and Farmer Odo by his plots.
- A shorter prologue that takes you through every skill. Keeper Aldric sends you to the Training Ground, Old Maren's first lessons are shorter (no more selling a fish to Tam, and no Fishing 3 or Cooking 3 at the end), and the Oath of the Flame now opens once you've learned from every trainer. Holt asks for 5 logs instead of 10, and Kael's last lesson is the rat pit instead of a wolf outside.
- The townsfolk (Baker Hanna, little Pip, Guard Dunstan and the others) now walk the streets of Emberhold.
- A new opening scene. You wake lying on the steps of the Heart Shrine, with Sister Celene kneeling beside you, and she helps you stand up.
- New characters start in plain undergarments, and the character maker no longer picks clothes. Whatever you wear now shows on your character. Celene gives you a novice's robe top and bottom, and you put them on from your bag before the Emberhall's doors will open.
- Celene teaches you to walk: click where you want to go or use W, A, S and D, then walk to the two glowing marks in the hall. On a touch screen a joystick appears at the bottom left.
- A full screen button next to ⚙️ Settings. On an iPhone it explains how to add the game to your Home Screen instead, and the game now has an icon for it and runs full screen from there.
- The big buildings (the Emberhall's wings, the inn, the guild and others) have more storeys, with ledges and windows on every floor, and gentler roofs whose ridge runs along the long side.
- The Emberhall's great hall now has carved statues of the Ember Circle: King Aldemar XVIII, Archmage Vale, Crowe, Flint, Ivy, Merrow, Dunn and Reed, with Wick's empty plinth (it now shows a W). Brother Oren's tour covers the king, Vale and the empty plinth. The Extinguished stand in the garden. Embers drift up through the hall.
- Heartvale is rebuilt around Emberhold. The city's walls, towers and rooftops stand where the old village was, with the Emberhall's spire in the middle, and a road leads out of each gate: north to the quarry and the foothills, west past the lake to the Westroad shrine and the pasture, east to the farm, and south along the river to the Thornwood gate. Past the pasture, the grass turns to grey dust at the valley's edge.
- Act 1 follows the new story: the shrines are good, and the land dies farthest from them. Holt counts 2 dead trees near shrines and 28 out at the valley's edge, the rebuilt Westroad shrine greens a small ring of grass, Kael's hollow wolves raid the pasture from the grey dust, Odo's blessings wear off faster every year, and Maren worries that Emberborn come back a little less each time they fall.
- A Flame at the Valley's Edge replaces A Flame in the Thornwood: lead two Emberguard out of the North Gate to the north-east foothills, keep the wolves off them, and light a new shrine where the green gives way to grey. You meet Rhys there. Progress in the old quest carries over.
- If you fall out in Heartvale you wake at the nearest lit shrine. The minimap's arrow and the 📍 marks lead you to the right gate when your goal is outside the walls.
- The Emberhall's books now match the story: it's the year 800 After the Fall, the old kingdom was Aldmera, and the Emberguard's histories blame Wick for the Fall and the Sundering War.
- The story's keepsakes (Rook's note, the scout's note, Holt's notes, Maren's charm and the lantern) now share one bag slot, so the bag doesn't fill up with letters during Act 1.
- When someone has a quest gift for you but your bag is full, it's now that person who tells you (it used to say Keeper Aldric, whoever you were talking to).
- In the opening scene you no longer sink into the floor while getting up: sitting, kneeling and standing all rest on the ground, and so does Sister Celene when she kneels.
- Saves from before move along: anyone in the middle of Maren's lessons keeps their place in the shorter list, and everyone starts in Emberhold's plaza.

## 0.19 · 27 November 2026 · Walls out of the way

- Walking along a wall inside no longer pulls the camera in close. Walls between the camera and you now dip down to a low stub (with a soft speckled edge) so you can see yourself and the room, and pop back up once you've passed. (#35)
- The yellow guide arrow is drawn on top of everything, so a wall can't hide it any more. (#36)

## 0.17 · 27 November 2026 · Automatic crash reports

- Automatic crash reports. When the game breaks, it now tells the server by itself, with no button to press: a JavaScript error, the 3D drawing being lost (often the device running out of memory), losing the server and not getting back in, or the page stopping without closing (on an iPad that's usually Safari reloading the page because it ran out of memory; it's noticed the next time the game opens).
- Each report has the error and where in the code it happened, the game version, the device, how much memory the game was using, how much it was drawing, where the player was, and the last things that happened before it broke.
- The server writes down its own errors too, and keeps running instead of stopping. Every time it starts it notes it, and flags a restart that wasn't a new deploy (that usually means it crashed or ran out of memory).
- Only the admin can see them, at /admin/crashes on the game's address (the same password as the bug report page and the login log). Each report says which server it came from (live or dev), since they can share a database.

## 0.16 · 26 November 2026 · A login log for the admin

- The server now keeps a login log: who logged in and when, new accounts, wrong passwords, what kind of device they used, and when they logged out (so you can see how long they played).
- Only the admin can see it, at /admin/logins on the game's address (the same password as the bug report page). It shows who's playing right now, every login newest first, and a By player view with each player's last login, number of logins and total time played.

## 0.15 · 26 November 2026 · Music for the whole world

- Music everywhere: Mike's song "Realm of Exploration" now plays softly anywhere that doesn't have its own music (out in Heartvale, in the houses, shops and caves). The Emberhall keeps its chant.
- The song repeats forever without a break: its last bar blends into its first, so you can't hear where it starts again.
- Walking into the Emberhall fades the world music out and the chant in, and walking out fades them back. ⚙️ Settings > 🎵 Music turns all music on or off and sets the volume.

## 0.14 · 26 November 2026 · The Emberhall comes alive

- A new opening: your character is formed lying on the floor by the Heart Shrine. Sister Celene hurries over, helps you up and starts talking (a Skip button skips the scene).
- Before the story goes on, you put on your robe. Celene gives it to you, and talking to Keeper Aldric or Celene walks you through it (open your 🎒 bag, click the robe, press Equip). You can't leave the Emberhall until it's on.
- Talking to Keeper Aldric at the start is now one conversation: he carries straight on into the next part instead of making you click him again and again.
- At the very start the hint now says to talk to Keeper Aldric, instead of "pick your next lesson". When nothing is going on it names the next person to see.
- Real doors instead of gaps in the walls. Click anywhere on a door, not just the bottom of it, to use it. Doors swing open as people walk up to them.
- The Emberhall has a makeover: burning braziers, the statues of the Extinguished line the walls of the great hall (the separate statue room is gone), a library through a door on one side, and an infirmary on the other with a bedroom for each patient. Warmer, ember-coloured light inside.
- The Heart Shrine is now a tall, flickering flame in a stone bowl, with embers rising from it. Lit shrines elsewhere show a small flame too.
- Townsfolk: 14 ordinary people now walk about town, the Emberhall and the Hearthstone Inn (Baker Hanna, little Pip, Guard Dunstan, Scholar Quill and more). They aren't part of any quest and don't get in your way. Click one and they'll say something.
- Music: Kevin MacLeod's "Gregorian Chant" plays softly inside the Emberhall. ⚙️ Settings has a 🎵 Music switch and volume, and a new 🎶 Credits section.
- Ember words instead of light words: Keeper Aldric says the Emberheart made you, and every bit of dialogue was checked for leftover "light" wording. The heroes of the past are now called the Extinguished everywhere (no more Radiants or Hall of Champions). Story chapter names changed to match: The Hall of Embers, A Flame in the Thornwood and Act 1: The First Trial.
- The 📜 Quests menu only shows quests you can do now or have done. Locked ones are hidden, with a short note saying how many more open up as you go.
- Everything people say to you now goes into the message log too, so you can read it again. The log (tap the message box) has filter buttons: 💬 Dialogue, 🚩 Chat, ⭐ Events and ⚠️ Warnings.

## 0.13 · 25 November 2026 · A faster, smoother game

- The game draws about half as much in town, so it runs smoother, especially on laptops and phones. Nothing looks different: roofs now skip the hidden sides of each roof tile, hair skips the part tucked inside the head, and the Emberhall's stone statues are shaped a little more simply (they look the same).
- On slower computers with very sharp screens, the game now draws a little softer when it starts to slow down, and goes back to full sharpness when there's time to spare. Computers that keep up see no change.

## 0.12 · 25 November 2026 · Training, the new quest menu and fixes

- Training: new players stay in town until Old Maren's lessons are done. Try to walk out past the lake, the river or the edges of town and you're turned back with a note saying what to do next.
- The 📜 Quests menu is new. At the top: what you're on now, then everything you can start right now (who to see, and where). Then 🎓 Training, a master quest with every skill's lesson, the skills each one teaches, and a bar for how many you've done. Then the story, side quests and bounties. Tap a heading to fold it away; finished story chapters fold into one line.
- Skill lessons now come in a sensible order: Miner Greta before Smith Brann, Forester Holt before Woodworker Rook, Herbalist Wren before Alchemist Moss, Huntmaster Kael before Archmage Rowan, and Shopkeeper Tam before Captain Bryn. Talk to a trainer too early and they tell you who to see first. A lesson you've already started carries on as normal.
- Brother Oren's tour now comes first in The Hall of Light: Keeper Aldric sends you straight to him, then you meet Lisette, Tomas and Wynne. (#26)
- Cooking has levels that matter: harder meals and better firewood (oak, birch, maple...) need a higher Cooking level, and meals well above your level burn more often. The stove tells you the level you need. (#25)
- Carrying too much now slows you down instead of stopping you: over your limit you walk at half speed, then a quarter, then an eighth (the 🐢 by your weight shows it). Past four times your limit you can't pick up any more, and you can't run while overloaded. (#31)
- Little paths now lead from house doors out to the nearest road. (#28)
- Other players show up as blue dots with their names on the minimap and the big map, and the big map names the key people (quest givers and the repairer) by their doors. (#29)
- The guide arrow and map marks now point at the next thing for every quest step: the nearest fishing spot, tree or rock you have the level for, the right stove, furnace or anvil, the shop, the board, or the nearest monster to fight. (#30)
- Every early quest was checked for ways to get stuck. Old Maren now hands you firewood and minnows if you've run out for her cooking lesson, Smith Brann won't let you sell or lose the platelegs he wants to see, and items you've equipped now count when a quest asks for them. (#32)
- Buttons and quest lines say Equip and Unequip everywhere now (no more Wear, Hold or Put on belt). (#22)
- Walking through a door shows a short loading sign so the new room doesn't pop in. (#27)
- Chopped trees fall and sink into the ground instead of shrinking, and the stump shows its rings. Catching a fish has a proper two-handed heave, and the rod bends toward the bobber. (#23, #24)

## 0.11 · 25 November 2026 · Smooth movement

- Walking is smooth now, not tile by tile. You can stand anywhere and walk in any direction, and you glide instead of hopping from square to square.
- Clicking the ground walks you straight to the exact spot you clicked. The path cuts the corners, so you head straight there instead of zig-zagging.
- W A S D walks the way the camera faces at any angle, not just 8 directions. Turn the camera while you walk and you turn with it.
- Walking into a wall at an angle slides you along it, and walking at the edge of a doorway or a gap between trees eases you into it instead of getting stuck.
- Other players glide smoothly too, and footsteps keep an even beat whichever way you walk.

## 0.10 · 25 November 2026 · The Emberguard, Embervale and the Emberheart

- New names, to match the Emberfall story: the Lighthall is now the Emberhall, the Lightkeepers are the Emberguard, the Kindled are the Emberborn, and the land is Embervale. Its heart, deep under Heartvale, is the Emberheart.
- Soul gems are now refined emberstones, the Soul trap spell (and its potion) is now Ember trap, and Soul Debt is now Ember Debt. Gems you already have keep working and keep their ember; only the names changed.
- The town is called Emberhold. Archmage Ysolde is now Archmage Rowan, Ysra of the Saltmere is now Ida, and the Archmage of old is Vale.
- New players start as Hopefuls, and earn the Ember and Flame ranks from there.
- A new book in the Emberhall library tells the Emberfall as every child learns it, and Brother Oren's tour now starts with it. Someone has left a note in the back of the book.
- Books about the Emberheart now agree that it burns under Heartvale.

## 0.9 · 25 November 2026 · Sound effects

- Sound effects! Chopping, mining, smithing, smelting, cooking and fighting each have their own sounds: a swoosh as you swing, a thunk when the tool lands, and a little reward sound when something goes into your bag.
- Cooking makes stirring and chopping sounds, picked at random from three so it never sounds like a loop.
- Footsteps change with the ground: grass, dirt paths, wooden floors and bridges, stone, and carpet.
- Level ups play a 16-bit treasure fanfare (once, even when a skill and its mastery go up together), and finishing a quest plays a victory tune.
- Hitting a monster, a monster getting hurt, a monster going down, and a monster hitting you all have sounds.
- Settings has a new 🔔 Sound effects switch and a volume slider. The game remembers both.

## 0.8 · 25 November 2026 · Soul stone is now called emberstone

- Soul stone has a new name: emberstone. The rocks in the crystal cave, the raw stones in your bag, and everything people and books say about it all use the new name. Stones you already have keep working; only the name changed. Soul gems keep their name.

## 0.7 · 25 November 2026 · An Emberfall login screen

- The login screen matches the title screen: the same night sky with rising embers and falling stars, and an ember-glow login box.
- The health bars, bag, buttons and the rest of the game stay hidden until you've logged in.

## 0.6 · 25 November 2026 · Emberfall: the game's name and title screen

- The game has a name: Emberfall. It's on the title screen, the login box and the browser tab.
- A title screen: the glowing Emberfall logo over a night sky, with embers rising from a burning glow and stars falling across it. Tap it (or press any key) to start.
- That first tap also starts Mike's song straight away, so the music is already playing when the login box appears.

## 0.5 · 25 November 2026 · Title music: Mike's own song

- The login screen now plays Mike's own song, on a loop. It starts on your first click, tap or key press (browsers don't allow sound before that), and fades out when you log in.
- Tap 🔊 at the top right of the login box to turn the music off (🔇) or back on. The game remembers your choice.

## 0.4 · 24 November 2026 · Play by listening: read-aloud and quest pictures

- Read aloud: tap 🔊 next to anything people say, books, your quest, the 📜 Quests list and the chat to hear it spoken. Tap it again to stop.
- Turn on 🔊 Read everything out loud for me in ⚙️ Settings, and the game reads what people say, books, gifts, warnings and each new quest step as soon as they appear.
- A gold arrow on the ground by your feet points the way to your quest's next ❗ person or 📍 place (or the door that leads there). It goes away when you're close.
- The quest box shows pictures of what you need, with how many you have (like 🐟 1 / 3, then ✓ once you have them all), so you can follow a quest without reading.

## 0.3 · 23 November 2026 · The Lighthall tour, running, and a minimap

- The Lighthall carpet is one even, symmetrical rug. (Report #3)
- The Lighthall library has proper rows of bookshelves, with books on both sides. (Report #4)
- Click a bookshelf to take down a book and read it: the history of Elderra, the shrines, the towns and the people. None of it is needed for a quest; it's there if you're curious. (Report #5)
- Brother Oren now gives you a tour of the Hall of Champions: each Radiant's statue, and the empty plinth. It tells the story of the Sundering War and who the Lightkeepers are. (Report #6)
- A minimap in the top left, turned the way you're facing. It shows ❗ and 📍 quest targets, and an arrow on its edge points the way to ones further off. Tap it for the big map. (Report #7)
- Sister Wynne's dormitory has beds instead of crates, and she explains what happens when you fall and what it costs. (Report #8)
- When someone gives you something, the chat says exactly what it was and that it's in your 🎒 bag. (Report #9)
- The camera no longer goes inside buildings and walls: it moves in closer instead. (Report #10)
- Clicking anywhere on a door works, not just the tile in front of it. (Report #11)
- Walls no longer poke through doors. (Report #12)
- Old Maren now lives in her own cottage by the lake, with her stove inside, instead of cooking out in the square. (Report #13)
- Hedges and bushes are rounder, tighter clumps, with no green box showing. (Report #14)
- Trees no longer look cut through; the stump only shows once a tree is chopped down. (Report #15)
- The fishing line comes from the tip of the rod. (Report #16)
- When a fish bites, the rod bends and you pull the fish out of the water. (Report #17)
- No fighting until Huntmaster Kael has taught you combat. With no weapon you fight with your fists. (Report #18)
- Running: tap 🏃 or hold Shift. It uses up your breath while you run, and your breath comes back a few seconds after you stop. (Report #19)
- Meals that give a lot of stamina are harder to cook without burning. (Report #20)
- The General Store has goods on its shelves and things for sale on its tables. (Report #21)

## 0.2 · 23 November 2026 · Robes that move, and phones that fit

- Robes and long skirts now stretch around the legs when you walk, so legs no longer poke out through the cloth. (Report #1)
- Making your character works on phones: the options scroll, and Start my adventure always stays on screen. (Report #2)
- Phones held sideways: the bag scrolls instead of running off the top of the screen. (Report #2)
- The game's version now shows at the bottom of Settings, and every bug report records it.

## 0.1 · 23 November 2026 · Where we start counting

- Everything built so far: the 3D world, skills, quests, shops, armor and the 🐞 report button.
