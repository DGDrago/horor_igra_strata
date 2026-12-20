# STATUS4 — handoff memory (2026-12-20, session 5)

Read `STATUS.md`, `status2.md`, `status3.md` for full history (door shear math, harness recipe,
push/chest/inset work). This file records session 5: the **bug list pass**.

**State at end of session 5: everything green.** Main suite 24/24, push 14/14, door suite 6/6,
gate-order harness green, placement audit shows only the intentional `A7: item inside block at 3,3`,
overlap audit clean, torch layout OK, progression 40/40 rooms · 6/6 amulet rooms · 5/5 chests ·
5/5 gold keys · E1 reachable.

## Bug list status (`bug list.md`)

Items **1–8, 10–18 struck through** (all confirmed by the user in-game), 12 marked "(leave as is)".
**All 18 bug-list items closed** (struck in bug list.md; 12 "leave as is"). Open work: see IN PROGRESS.

## Done this session (all user-confirmed unless noted)

1. **H5 fire trap** moved to the hearth tile `tp:[[3,0]]`; wall-mounted flames damage the floor
   tile in front of them (hx/hy logic in `updateTraps`).
2. **coffin / altar_bier** drawn by measured base centre `(35.5,59)` via a `FIXA` override in
   `drawSheet` (manifest anchor 35,90 made them float).
