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

## Entering a scene mid-script (verified 2026-10-29: win ending + credits, work/qa/fin_en)
- `tools/debug/entry.lua --var SCRIPT=0x02C113` (after warp.py SCENE) starts the scene's VM at any script address
  with the scene's own group table (read from its stub, so it follows relocation): it writes a stub to $7F:FF80.
- `tools/lua/vmtrace.lua` logs every opcode fetch ("VM addr: bytes"; `--var LO=.. --var HI=..` to filter). Message
  opcodes: `28 g` selects group g of the scene table, `36 w n` / `34 w n` show message n; `04 addr24` calls native
  code, which may be another scene stub (nested script). `7C addr24`: screen setup before a section.
- Finale (1F63EF, script $02:BB88): the first part ends in a day-wait loop ($0A:B9C4: $06:80F4 / $03:9577) that
  needs the real hub; the race-day sections follow. Win ending = $02:C113 (group 0x11), then script $0A:F457
  (parade, Media Rings backdrop) and the credits ($0A:F703), ending on the car scene with "Fin" (held forever).
  Loss ending (group 0x12, "Dammit, I got crushed...") = $02:C1DC.
- warp.py finale --frames 15000 --script tools/debug/entry.lua --var SCRIPT=0x02C113 reaches the credits around
  frame 11500 (they run about 3000 frames).

## Story shops (verified 2026-10-29: work/play/parts2, work/play/tune)
- The Pro Street scene's "stub" ($03:AB5C) sets only the group, so warp to it with entry.lua:
  `warp.py pro_street --frames 2650 --mash 0 --script tools/debug/entry.lua --var SCRIPT=0x03AD78 --script
  tools/debug/poke.lua --var A1=0x17F9 --var V1=3 ... A4=0x17FC V4=3 --var A5=0x17FD --var V5=1` ("Welcome!").
  Shop type per shop = `$17F9 + $17E2` (0 buy car $03:C243, 1 sell $03:CABE, 2 tune $03:CDA4, 3 parts $03:D251);
  `$17FD` = the car (1 = Corolla Levin GT-Z). Then A (Welcome), A (open), pick, A.
- VS race: `tools/lua/p2mash.lua` presses controller 2 (no effect: the VS. COM car is the white one).
- VS 2-4 players (2026-11-13): the game greys out 2-4 PLAYERS unless it sees extra pads. Make a Mesen copy with
  them: `mkdir work/mesen_mt`, copy `Mesen` and `MesenCore.so`, symlink the rest of tools/mesen, and give its
  settings.json `Snes.Port2 = {"Type": "Multitap"}` plus `Port2A`-`Port2D` = `{"Type": "SnesController"}`
  (the config keys are Port2A-D, not Port2SubPorts). Run with `MESEN=$PWD/work/mesen_mt/Mesen` (or emu.py
  `--emu`). Mesen's `emu.setInput(.., 1)` never reaches port 2 under --testRunner, so `tools/lua/p2mirror.lua`
  copies player 1's pad bytes into players 2-4's (`$91/$96` -> `$92/$97`, `$93/$98`, `$94/$99`, `$95/$9A`,
  joypad routine $00:84B4). Route: tools/routes/vs_medley.txt (tour case vs_medley).
- Race controls (VS and story races): A = accelerator, X = clutch; with X held, the D-pad moves the shifter one
  notch per press on an H pattern (from neutral: Up = 1st, Down twice from 1st = 2nd, Right then Up = 3rd).
  Same inputs on the original and the English ROM give byte-identical APU port writes ($2140-$2143, the sound
  upload included) and the same speed / timer readouts through a Medley race (2026-11-13, user report of no
  engine sound and stalling acceleration: original behaviour, not a patch bug).

## Not covered yet
- Direct-table screens (shops' item lists, menus, races, results, RPG floors) are reached from inside scenes by
  choices; add routes per screen.
