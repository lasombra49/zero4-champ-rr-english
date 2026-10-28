# Debug tool: scene warp (verified 2026-10-28: exhibition scene reached from the hub, work/qa/warp_00AAA5)

## How the game runs scenes
- Event VM loop `$00:8D1D` (per frame; returns when `$5E-$60` = 0); opcode fetch `$00:8D4B`
  (`LDA [$5E] / TAX / JMP ($8D5B,x)`), table `$00:8D5B` (even opcodes).
- Opcode `04 <24-bit>` ($00:8E39) = call native code: push `$5E-$63`, `JSL $008E84` (= `JML [$0000]`), pop,
  then `$5E += 4` unless `$17B1` != 0.
- Each scene has an entry stub: `LDA #.. STA $61/$62/$63` (group table), `LDA #.. STA $5E/$5F/$60` (script),
  `JML $008D1D` (a nested VM session that RTLs when the scene ends). tools/inventory.py finds them (scene `src`).
- The hub (Akazawa's room, table 00F7DD) is a VM script in bank $01 around file 0xEEB1-0xF4BD that tests
  story RAM (`5E <addr> <value> <then> <else>`, e.g. month $1780) and calls the stubs with opcode 04.

## Debug build
- `python3 build.py --debug` -> build/zero4rr_debug.sfc = release + asm/debug.asm (never shipped).
- debug.asm hooks the opcode fetch: if `$7F:FFF8` != 0, clear it and call the stub at `$7F:FFF9-FFFB` like
  opcode 04 but without advancing the current script, so the hub resumes after the scene.

## Use
- `python3 tools/debug/warp.py regen` after every build (debug ROM + work/states/hub.mss from a cold boot).
- `python3 tools/debug/warp.py list`; `python3 tools/debug/warp.py exhibition [--frames N] [--mash N]`.
- Names: tools/debug/scenes.json. Scenes run with whatever story state the hub has (April 10, no car, unranked),
  so branches that depend on flags (rank, money, car) may differ from a real playthrough; set RAM with a
  `--script` (e.g. tools/debug/hudpoke.lua for date/rank) when a branch matters.

## Not covered yet
- Direct-table screens (shops' item lists, menus, races, results, RPG floors) are reached from inside scenes by
  choices; add routes per screen. Ending/credits: the finale scene 1F63EF needs the race won.
