# STATUS3 — handoff memory (2026-12-20, session 4)

Read `STATUS.md` (full history: door shear math, harness recipe, composites) and `status2.md`
(session 3: door centering/width, hearth, decor iso-orientation). This file is the fresh-instance
handoff: what changed in the last session.

**State at end of session 4: everything green.** Main suite 24/24, push+chest 14/14, door suite 6/6,
overlap audit clean, placement audit shows only the intentional `A7: item inside block at 3,3`,
progression 40/40 rooms · 6/6 amulet rooms · 5/5 chests · 5/5 gold keys · E1 reachable. Run it all
with the block under "Run everything". Furniture jumpable + pushable, chests solid and tile-aligned,
wall/block inset `SOLID_INSET = 0.85`, gates sit exactly in their openings on all four sides,
portcullis trap removed.

## Done this session — furniture is jumpable and pushable (all verified)

1. **Furniture is now a 1-level platform, not a full-height wall.** New tables at the top of the
   script (just above `DESIGN`):
   - `OBJ_H = {table,barrel,shelf,pew,bed,crib,gurney,bonepile}` — all value `1` (one level = 32 px).
   - `FIXED = {coffin,altar_bier,statue,gallows,maiden}` — heavy fixtures, still impassable,
     never pushed, never climbable (keeps E1's altar and B2's coffin intact).
   - `supportAt()` returns `OBJ_H[name]` for pushable furniture, `9` for `FIXED` (was `9` for all).
   - `tilePassable()` no longer hard-rejects `r.solid` tiles — the existing `sup<=z+0.35` test now
     decides, so a grounded hero cannot walk into a table but a jumping hero lands on its top.
   - All furniture tops drawn at 32 px so the hero's feet sit on the surface: `drawTable` `ht 24→32`,
     `DIMS` bed/crib/pew/gurney/shelf `20/18/22/14/34 → 32` (maiden stays 48, it is FIXED),
     bonepile mound raised (`sy-6/-14` → `sy-14/-24`, bone lines +8). Composite:
     `%TEMP%\opencode\push_jump_check.py` → `push_jump_check.png` (hero on table, on barrel, on floor).
   - Why 1.0 and not per-object heights: the hero's jump apex is only ~1.04 tiles and he crosses a
     1-tile span in 0.28 s, so low platforms (0.44–0.75) were sailed straight over. At `sup=1` the
     existing mid-jump pull-up (`sup>z && sup-z<=0.5 && z>0.3`) catches him, same as the A7 block.

2. **Pushing.** `moveAxis(nx,ny,axis)` — call sites pass `"x"` / `"y"`. When the step is blocked and
   the hero is grounded (`h.grounded && h.z<0.35`), `tryPush()` runs:
   - finds the blocking furniture with the *same* 3×3 / `SOLID_INSET` scan as `solidNear` (0.72 at
     the time, now 0.85 — see item 8; so it is
     really touching him), requires it to lie ahead in the movement direction, and requires
     `OBJ_H[name]`;
   - moves it one tile in the push direction and re-tests the hero's step in the same frame, so
     holding a direction keeps shoving the object 1 tile per tile of hero travel;
   - `pushFree(tx,ty)` refuses: outside 1..GRID-2, `r.height>0` (blocks), `blockAtTile` (sliding
     stone), any other decor, `PC_SPAN2` door gap tiles, untaken items, chests, ground enemies
     (ghosts and bats are ignored — they pass through things), trap tiles and the whole
     sliding_block track. (The portcullis case was deleted later — see item 10.)
   - sfx: `playSfx("door_close",0.26)` (a thud; `stone_slide` is a loop and must stay one-shot-free).

3. **Decor is copied, not shared.** `resetDecor(r)` (called from `buildRoom` and `startGame`) copies
   `design.d` with `dc.slice()` so pushing never rewrites the fixed `DESIGN` table, and a new game
   puts every pushed piece back. `dc[4],dc[5]` = drawn position, eased to `dc[1],dc[2]` at 6 tiles/s
   by `updateDecor(dt)` (called in `frame()` after `updateProjectiles`) so a pushed object slides
   instead of teleporting. `drawDecor` and the `drawWorld` depth key read `dc[4]/dc[5]`.

4. **`rebuildSolid(r)`** — shared by `resetDecor` and every push, so the collision mask always
   matches where the furniture actually stands.

