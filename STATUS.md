# STATUS — Amulet of the Dead Bride (session memory, 2026-12-19)

Read `status2.md` (session 3) and `status3.md` (session 4: furniture jumpable + pushable) for the
latest state; this file holds the older history and the harness recipe.

Game: single-file `index.html` (all code inline) + `assets/` pack + `castle.json`.
All fixes so far are already applied in `index.html`. Directory is NOT a git repo; changes uncommitted.

## Test harness (no browser available)
Assembly + run (PowerShell):
```
$tmp = "$env:TEMP\opencode"
$html = Get-Content E:\localAI\horor_igra_strata\index.html -Raw
$m = [regex]::Match($html, '(?s)<script>(.*)</script>')
$js = $m.Groups[1].Value
$full = (Get-Content "$tmp\harness_head.js" -Raw) + "`n" + $js + "`n" + (Get-Content "$tmp\harness_tail.js" -Raw)
Set-Content "$tmp\game_test.js" -Value $full
node "$tmp\game_test.js"
```
- Harness files: `%TEMP%\opencode\harness_head.js` (browser stubs; canvas stub fn is `stubCanvas`, game has its own `makeCanvas`; getImageData/putImageData/transform/setTransform stubs already added), `harness_tail.js` (23-check driver), `progress_check.js` (lock/key solver).
- Last full run: **all 23 checks pass** (with shear door code in place).
- Offline door visual check: PowerShell System.Drawing composite → `%TEMP%\opencode\door_shear_check2.png` (parallelogram DrawImage with `[System.Drawing.PointF[]]` of 3 corners tl/tr/bl; crop door rows to separate bitmaps first — DrawImage overload with srcRect+points fails).

## Completed fixes (verified)
0. F8/H5 "floating brown square" by north wall = `hearth` decor hitting the generic fallback box in `drawDecor`. Added a proper `hearth` branch. First attempt was camera-facing (looked like an inverted doghouse) — rewritten in WALL-PLANE space: `ctx.transform(1,0.5,0,1,sx,fy)` shears the masonry onto the wall edge (base line slope +0.5, verticals stay vertical, same trick as drawDoor); floor slab is a separate floor-plane parallelogram. Narrowed to ~1.5 tiles wide so it can't overlap the door gap; H5 hearth moved (6,0)→(4,0) because H5 has a north door. Composite: `%TEMP%\opencode\hearth_check2.ps1` → `hearth_check2.png`. Harness head gained `quadraticCurveTo/bezierCurveTo/rect/arcTo` stubs. F8 hearth later moved (5,0)→(11,0) = eastern end of north wall (spans tiles 10.25–11.75, clear of the 6–7 door gap and corner); its torch moved (10,0)→(9,0) so the hearth doesn't cover it. Floor slab follows automatically (drawn relative to hearth tile).
1. Doors passable across full 2-tile span (`PC_SPAN2`, line ~414).
2. Furniture solid (`r.solid` mask, `tilePassable`/`supportAt`).
3. Doors shut behind hero: on-exit close in `tryExitDoor` + auto-close in `updateHero` when hero >4.2 tiles from an open unlocked door (re-open <1.6). Locked doors NEVER auto-close (single-use keys).
4. Block collision inset `solidNear()` (grounded center kept ≥0.72 from block/furniture/sliding-block tile centers; z>0.35 exempt so jump-on/ride works). Applied to hero (`moveAxis`) and `moveEnemy`. Hero depth `+0.02` fudge removed. Depth-sorting trick was tried and REVERTED per user — blocks must physically block, not hide.
5. Wall top-block framing over door gaps ONLY for back walls (n/w) in `prerenderRoom`; e/s doors have no wall. FIXED 2026-12-19: framing block is now drawn INLINE in the depth-sorted wall loop (gap tile draws only its k=2 block). The old separate-after-walls pass painted the gap tile's framing over the next tile's top face → "missing upper wall tile right of north door". Composite: `%TEMP%\opencode\wallframe_check.ps1` → `wallframe_check.png`.
6. Door translucency fixed: `flattenDoorAlpha()` at boot (any alpha>0 → 255 on `sprite:door`).
7. `moon` decor renders as glowing moonlit window (was brown fallback box). Lock rune = colored diamond+keyhole in `MANIFEST.lockColors` color.
8. Door height ~2 tiles: shear transform in `drawDoor` (replaced vertical squash).

## Door alignment/rotation fix (2026-12-19, APPLIED — awaiting user browser check)
User report was: "northern door aligned with the wall, but not in the middle of the length of the wall, and side doors (east and west) rotated even more than before."

