# Amulet of the Dead Bride - game specification

Build a complete, playable isometric action-adventure game in HTML + JavaScript, set in a haunted castle.

## Story
Edmund enters the castle of Countess Morwen, who has cast his bride Elsa into an enchanted sleep. Eight pieces of a shattered amulet are hidden in the castle. Laid together on the altar in the crypt, they wake Elsa and break Morwen's power.

## Deliverable and technical rules
- One file, `index.html`, with all code inline. It sits next to the folder `assets/` and the file `castle.json` and is served from a local web server.
- No external libraries, no CDN and no network. Everything must work offline.
- Graphics, sounds, music and the font come only from the shared asset pack in `assets/`. `assets/manifest.json` describes every sprite sheet (frame size, anchor point, animations, number of directions, frame count, speed), every tile, every sound and the font. You may scale, tint, mirror and layer these assets in code, and draw simple extras in code (HUD, item icons, effects).
- How the pack is organised (details in `assets/manifest.json`):
  - Isometric grid 2:1. A floor tile is a 64 x 32 diamond; a block is one level high (32 px) and its image is 64 x 64. Walls, platforms and the sliding stone are made of blocks.
  - A sprite sheet has one row per direction for each animation, in the order given by `dirOrder` (n = up the screen, s = towards the viewer), and one column per frame. `anchor` is the point of the frame that stands on the floor.
  - Props with `dirs: 1` have a single row. "Left" and "Right" variants face along the back-left and back-right walls.
  - `lockColors` gives the colour of each lock id. Use it for the key icons (`icons/iron_key_<lock>.png`) and for the matching mark on each locked door.
  - Sounds: `sounds.<name>.files` holds one or more variants (play one at random); `loop: true` marks loops.
- Logical resolution 1280 x 720. The canvas scales to the browser window and keeps the 16:9 aspect ratio.
- Language of all text in the game: English.
- Show a credits line on the title screen with the attributions from `assets/CREDITS.txt`.

## Controls (keyboard)
- Arrow keys or WASD: walk in 8 directions (N, NE, E, SE, S, SW, W, NW, matched to the isometric view).
- Space: jump.
- E: pick up. Q: drop the selected item. F: use the selected item. 1-3: select inventory slot.
- M: map of visited rooms. N: music on/off. B: sound effects on/off. Esc: pause.

## The castle
- The layout is fixed and given in `castle.json`: 40 rooms on an 8 x 8 grid (columns A-H, rows 1-8, row 1 is north), one floor. Do not change the layout, the doors, the locks or the contents.
- Each room is one isometric screen. You design the interior of every room (floor, walls, blocks, platforms, where traps, enemies and items stand), but each room must contain exactly the items, chests, enemies and traps listed for it in `castle.json`. Notes in `castle.json` are binding.
- Height comes from blocks and platforms inside rooms.
- Doors sit in the room walls on the side of the neighbouring room they lead to. On screen a room's four walls are: back-left = west (column - 1), back-right = north (row - 1), front-left = south (row + 1), front-right = east (column + 1). The front walls are not drawn, so the inside of the room stays visible; a door in a front wall is drawn at the front edge of the floor. The door sprite rows to use for each wall are given in the `note` of `sprites.door` in the manifest.
- A door with a `lock` needs the iron key with the same id (`iron_key:<lock>`). The key is used up when the door opens. Each key and its door share a visible colour or rune so the player can match them.
- The room name is always shown, top centre, in the pack's gothic font.
- The game starts in the room marked `start`. The room marked `final` holds the altar with the sleeping Elsa.

## The hero
- Edmund, 8 directions, animated (sprites in the pack).
- Jump: up onto a block 1 level high, or across a gap up to 2 tiles long. Falling from any height never costs a life.
- 5 lives at the start. Two chests hold an extra life each.
- A life is lost on touching an enemy, fire, raised spikes or the spiked ball, being hit by a falling portcullis, or being crushed by a sliding block. After losing a life the hero returns to the point where he entered the current room and is invulnerable for 2 seconds (blinking).
- Inventory: 3 slots, plus the amulet pieces, which do not take slots.

## Items
- Iron key (`iron_key:<lock>`): opens the one door with that lock. Used up.
- Gold key: opens any chest. Used up.
- Crucifix: kills a vampire or vampiress on contact (it turns to dust), and they flee from it. Permanent.
- Holy water: thrown with F, destroys a ghost. Used up.
- Torch: kills zombies on contact. Permanent.
- Candle: ghosts keep away from it. Permanent.
- Chests: need a gold key; the content (`amulet`, `extra_life`, `holy_water`) appears when the chest opens.
- Items stay where they are dropped. Nothing respawns.

## Enemies
- Ghost: floats, passes through walls, follows the hero slowly. Kept away by the candle, destroyed by holy water.
- Zombie: slow, walks straight at the hero. Rotting and green, disgusting but without gore. Killed by the torch.
- Vampire (male) and vampiress: fast, attack from the shadows. Flee from the crucifix and turn to dust when touched by it.
- Bat: erratic flight. Cannot be killed; avoid it.

## Traps
- Fire: flames on the floor switch on and off in a rhythm. Cannot be put out.
- Portcullis: falls when the hero steps under it, then rises again.
- Sliding stone block: slides back and forth along a track and crushes the hero. He can jump on it and ride it.
- Spikes: steel spikes rise from the floor and sink back in a rhythm.
- Spiked ball: a spiked ball on a chain swings round a post.
- There are no pits.

## Screens and HUD
- Title screen: the castle as a silhouette under the moon, the story and the task shown over it in the gothic font, "Press any key". Intro music plays.
- HUD, always visible: room name at the top; at the bottom the lives (hearts), the 3 inventory slots with the selected one marked, and 8 slots for amulet pieces.
- Also on screen: elapsed time and the share of the castle explored, in percent. No score.
- Map (M): visited rooms on the 8 x 8 grid, with the current room marked.
- Win: carry all 8 pieces into the final room. Play an ending animation (the amulet assembles, Elsa wakes) and show the end screen with the time.
- Game over: when the last life is lost. Show the number of pieces collected and the time, then return to the title screen. No saving.

## Sound
- Background music loops while playing; the intro music plays on the title screen. Sound effects for at least these events: footsteps, jump and landing, picking up an item, dropping an item, door opening, locked door, chest opening, amulet piece found, life lost, death of an enemy, fire, falling portcullis, sliding stone, rising spikes, ghost whisper, zombie moan, vampire hiss, ambient castle noise.
- The sound names are listed in `assets/manifest.json`.

## Required for automatic testing
- `window.gameState` must always hold the current state:
  `{ screen: "title"|"playing"|"paused"|"won"|"lost", room: "D8", lives: 5, inventory: ["torch", null, null], selected: 0, amulet: 0, hero: { x, y, z, dir }, timeSec: 0, explored: 0.025 }`.
- The game must start from the title screen on any key press. Keyboard input must work through standard `keydown`/`keyup` events on `window`.
- No uncaught JavaScript errors.