5. **`ejectHero()`** — safety net in the grounded branch of `updateHero`: if the hero ever ends up
   on a tile whose support is 9 (carried there by a sliding stone, bad drop point), he steps to the
   nearest free tile instead of snapping to `z=9` and flying off the screen.

## Done this session (continued)

6. **Chests are solid — the hero can no longer walk through one.** New `chestAt(ix,iy)` helper;
   `supportAt()` returns 9 for a chest tile and `solidNear()` counts chests as blocked, so the hero
   *and* ground enemies stop `SOLID_INSET` tiles from the chest centre (0.72 then, 0.85 now — see
   item 8). Chests are still not pushable
   (`pushFree` already refused them). Opening still works: the open range is `dist2 < 1.0*1.0` and the
   hero stands at ~0.72, so `E` beside a chest opens it. Contents spawn at `c.x+0.6, c.y`, which is a
   free tile in every chest room (checked).

7. **Chests are positioned by their own base diamond, so they sit on the floor tile.** The chest keeps
   its sprite art (`assets/sprites/chest.png`) — only the placement changed. The sheet anchor
   `[23,67]` is not the chest's base: measured from row 0 (stable across all 9 frames) the base
   corners are **L(2,46) F(26,64) R(48,47)**, so the centre of the base is frame **(25, 46.5)**.
   `drawChest` now draws the frame at `(scrX-25, scrY-46)`, which puts that base centre on the tile
   centre — the chest's base front corner lands within ~2 px of the tile's front corner instead of
   floating 18 px above the floor. Composite: `%TEMP%\opencode\chest_align_check.py` →
   `chest_align_check.png` / `chest_align_zoom.png` (closed / mid / open beside a 1-high block).
   Earlier in this session `drawChest` was rewritten as a code-drawn iso box; that was **reverted** —
   the user wants the chest to keep the sprite look, only aligned, solid and unpushable.

8. **Wall/block collision inset fixed — the hero no longer looks inside the north or west wall.**
   Two bugs in `solidNear()`:
   - it skipped `tx<1 || ty<1`, so the **drawn back walls** (row 0 = north, column 0 = west) got no
     inset at all; `tilePassable` only stops him entering them, so he closed to **0.50** tiles from
     the wall centre — exactly on the wall block's base edge, i.e. standing in its footprint;
   - the inset `0.72` was only just enough for a ~24 px wide pair of feet (clearance ~1 px), so
     blocks looked marginal too.
   Now: the scan covers `0..GRID-1` but skips the **front** walls (`tx===GRID-1||ty===GRID-1`, which
   are never drawn, so no gap is needed there), and the inset is the named constant
   **`SOLID_INSET = 0.85`**, used by `solidNear` *and* by `tryPush`'s "is it touching me" test (they
   must match or pushing stops working). Measured: a block/wall tile's drawn base edge at the hero's
   screen column is `16 - |dx|*0.5` px below the tile centre; with 0.85 the whole footprint of his
   feet clears it by ~5 px. Probe: north wall `y=0.896`, west wall `x=0.896`, block `y=9.899`.
   Composite: `%TEMP%\opencode\wall_inset_check.py` → `wall_inset_check.png` / `wall_inset_zoom.png`
   (red = old 0.50 approach, green = new). Harness expectations updated to the new distances.

