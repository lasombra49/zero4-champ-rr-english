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

## Story flags and the security-job RPG (verified 2026-10-29)
- Story flags: bit (n & 7) of `$1700 + (n >> 3)` ($00:A9EC). Event opcode `52 n addr` jumps if flag n is set
  (`54` likely the inverse); `80 addr16 v` stores a byte; `6A` is a yes/no choice. `tools/debug/flags.lua
  --var SET=0x28` sets flags before the warp.
- Security job (script $08:F258): flag 0x28 = Kowloon Building unlocked -> intro + six-member party pick (map 2 of
  block 0E5224), flag 0x29 = intro seen; without 0x28 the script sets the party to Akazawa alone (Harbor Building).
- Party: slot ids `$18E7-$18EC` (0 Akazawa, 1 Akane, 2 Marian, 3 Shoko, 4 Mudo, 5 Silver Ball Pops, FF empty);
  records 0x1C bytes at `$1900 + 0x1C * slot` (+0A level, +0C/+0E HP/max, +10/+12 MP/max, +14.. stats), built by
  the init loop $07:83FC from SRAM $70:0600 + 0x10 * id. `tools/debug/party.lua` fills the slots at that init
  (everyone) and with `--var MP=1` holds 99 MP. Field menu: L opens it; icons `$18C0+` (Items, Arts, Equip, then
  Heal / Healmore / Healall / Revive while someone knows them); header words table $07:DC68.
- Battle: actor offsets per party slot 0x80 / 0x60 / 0xA0 into `$0D00` (+03 char id, +04 status: 02 Dazed,
  08 Blind, 04 Numb), command LCD shows the status word instead of the name ($08:A40B). `tools/debug/poke.lua`
  holds bytes, e.g. `--var A1=0x0D64 --var V1=0x82` = slot 1 Dazed.
- Routes/states: warp security_job --frames 3700 with flags.lua SET=0x28 --state-out work/states/kowloon_intro.mss,
  then `tools/routes/kowloon_pick.txt` ends on the pick screen. Picking Mudo + Ball Pops and walking down/up in the
  Kowloon field gives an encounter (Ballerina x3) in a few hundred frames.

## Not covered yet
- Direct-table screens (shops' item lists, menus, races, results, RPG floors) are reached from inside scenes by
  choices; add routes per screen. Ending/credits: the finale scene 1F63EF needs the race won.