Current `drawDoor` (search `function drawDoor`):
```js
const S=0.5, Sv=0.62;
let m,base;
if(dr.open){ m=rowIdx===1?0.53:-0.72; base=rowIdx===1?-2.4:-7.8; }
else       { m=rowIdx===1?0.599:0.711; base=rowIdx===1?6.2:5.1; }
const p=0.5*S-m*Sv;
const x0=sx-93*S, y0=sy-base*Sv-151*Sv-93*p;
ctx.save(); ctx.transform(S,p,0,Sv,x0,y0);
ctx.drawImage(im, 0, row*222, 201, 222, 0, 0, 201, 222);
ctx.restore();
```
Anchor: `sx=scrX(t[0],t[1]), sy=scrY(t[0],t[1])+16` where `t=DOOR_TILE[dr.side]` (single tile, line 412).

### Measured facts (from door.png pixel scan, sheet 201x3552, 16 rows of 201x222, anchor [93,151])
- Row 1 (closed n/s): bottom-edge slope **+0.608** (down-right).
- Row 7 (closed w/e): bottom-edge slope **−0.748** (down-LEFT — art is drawn for a wall running down-left!).
- Row 9 (open n/s): ~+0.67 (noisy, irregular bottom). Row 15 (open w/e): ~−0.57.

### Root causes
1. **Rotation bug = sign error.** Wall screen slopes: n/s walls run along x-axis → slope **+0.5**; w/e walls run along y-axis (+1 tile = screen (−32,+16)) → slope **−0.5**. Code forces +0.5 for ALL doors and uses m=+0.711 for row 7 (should be −0.748). Transform maps sprite slope m to screen slope (p+Sv·m)/S, so target slope T gives **p = T·S − m·Sv**.
   Correct values (S=0.5, Sv=0.62):
   - n/s closed: m=+0.608, T=+0.5 → p≈−0.127
   - w/e closed: m=−0.748, T=−0.5 → p≈+0.214
   - n/s open: m=+0.53, T=+0.5 → p≈−0.079
   - w/e open: m=−0.72, T=−0.5 → p≈+0.196
2. **Centering bug.** Door anchored at `DOOR_TILE` single-tile center (e.g. n=[7,0]) but the opening spans `PC_SPAN2` tiles 7+8 → door sits 16px off the opening center. Fix: anchor at span midpoint: n:(7.5,0), s:(7.5,13), w:(0,7.5), e:(13,7.5) → `sx=scrX(mid), sy=scrY(mid)+16` (base line through mid with slope T passes through the same wall-base line as before).
3. `base` (sprite bottom-edge y at column 93 minus 151) should be re-measured with the new shear: row1 ≈ +2, row7 ≈ −1 (old values 6.2/5.1 were calibrated against the wrong shear). Verify vertically with the offline composite; wall face bottom at tile (i,0) k=1 is scrY+32.

### Fix applied (2026-12-19)
- `drawDoor` now: anchors at `PC_SPAN2` midpoint (`mx,my`), uses `T=+0.5` for n/s and `T=-0.5` for w/e, `m` = +0.608/−0.748 closed, +0.53/−0.72 open, `p=T*S-m*Sv`, closed `base` = +2 (n/s) / −1 (w/e).
- Second pass (user: doors still off-center): the OPENING itself was cut at tiles 7–8 while walls span 0–13 (center 6.5). Moved all door tiles: `DOOR_TILE` = {w:[0,6], e:[13,6], n:[6,0], s:[6,13]}, `PC_SPAN2` = 6+7 tiles, nb-zeroing = {w:[0,7],n:[7,0],e:[13,7],s:[7,13]}. Harness tail west-door position updated (y 8→7).
- Offline composite: `%TEMP%\opencode\door_shear_check3.ps1` → `door_shear_check3.png` (walls tiles 5–8 n+w, red wall-bottom guidelines, both closed gates). Verified: gates parallel, centered on openings, bottom edges on wall base line.
- Full 23-check node suite + progress_check re-run: **all pass**, 40 rooms / 8 amulets / 5 chests / 5 gold keys reachable.
- Open-door `base` values (−2.4 / −7.8) kept from previous calibration; open-door art is irregular, visual arbiter.

## Other notes
- Debug room jump: press `J` then type a 2-char room code (e.g. `D8`, case-insensitive; auto-commits at 2 chars, Enter commits, Backspace deletes, Escape cancels). `dbgBuf`/`dbgJump()` near `onKey`; uses `enterRoom(id,"n")` (hero lands at ENTRY_POS n = 7,1 facing s). Invalid code → "no room XX" message, room unchanged. `KeyJ` added to HANDLED.
- Jump physics: vz=5, g=12; relaxed tile entry `sup<=z+0.35` + mid-jump snap enable jumping onto 1-high blocks (A7 ledge amulet test).
- Harness gotchas: `Math.round(x.5)` rounds up (test positions use .45/.6 offsets); stub canvas methods must exist for anything drawDoor/drawDecor calls (transform/setTransform now stubbed).
- All 117 manifest assets exist; progression solver confirms all 40 rooms + 8 amulets + 5 chests + 5 gold keys reachable.
- User playtests in browser and reports via screenshots; expect iterative visual tuning of Sv (0.62) / m if slight tilt remains.