9. **Doorway alignment fixed — the gate now sits exactly in its opening, identically from both sides.**
   `drawDoor` was anchoring the gate art by the sheet anchor `[93,151]` plus hand-tuned `m`/`base`
   fudges and a `-0.5` tile hack for w/e gates. Measured against the wall, the drawn gate base ended
   up **+13.5 px along the wall and 8.9 px low** for n/s doors (so it covered tiles 5.5–7.5 while the
   walkable gap is tiles 5–6: the hero clipped the post) and **82.8 px wide instead of 64** for w/e
   doors (0.6 tile too wide, overhanging both posts).
   New math, all measured from `door.png` (the frame's base line = the feet of its two posts, stable
   across the closed and open rows):
   - `DOOR_ART.ns` (rows 1/9): base `(24,114)..(152,193)`, midpoint `(88,153.5)`, slope `+0.6172`,
     `S=0.5` → `S*128 = 64 px` = the 2-tile opening.
   - `DOOR_ART.we` (rows 7/15): base `(21,193)..(165,95)`, midpoint `(93,144)`, slope `-0.6806`,
     `S=64/144=0.4444` → 64 px.
   - `Sv=0.62` unchanged; the shear `p = T*S - m*Sv` (T = +0.5 n/s, -0.5 w/e) makes the drawn base
     line parallel to its wall; `x0/y0` put the art base midpoint exactly on `doorAnchor(side)`.
   - `doorAnchor(side)` = the middle of the **wall's** base line across the opening: from the near
     corner of the first gap tile (left corner for n/s, right corner for w/e) to the front corner of
     the second. Verified: drawn base ends match the threshold ends to **0.0 px**, span 64.0, slope
     ±0.500, closed and open, all four sides (`run_door.ps1` → `GATES ALIGNED: true`).
   - The lock rune is now placed by transforming an art point on the gate leaf (`rune:[104,114]` ns,
     `[90,100]` we) instead of a fixed screen offset.
   - `ENTRY_POS` centred on the opening: `{w:[1,6.5], e:[12,6.5], n:[5.5,1], s:[5.5,12]}` (was
     `[1,7]/[12,7]/[6,1]/[6,12]`, i.e. one tile off the middle of the gate).
   - The exit trigger and the closed-door stop are symmetric: **0.453 tiles from the wall line on all
     four sides** (`TRIGGER SYMMETRIC`, `CLOSED DOOR SYMMETRIC`). Composites:
     `%TEMP%\opencode\door_new.py` → `dnew_{n,w,s,e}_{open,shut}.png` (cyan = drawn gate base, yellow =
     wall threshold, red = the two gap tiles; they coincide).
   - Note: the front-wall (s/e) gates use the same art rows as their parallel back wall, per the
     manifest ("closed row 1 / open row 9 for a door in a back-right or front-left wall"), so on an
     s/e door you see the latch side of the gate. Cosmetic only.

10. **Portcullis trap removed completely** (user request). Deleted the `makeTrap` branch, the
    `enterRoom` re-seat block, the `pushFree` case, the whole `drawTrap` portcullis block, the
    `drawWorld` depth-sort case and the `updateTraps` state machine; `makeTrap(type,p,r)` lost its
    now-unused `fromSide` argument. `castle.json`: E3, D5 and D7 had only a portcullis and are now
    trap-free. `SPEC.md` still lists portcullis in the life-loss and sfx lists — superseded by this
    request; the `portcullis_left/right` tiles and the `portcullis_fall` sound stay in the manifest
    but are unused.

## Test harness

- Main suite unchanged: `STATUS.md` recipe → **all 24 checks pass**.
- New suite: `%TEMP%\opencode\harness_push.js` + `run_push.ps1` (assembles head + `<script>` + push
  tail into `game_push.js`). 14 checks, all pass:
  `JUMP ON TABLE` (z 1.00 on tile 8,6), `WALK PUSHES, NO CLIMB` (z stays 0, table slides),
  `BARREL PUSHED TO WALL` / `BARREL STAYS AT WALL` (C8 barrel 8,4 → 8,1, hero stops at y≈1.85),
  `BARREL STOPS AT BLOCK` (A7 barrel 6,3 → 5,3, blocked by the block at 4,3),
  `STATUE NOT PUSHED`, `CHEST NOT PUSHED`, `ITEMS NOT MOVED`, `NEW GAME RESETS DECOR` (8,4),
  `PUSHED PLACEMENT CLEAN` (walks every room pushing whatever it can, then audits every `OBJ_H`
  object against walls/blocks/doorways/traps/items/chests/each other),
  `CHEST BLOCKS HERO` (B8: hero stops at y 6.86, chest at 7,6), `CHEST OPENABLE FROM BESIDE`
  (gold key + E at 0.85 tiles opens it, contents at 7.6,6), `CHEST CONTENTS REACHABLE` (every chest's
  spawn tile is walkable), `ROOMS STILL WALKABLE` (8-neighbour flood fill from the entry tile in all
  40 rooms — every item, chest and inner door tile must be reachable on foot, no corner squeezing).
