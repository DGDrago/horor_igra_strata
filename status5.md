# STATUS5 — handoff memory (2026-12-20, session 6)

Read `STATUS.md`, `status2.md`, `status3.md`, `status4.md` for full history (door shear math,
harness recipe, push/chest/inset work, torch/portcullis/gate work, gurney/embalmer/crib/shelf/
maiden/canopy-bed redraws). This file records session 6.

**State at end of session 6: everything green, all session-6 changes user-confirmed in-game.**
Main suite 24/24 (win path now includes the 10 s ending hold), push 14/14, placement audit shows
only the intentional `A7: item inside block at 3,3`, overlap audit clean, gate order OK,
progression 40/40 rooms · 6/6 amulet rooms · 5/5 chests · 5/5 gold keys · E1 reachable.
Door suite: 2 PRE-EXISTING failures (see KNOWN ISSUES) — verified identical with session-6 changes
reverted, not caused by this session.

## Done this session (ALL user-confirmed in-game)

1. **Canopy bed -> B3 room centre**: DESIGN B3 `["canopy_bed",11,5]` -> `["canopy_bed",7,7]`.
2. **GOD MODE cheat (Digit1)**: new `toggleGod()` + `G.god`/`G.godSnap` in `G`.
   - ON: snapshot `inv/pieces/amulet`; `pieces[1..8]=true`, `amulet=8`; `damageHero` early-return
     when `G.god`; locked doors open at d<1.8 without a key (lock NOT cleared, no key consumed,
     locked-thud suppressed). Real amulet pickups while god-on just mark item taken (no amulet++).
   - OFF: snapshot restored; every door with `lock` gets `open=false` again (both sides); damage back.
   - Item-slot select moved **Digit1 -> F1/F2/F3** (Digit2/3 kept; user chose this). HANDLED list +
     pause help text updated; `gs.god` exposed in `syncGameState`. Harness `harness_god.js` green
     (D1 s->D2 tapestry door pass-through, full restore on toggle-off).