3. **Torches** (#3): DESIGN torches filtered out in `resetDecor`; per-door torches generated from
   `FLAMPS={w:[[0,5],[0,8]], e:[[14,5],[14,9]], n:[[4,0],[7,0]], s:[[4,14],[8,14]]}` (e/s sit one
   tile *outside* the wall line after two user iterations). D5 moon moved (7,0)→(8,0).
4. **Bride** moved to tile (7,5), solid via `brideAt()` in `solidNear`/`supportAt`, depth 11.95;
   grounded landing-eject `else if(h.z<0.35 && solidNear(h.x,h.y,0)) ejectHero()`.
5. **Enemy entry grace**: `G.entryPos`/`G.entryGrace=1.5` in `enterRoom`; `updateEnemies` skips
   chase/damage during grace (except Vlad `state==="rise"`).
6. **Spikes** (#17 etc.): drawn at base centre (41,68.5) with `ctx.scale(1, 41/61)` squash so the
   plate matches the 2:1 iso grid; plate always visible (no early return on `t.h`); cycle 3.0 s =
   0.5 rise / 1.0 up / 0.5 lower / 1.0 retracted; `makeTrap` accepts phase offset `p[2]`.
   Rows (user-confirmed): B5 y=3,5,7,9 × x=3..9 (28 traps, phases 0/0.75/1.5/2.25);
   C3 y=4,6,8 × x=4..9 (18, phases 0/1/2, spiked_ball removed); G5 y=3,5,7,9 × x=3..10 (32,
   phases 0/0.75/1.5/2.25, key moved (7,9)→(7,10)). G6 keeps its spiked_ball.
7. **Iron maiden** redrawn as banded cabinet (a=0.34,b=0.3,ht=56, rivet bands, door seam);
   **gurney** redrawn as stretcher trolley (wheels, pale sheet, handles) — code-drawn, no asset.
   **UPDATE (session 5c): gurney redrawn again per user spec + reference photo** — flat pale
   slab (a=0.62,b=0.3,slabH=6, "#b6afa0") on 4 legs (legH=14) with caster wheels + metal hubs,
   lower shelf bar between the legs, push handles sticking out past both slab ends, floor shadow;
   no box body (the earlier version looked like a closed cupboard). Free 2D iso gurney assets
   searched — none matched the game's style (PS1 packs are 3D FBX/GLB; ThirdAngle modern pixel
   art), so code redraw. **Confirmed in-game (session 5c, "much better! fixed!")** — checked in B6.
    **Embalmer's table (session 5c, user reference photos)**: new decor type `embalmer_table`
    replaces `table` in C6 (The Embalmer's Study) at (8,6) — long white slab (a=0.85,b=0.32,
    slabH=6, "#e2dccd", dark rim stroke "#1e1c18") with 3 drain ridges on top, on two trapezoidal
    pedestal bases (legH=16, truncated pyramids), floor shadow. In `OBJ_H` (jumpable + pushable,
    same as table); `harness_push.js` updated to find `embalmer_table`. Other rooms' tables unchanged.
    **Gurney blood + embalmer corpse (session 5c, user request):** gurney slab top gets 5 fixed
    dark-red splash ellipses + 2 drip streaks down the front edge; embalmer_table gets a drawn
    corpse lying along the slab (4 grey body blobs + head at the -x end + lower-edge shading,
    visual only, deterministic fixed positions — no Math.random in draw code).
8. **G5 maiden** moved (4,4)→(11,1) (#18). **D8 statue** moved (6,3)→(6,6), centered (main-suite
   statue test updated to match).
9. **#11**: `prerenderRoom` back-wall door gaps draw **no wall block** behind the gate (`continue`)
   — floor shows through instead.
10. **Gate placement + draw order** (latest work, north confirmed, west + shadow-clip AWAITING
    user confirmation):
    - `drawDoor` has `NUDGE={n:[32,-16], w:[-64/3,-80/3], e:[0,0], s:[0,0]}[dr.side]` added to
      `x0/y0`. n gate: one tile north. w gate: one tile west + a little north, pulled back ~1/3
      tile east so its lower edge touches the floor tiles. Walkable gap/trigger/stop unchanged.
    - `drawWorld`: after the door loop, if the room has an **n** door, redraw north wall blocks
      `for x=DOOR_TILE.n[0]+2..12` (skip `r.height[idx(x,0)]===0`) at depth `x` via
      `drawNorthWallBlock(x)` → gate is BEHIND the wall on its right side. Same for **w**:
      `drawWestWallBlock(y)` for `y=DOOR_TILE.w[1]+2..12` → gate behind wall on its lower/left
      side. Both helpers replicate the prerenderRoom wall pass (`img:block_wall`,
      `setLift "brightness(1.9) contrast(1.06)"`, 2 stacked blocks).
    - Wall decor standing on a redrawn wall tile gets `d+=0.2` depth (n: `dcy===0 && dcx>=7`;
      w: `dcx===0 && dcy>=8`) so torches/moon stay visible.
    - `drawDoor` **clips the baked-in sprite shadow**: the door.png frames have a pure-black drop
      shadow below the art base line (1300+ px in closed frames); the drawImage is clipped to the
      half-plane above the base line — clip polygon in art space:
      we `[[21,194],[165,96]]`, ns `[[24,115],[152,194]]` (see code).
      **UPDATE (session 5b): shadow clip REMOVED for west doors** (user request) — `drawDoor`
      skips the clip when `dr.side==="w"`; n/e/s doors keep it.
    - **Floor between open gate wings** (session 5b, user request): new `drawGateFloorTiles(side)`
      draws 2 floor tiles at the nudged gate position — n: tiles `(5,-1),(6,-1)`; w: `(-1,6),(-1,7)`
      — using the gap tile's `FLOORS` texture with the prerender lift. Queued in `drawWorld` at
      depth `t[0]+t[1]-0.2`, i.e. just BEFORE the gate (`-0.1`), only when `dr.open` and side is
      n or w, so the open wings sit on top of continuous floor (no dark band between them).

## Test harness (all in `%TEMP%\opencode\`)

- Assembly pattern unchanged: extract `(?s)<script>(.*)</script>` from index.html, concatenate
  `harness_head.js + js + <tail>`, run with node.
- `harness_head.js` now stubs `clip: noop` on the fake ctx (needed by the door shadow clip).
- `harness_doorcheck.js` / `run_door.ps1`: NUDGE expectations `{n:[32,-16], w:[-64/3,-80/3]}` —
  gates verified 0.0 px against the nudged thresholds.
- NEW `harness_gateorder.js` → `game_order.js`: tags `drawDoor` and records `drawImage` of
  `img:block_wall`; expects n redraws x=7..12 (12 draws) and w redraws y=8..12 (10 draws), all
  AFTER the gate draw. `GATE ORDER OK: true`.
- Other suites from earlier sessions: `harness_place.js` (audits `r.decor`, allows wall decor at
  x/y 13 or 14), `harness_torch.js`, `harness_rows.js`, `harness_spawn.js`, `harness_bride.js`,
  `harness_spikes.js`, `harness_overlap.js`, `progress_check.js`, `run_push.ps1`, `run_place.ps1`.
- Pillow composites: `measure_bases.py`, `measure_spikes.py`, `spikes_maiden_check.py`,
  `gurney_check.py`, `coffin_bride_check.py` — run with `py -3.12 <script>.py`.

## Run everything (one block)

```powershell
$tmp = "$env:TEMP\opencode"
$html = Get-Content E:\localAI\horor_igra_strata\index.html -Raw
$js = [regex]::Match($html, '(?s)<script>(.*)</script>').Groups[1].Value
Set-Content "$tmp\game_test.js"    -Value ((Get-Content "$tmp\harness_head.js" -Raw) + "`n" + $js + "`n" + (Get-Content "$tmp\harness_tail.js" -Raw))
Set-Content "$tmp\game_overlap.js" -Value ((Get-Content "$tmp\harness_head.js" -Raw) + "`n" + $js + "`n" + (Get-Content "$tmp\harness_overlap.js" -Raw))
Set-Content "$tmp\game_order.js"   -Value ((Get-Content "$tmp\harness_head.js" -Raw) + "`n" + $js + "`n" + (Get-Content "$tmp\harness_gateorder.js" -Raw))
node "$tmp\game_test.js"        # main 24 checks
& "$tmp\run_push.ps1"           # push + chest 14
& "$tmp\run_door.ps1"           # door alignment + passage 6
& "$tmp\run_place.ps1"          # placement audit (expect only A7: item inside block at 3,3)
node "$tmp\game_overlap.js"     # expect TILE OVERLAPS: true
node "$tmp\game_order.js"       # expect GATE ORDER OK: true
node "$tmp\progress_check.js"   # 40/40 progression
```

## IN PROGRESS — do this next

1. **Confirmed in-game (session 5b, "great - fixed")** — struck/logged:
   - west gate position (`w:[-64/3,-80/3]`) + west wall redraw over the gate's south side;
   - door shadow clip: superseded — clip REMOVED for west doors per user request;
   - floor tiles between open gate wings (`drawGateFloorTiles`, n/w, open only).
2. **Bug #9 — portcullis** — **DONE session 5c, confirmed in-game ("fixed")** — struck in bug list.md:
   LAYOUT v3 (user: "same row west-east, wall to wall, different phases"): **6 bars per room in
   one row at y=6, covering x=1..12 wall to wall** — bars at x=1,3,5,7,9,11 (each 2 tiles),
   phases 0/0.983/1.967/2.95/3.933/4.917 (5.9 s cycle / 6). Tile side "n" (span along x) but
   **drawSide "w"** (user: "rotate sprites 90 degrees") -> `portcullis_left` sprite, grille face
   runs along the y-diagonal; `makeTrap` gained optional 5th tp element drawSide. Max 3 of 6 down at once -> the row always keeps open gaps. Rooms (5, chosen
   trap-free): **E2, E3, D5, D7, E8** (E8 item at (7,5) clear of row y=6). Earlier layouts
   superseded: pinwheel ring, then square ring (user rejected both). castle.json: `traps:
   ["portcullis"x6]` for the five; DESIGN `tp:[[x,y,side,phase]]`. Cycle (user timing):
   3.0 up / 0.7 fall / 1.5 down / 0.7 rise = 5.9 s. Falling/down bar: solid via `blockAtTile`
   + `portcullisTiles()` helper, crush damage when the bar lands on the hero (`updateTraps`
   portcullis case), `portcullis_fall` sfx on each drop. Draw: `portcullis_right` sprite,
   bottom anchored on floor line,
   raised 112*h px. Harness `harness_portcullis.js` / `run_portcullis.ps1` all green; door
   harness check changed to `PORTCULLIS ONLY IN CAGE ROOMS`.
   **FREEZE FIX (session 5c):** browser froze on room entry — `drawTrap` portcullis called
   `drawImage` with 7 args (invalid overload; canvas accepts 3/5/9) → exception killed the raf
   chain. Now 9-arg form `drawImage(im,0,0,64,144,dx,by,64,144)`. Node harnesses missed it (noop
   ctx); new `harness_strict.js` (strict canvas stub: NaN args, negative radii, drawImage arg
   count) + `harness_probe.js` (D8→E8 transition + 25 s run) now guard against it. Also: game
   http.server restarted pinned to `--directory E:\localAI\horor_igra_strata` port 8000.
   **E3 WALL-ART OCCLUSION (session 5c, corrected diagnosis):** user was right — the portraits
   right of the NORTH door (E3 has doors n/e/s; n door to E2) were covered by the redrawn north
   wall blocks (block x=9 depth 9 > portrait (8,0) depth 8.15 with the old +0.2 boost). The
   +1.2 boost fixes it; draw-order probe (`game_e3order.js` pattern: monkeypatch drawDecor/
   drawNorthWallBlock, enterRoom, driveFrames(1)) confirms blocks now draw before the portraits.
   My earlier raised-portcullis theory was WRONG (grille sprites never reach the portraits'
   screen x-range). No art re-placement needed (option A dropped). **CONFIRMED in-game
   (session 5c, "fixed").**
   **AMULET HUD FIX (session 5c):** floor amulets got `pid:p[2]||0` (p = position array -> pid 0),
   so pickups stored `G.pieces[0]` while the HUD wedges check `G.pieces[1..8]` -> wedge never
   drawn. Now `pid` from `AMULET_SOURCES.findIndex(...)+1` is used. Probe: floor rooms D1..A7 ->
   pid 1..6, chests A4/H6 -> pid 7/8, F5 pickup sets pieces[5], icon amulet_5 loads. Chest path
   was already correct. (No save system: a reload restarts the run, so pre-fix pieces are gone.)
   **CONFIRMED in-game (session 5c, "fixed").**
   **NEW CRIB (session 5c, user reference photo):** `crib` decor now drawn as a Victorian rocking
   cradle (dedicated drawDecor branch, vector iso like gurney/embalmer_table): oval spindle
   basket (rim ellipse RX=24.9 RY=10 ROT=0.307 from plan a=0.62 b=0.42), 16 barley-twist spindles
   (back half, pale mattress + quilt seams, front half), top/bottom rails, curved rockers with
   caster wheels, scroll arms, tall end posts with ball finials. Only crib in castle is H3 at
   (8,7)=I8. Strict-canvas render probe green. **CONFIRMED in-game (session 5c, "fixed").**
   **NEW SHELF (session 5c, user reference photo #2):** `shelf` decor now a tall open teak
   bookcase (dedicated drawDecor branch): grained back panel (#96601f + vertical grain lines),
   inner left side, five shelf boards with front-edge slivers, front frame + dark opening,
   overhanging 3-face top cap, four slim legs; 54 px tall, footprint a=0.28 b=0.45. Applies to
   all shelf decor (G4 H4/G10 etc.). Strict-canvas G4 render probe green.
   **NEW IRON MAIDEN (session 5c, user engraving):** `maiden` decor rebuilt from stacked tapered
   iron bands forming the female silhouette (plinth -> flared hips -> narrow waist -> shoulders
   -> domed head cap), rivet rows on front+side plates, door seam down the front centre, two
   hinge tabs on the right edge. 56 px tall. In B5 (10,3) and G5 (11,1) — note: no F6 room
   exists. Strict-canvas probes green in both. **CONFIRMED in-game (session 5c, "fixed").**
   **CANOPY BED IN B3 (session 5c, user request):** new decor type `canopy_bed` (crimson baldahin
   bed per user reference): crimson base + headboard, pale mattress, crimson coverlet + fold,
   two pillows, 4 posts with gold finials to PH=64, top frame + valance with gold bobble trim,
   crimson curtain panels at corners (far side + near corners, centre open). Solid (OBJ_H).
   Placed in Crimson Boudoir B3 at (11,5)=L6. Strict render probe + all suites green.
   **CONFIRMED in-game (session 5c, "ok") — BUT user then asked: "put it in the middle of the
   room". APPLIED (session 6):** in DESIGN B3 `d:`, `["canopy_bed",11,5]` -> `["canopy_bed",7,7]`
   `["canopy_bed",11,5]` -> `["canopy_bed",7,7]` (room centre; clear of item (8,4), enemy spawn
   (6,8), blocks (9,9)/(10,9), door row y=6; blood pool is paint-only). Strict B3 render
   probe green (solid at 7,7, old 11,5 clear), placement audit clean (only the intentional A7),
   overlap/gate-order/progression/main/push suites green. Door suite: 2 pre-existing failures
   reproduced with the bed reverted — E2 portcullis bars down during the harness door tests
   (CLOSED w 0.475 vs 0.453; PASS e lands 1,7.0 instead of 1,6.5) — unrelated to the bed.
   **CONFIRMED in-game (session 6, "correctly, that is fixed").**
   **GRID OVERLAY (session 5c, user request):** press **G** in-game to toggle `drawGrid()` —
   iso tile grid lines + chess labels at all four borders: columns A-N west->east (x=0..13),
   rows 1-14 north->south (y=0..13); tile A1 = (0,0). Used so the user can report positions.
   (Old text, user chose: "E3, D5, D7 with my timing":)
   mid-room cages, one per side N/S/E/W, open-sided cage, cycle ~3 s raised / 0.7 s fall /
   1.5 s down / 0.7 s rise; solid + damaging when down. E3, D5, D7 are currently trap-free
   (portcullis was deleted in session 4 — `makeTrap` branch, `drawTrap` block, `updateTraps`
   state machine and `pushFree` case were all removed; `portcullis_left/right` tiles and
   `portcullis_fall` sfx are still in the manifest, unused). Rebuild as cages, verify with a new
   harness, ask user to confirm in-game, then strike #9.

## SESSION 6

-> Continued and finalized in `status5.md` (session 6 handoff). All session-6 items CONFIRMED.

1. **Canopy bed -> room centre** — CONFIRMED (see above).
2. **GOD MODE cheat (Digit1)** — new `toggleGod()` + `G.god`/`G.godSnap`:
   - ON: snapshot `inv/pieces/amulet`, then `pieces[1..8]=true`, `amulet=8`; `damageHero` early-returns
     when `G.god` (invulnerable); locked doors open at d<1.8 without a key (lock NOT cleared, no key
     consumed; locked-thud feedback suppressed).
   - OFF: snapshot restored exactly; every door with a `lock` gets `open=false` again (both sides);
     damage works again. Real amulet pickups while god-on just mark the item taken (no amulet++ overflow).
   - Key changes: **Digit1 = god toggle**; item-slot select moved to **F1/F2/F3** (Digit2/Digit3 kept);
     HANDLED list + pause-screen help text updated; `gs.god` exposed in `syncGameState`.
   - Harness `harness_god.js` -> `game_god.js`: locked door D1 s->D2 (tapestry): god ON amulet 8 +
     invuln + pass-through; OFF restores inv/pieces/amulet, re-locks door, damage resumes — all green.
     Main/push/placement/overlap/gate-order/progression suites green. **CONFIRMED in-game
   (session 6, "fixed too").**
3. **PEW REDRAW (session 6, user reference photo)**: dedicated `pew` branch in `drawDecor` — tall
   back panel (40 px, far -x side), end panels stepping 30->18 px down to flared feet, red cushion
   (#8e1e28) on the seat frame, curved-arm stroke on the near end panel, floor shadow; wood #b98a5e.
   Footprint unchanged (a=0.3 b=0.62) so push/solid behaviour is identical. Strict render probe green
   in D4 (3 pews) + E4 (2 pews); main + push + overlap suites green. **CONFIRMED in-game
   (session 6, "fixed").**
4. **LONGER ENDING SCENE (session 6, user request)**: `updateEnding` no longer auto-finishes at 7 s —
   at t>=10 it shows "The bride awakens. Press any key." (msgT topped up so it stays on screen) and
   the scene HOLDS until any key is pressed; new `finishEnding()` (any key in `onKey` when
   `G.ending.t>=10`) then goes to the won screen. Bride `faint` anim extended to t<8.5 (wakes ~8.5 s).
   `harness_tail.js` win path updated: 620 frames -> expect still `playing` (holds >=10 s), Enter ->
   `won`, Enter -> `title`. Main + push suites green. **CONFIRMED in-game (session 6, "fixed").**
5. **CANOPY BED IN G2 (session 6, user request)**: Morwen's Bedchamber — plain `bed` at (8,5)
   replaced with `canopy_bed` at room centre (7,7); vampiress spawn `ep` moved (7,7)->(9,7) since the
   bed is solid. Strict G2 render probe green (bed solid, enemy not in bed tile); main/placement
   (only intentional A7)/overlap/spawn/progression suites green. **CONFIRMED in-game (session 6, "fixed").**
6. **BONEPILE REDRAW (session 6, user reference image)**: dedicated `bonepile` branch in `drawDecor` —
   pale mound (base + 3 lobes, #ddd6c2/#b3ab94), 7 jutting long bones with knobbed ends + 3 lying at
   the foot, 5 skulls (cranium + jaw + dark eye sockets), floor shadow; deterministic layout (seed from
   tile coords rotates/mirrors pile slightly, no Math.random). Footprint unchanged (generic 0.4x0.4) so
   push/solid identical. Strict probe green in A4 (3 piles) + C4 (2 piles); main/overlap/push green.
   NOTE: an OLD generic bonepile blob branch existed inside the furniture `else` block (line ~1270) and
   shadowed the new one — removed it (its `else` chain now starts at `maiden`); B5 strict probe re-run
   green after the brace fix. **CONFIRMED in-game (session 6, "fixed").**
7. **BLOOD-STAINED TABLES (session 6, user request)**: DESIGN flag `["table",x,y,"blood"]` on G6 (9,4)
   and F7 (4,4)+(9,9). Table branch: when tint==="blood" — broad dark-red wash + 8 splatter pools +
   spray flecks clipped to the top diamond, drip triangles off both slab edges, pools at the feet;
   deterministic seed from tile coords; blood moves with the table when pushed. Other tables unchanged.
   Strict probe green (G6 1 table, F7 2 tables, all solid); main/overlap/push/placement green.
   **CONFIRMED in-game (session 6, "fixed").** (Reported J-jump bug with "F" room codes — user
   retested, works; keyboard glitch, no code change.)

## Workflow rules (from the user)

- After each fix: tell the user to check it in-game; when they confirm, strike the item through
  (`~~...~~`) in `E:\localAI\horor_igra_strata\bug list.md` and save.
- Ask the user to clarify any unclear bug before acting. When the user says "do not start changes
  before you confirmed to me you understand" — restate the request and wait for "yes".
- Directory is NOT a git repo — changes are uncommitted; never revert files.