- New suite: `%TEMP%\opencode\harness_doorcheck.js` + `run_door.ps1`. 6 checks, all pass:
  `GATES ALIGNED` (for each side, open and shut: monkey-patches `ctx.transform`/`ctx.drawImage`,
  calls `drawDoor` directly, maps the measured art base corners through the recorded transform and
  compares them with the wall threshold ends — must be <1.5 px, span 64±1.5, slope within 0.02 of
  ±0.5), `TRIGGER w/e/n/s` + `TRIGGER SYMMETRIC` (stubs `tryExitDoor` to record where the exit would
  fire), `CLOSED DOOR SYMMETRIC`, `DOORS PASSABLE BOTH SIDES, LANDED CENTRED` (real transition, then
  the hero must be at `ENTRY_POS` of the other room), `DOOR PAIRS MATCH`, `NO PORTCULLIS LEFT`.
- `harness_probe.js` (wall/block closest approach), `harness_overlap.js` (castle-wide tile-overlap
  audit — zero collisions), `run_place.ps1` (only the intentional `A7: item inside block at 3,3`).
- `progress_check.js` still 40/40 rooms, 6/6 amulet rooms, 5/5 chests, 5/5 gold keys.
- Harness gotcha found: `r.items` / `r.chests` only exist after a room is first entered
  (`spawnEntities` runs on `!r.built`), so record "home" positions *after* `enterRoom`.

## Run everything (one block, ~40 s)

```powershell
$tmp = "$env:TEMP\opencode"
$html = Get-Content E:\localAI\horor_igra_strata\index.html -Raw
$js = [regex]::Match($html, '(?s)<script>(.*)</script>').Groups[1].Value
Set-Content "$tmp\game_test.js" -Value ((Get-Content "$tmp\harness_head.js" -Raw) + "`n" + $js + "`n" + (Get-Content "$tmp\harness_tail.js" -Raw))
node "$tmp\game_test.js"        # main suite, 24 checks
& "$tmp\run_push.ps1"           # push + chest suite, 14 checks
& "$tmp\run_door.ps1"           # door alignment + passage suite, 6 checks
& "$tmp\run_place.ps1"          # placement audit (expect only: A7: item inside block at 3,3)
node "$tmp\game_overlap.js"     # castle-wide tile-overlap audit (expect TILE OVERLAPS: true)
node "$tmp\progress_check.js"   # progression solver
```
Rebuild `game_overlap.js` the same way (`harness_head.js` + `<script>` + `harness_overlap.js`).
Pillow composites run with `py -3.12 <script>.py`.

## IN PROGRESS — do this next

Nothing broken; everything below is green as of the last run. Open offers the user has NOT confirmed:

1. **`coffin` / `altar_bier` are still sprite-placed and off-grid** (same class of bug the chest had).
   Measured from `assets/sprites/coffin.png` frame 0 (91x98, manifest anchor `[35,90]`): opaque x
   `0..71`, base corners **L(0,69) F(20,87) R(71,49)**, base slopes **+0.9 / −0.745**, 72 px wide, and
   the front corner sits at art column 20 — so the sprite's base diamond does not match a 64x32 floor
   tile and the piece looks like it floats/leans. Fix the same way as the chest: keep the art, change
   only the anchor so the measured base centre lands on the tile centre. Applies to `coffin` (B2) and
   `altar_bier` (E1); check `statue` / `gallows` / `maiden` the same way afterwards.
2. **s/e gates show the latch side** (they reuse the art rows of their parallel back wall, per the
   manifest). If the user wants them facing into the room, the other orientation rows would need
   re-measuring (base corners + slope) before the shear math can be reused.
3. Optional: `assets/manifest.json` still lists `portcullis_left` / `portcullis_right` and the
   `portcullis_fall` sound, and `SPEC.md` still mentions the portcullis in the life-loss and sfx
   lists. All unused now; only remove if the user asks.

## Notes for the next visual pass
- Furniture now reads as one level tall; if the user wants the tall pieces (bed/pew/gurney) to look
  lower while still being 1 level, keep `OBJ_H` at 1 and only retune the drawn `ht`.
- `coffin` / `altar_bier` / `statue` / `gallows` / `maiden` are deliberately NOT pushable. If the
  user wants any of them movable, add the name to `OBJ_H` and delete it from `FIXED` — but do not
  move E1's `altar_bier` (Elsa sleeps on it) or B2's coffin (Vlad rises from it).
- Directory is NOT a git repo — changes are uncommitted; don't revert files.