3. **PEW REDRAW** (user photo): dedicated `pew` branch in `drawDecor` — tall back panel 40 px,
   end panels stepping 30->18 px to flared feet, curved-arm stroke, red cushion (#8e1e28), wood
   #b98a5e. Footprint unchanged (a=0.3 b=0.62). Applies to D4 (3) + E4 (2).
4. **LONGER ENDING SCENE**: `updateEnding` no longer auto-finishes at 7 s. At t>=10 shows
   "The bride awakens. Press any key." (msgT topped up each frame) and HOLDS until any key;
   `finishEnding()` (called from `onKey` when `G.ending.t>=10`) -> won screen. Bride `faint` anim
   now t<8.5. `harness_tail.js` win path updated: 620 frames -> still `playing`, Enter -> `won`,
   Enter -> `title`.
5. **CANOPY BED IN G2** (Morwen's Bedchamber): plain `bed` at (8,5) replaced with `canopy_bed` at
   centre (7,7); vampiress spawn `ep` moved (7,7)->(9,7) (bed is solid).
6. **BONEPILE REDRAW** (user image): dedicated `bonepile` branch — pale mound + 7 jutting knobbed
   long bones + 3 at foot + 5 skulls (cranium/jaw/eye sockets), deterministic seed from tile coords.
   GOTCHA: an OLD blob branch for bonepile lived INSIDE the furniture `else` block (~line 1270) and
   shadowed the new one — removed it; its `else` chain now starts at `maiden` (watch the braces:
   removing the block also required deleting the extra closing `}` before `ctx.restore()`).
7. **BLOOD-STAINED TABLES**: DESIGN flag `["table",x,y,"blood"]` on G6 (9,4), F7 (4,4)+(9,9).
   Table branch: `tint==="blood"` = wash + 8 splatter pools + flecks clipped to top diamond, drip
   triangles off slab edges, pools at feet; moves with the table when pushed. `tint` guard:
   `(tint&&tint!=="blood")?tint:"#4a3320"` so the flag never becomes a fill colour.

## Test harness (all in `%TEMP%\opencode\`)

- Assembly pattern unchanged (`harness_head.js + js + <tail>`); strict probes:
  `harness_head.js + harness_strict.js + js + <tail>`.
- NEW tails this session: `harness_god.js`, `harness_pew.js`, `harness_g2bed.js`,
  `harness_bonepile.js`, `harness_tableblood.js`, `harness_bed2.js` (B3 strict render).
- `harness_tail.js` UPDATED for the 10 s ending hold (see #4).
- Run everything (one block):

```powershell
$tmp = "$env:TEMP\opencode"
$html = Get-Content E:\localAI\horor_igra_strata\index.html -Raw
$js = [regex]::Match($html, '(?s)<script>(.*)</script>').Groups[1].Value
Set-Content "$tmp\game_test.js"    -Value ((Get-Content "$tmp\harness_head.js" -Raw) + "`n" + $js + "`n" + (Get-Content "$tmp\harness_tail.js" -Raw))
Set-Content "$tmp\game_overlap.js" -Value ((Get-Content "$tmp\harness_head.js" -Raw) + "`n" + $js + "`n" + (Get-Content "$tmp\harness_overlap.js" -Raw))
Set-Content "$tmp\game_order.js"   -Value ((Get-Content "$tmp\harness_head.js" -Raw) + "`n" + $js + "`n" + (Get-Content "$tmp\harness_gateorder.js" -Raw))
Set-Content "$tmp\game_god.js"     -Value ((Get-Content "$tmp\harness_head.js" -Raw) + "`n" + $js + "`n" + (Get-Content "$tmp\harness_god.js" -Raw))
Set-Content "$tmp\game_bonepile.js" -Value ((Get-Content "$tmp\harness_head.js" -Raw) + "`n" + (Get-Content "$tmp\harness_strict.js" -Raw) + "`n" + $js + "`n" + (Get-Content "$tmp\harness_bonepile.js" -Raw))
Set-Content "$tmp\game_tableblood.js" -Value ((Get-Content "$tmp\harness_head.js" -Raw) + "`n" + (Get-Content "$tmp\harness_strict.js" -Raw) + "`n" + $js + "`n" + (Get-Content "$tmp\harness_tableblood.js" -Raw))
node "$tmp\game_test.js"        # main 24 checks + ending hold
& "$tmp\run_push.ps1"           # push + chest 14
& "$tmp\run_door.ps1"           # door suite (2 known pre-existing fails, see KNOWN ISSUES)
& "$tmp\run_place.ps1"          # placement audit (expect only A7: item inside block at 3,3)
node "$tmp\game_overlap.js"     # expect TILE OVERLAPS: true
node "$tmp\game_order.js"       # expect GATE ORDER OK: true
node "$tmp\game_god.js"         # expect GOD TEST DONE, all true
node "$tmp\game_bonepile.js"    # expect BONEPILE PROBE DONE
node "$tmp\game_tableblood.js"  # expect TABLE BLOOD PROBE DONE
node "$tmp\progress_check.js"   # 40/40 progression
```

## Session 7 (2026-12-20)

1. **Door suite FIXED** (see KNOWN ISSUES #1) — harness-only `freezePC()` in `harness_doorcheck.js`;
   suite fully green (all stops 0.453, all landings 0.00). No game code changed.
2. **Backup**: full copy of the project at `E:\localAI\horor_igra_strata_backup_2026-12-20` (made
   before the cleanup; restore from it if anything ever looks wrong).
3. **Code streamlining (groups A+B, user-approved)** — dead code removed from `index.html`,
   zero behavior change, full suite re-run green afterwards, **user-confirmed in-game**.
   - Dead fields/constants: `G.lostT` (replaced by initialized `G.grid:false`), `INWARD`,
     `r.entrySide` (+ unused `side` var in enterRoom), zombie `e.speed`, `frame:0` in
     makeEnemy/makeHero, `wasOn`/`wasRise` trap flags, spiked_ball `sndT`, redundant
     `it==="iron_key:"` in tryUse, redundant `s.chest!==0` in AMULET_SOURCES findIndex.
   - Unreachable branches: ghost `state==="appear"/"vanish"` in drawEnemy, hero
     `lives<=0 -> death anim` in drawHero (loseGame switches screens first).
   - `playSfx` dropped its never-used `opts` (rate/delay) parameter; `consumeItem` no-op if removed.
   - `drawDecor` fallback: DIMS table deleted (all 6 named entries shadowed by dedicated branches;
     plain `bed` no longer exists in DESIGN) -> single generic isoBox fallback; `bed:1` removed from OBJ_H.
   - Vestigial enemy states `"lurk"/"fly"` and the redundant `e.state="chase"` assignment removed
     (only `"rise"` is ever tested; the rise->chase transition at riseT>1.3 KEPT — it is functional).
   - Dead `dc[4]==null` guards removed in updateDecor/drawDecor/drawWorld (resetDecor always sets
     dc[4]/dc[5]); drawTrap fire `anim` init cleaned.

## KNOWN ISSUES / open threads

1. **Door suite 2 pre-existing failures** (`run_door.ps1`) — **FIXED 2026-12-20 (session 7)**.
   Was: `CLOSED DOOR SYMMETRIC: false` (w stops 0.475 vs 0.453) and `DOORS PASSABLE ... LANDED
   CENTRED: false e` (lands 1,7.0 instead of 1,6.5). Cause: E2 portcullis bars sometimes down while
   the harness walks its door tests through E2. Fix (harness-only, `harness_doorcheck.js`): `freezePC()`
   sets every portcullis trap `pt=-1e9; h=1; wasDown=false` (cycle branch `p<3.0` keeps bars raised
   forever); `enterRoom` and `driveFrames` are wrapped to call it after every room entry and frame
   batch. Suite now fully green: all stops 0.453, all landings off by 0.00. No game code changed.
2. **J-jump + "F" room codes**: user reported once ("Nothing to use" when typing F5), then it
   worked — keyboard glitch, no code change. Suspect if it ever recurs: `pressed.KeyF` -> `tryUse()`
   in the update loop fires while dbgBuf room-code typing is active (global keydown sets `pressed`
   regardless of the dbgBuf swallow in `onKey`). Guard would be `if(pressed.KeyF && dbgBuf===null)`.
3. **Item effects reference** (asked by user, no change made): holy water (F, thrown) kills ghosts
   only; candle repels ghosts (<3 tiles); crucifix repels vampires/vampiresses (<3.2 tiles);
   torch KILLS zombies (<1.5 tiles); bats and rising Vlad unaffected by all.

## Workflow rules (from the user)

- After each fix: tell the user to check it in-game; when they confirm, mark it CONFIRMED in the
  status file (bug-list items get struck through `~~...~~` in `E:\localAI\horor_igra_strata\bug list.md`).
- Ask the user to clarify any unclear bug before acting. When the user says "do not start changes
  before you confirmed to me you understand" — restate the request and wait for "yes".
- Directory is NOT a git repo — changes are uncommitted; never revert files.
- Game served at http://localhost:8000 via python http.server pinned `--directory
  E:\localAI\horor_igra_strata` (was PID 20332 at end of session 6; restart if dead).
