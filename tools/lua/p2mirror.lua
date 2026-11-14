-- Players 2-4 copy player 1's buttons, so a route or play.py session drives every player in VS mode.
-- Mesen's emu.setInput only reaches port 1 in --testRunner runs, so this patches the game's own pad bytes
-- instead: the joypad routine at $00:84B4 stores auto-read pads as P1 $91/$96, P2 $92/$97, then reads the
-- multitap into $93/$98 (P3) and $94/$99, $95/$9A (P4) (docs/re/debug.md). Copy right after each store.
-- The game must see the extra pads to enable 2-4 PLAYERS: run with a Mesen whose settings.json has Port2 =
-- SnesController (2 players) or Multitap with Port2A-D (work/mesen_mt). P2_PORTS = pads to copy to (default 1).
local m, n = emu.memType.snesMemory, P2_PORTS or 1
local function copy()
  local lo, hi = emu.read(0x91, m), emu.read(0x96, m)
  emu.write(0x92, lo, m); emu.write(0x97, hi, m)
  if n >= 2 then emu.write(0x93, lo, m); emu.write(0x98, hi, m) end
  if n >= 3 then emu.write(0x94, lo, m); emu.write(0x99, hi, m); emu.write(0x95, lo, m); emu.write(0x9A, hi, m) end
end
emu.addMemoryCallback(L.safe(copy), emu.callbackType.exec, 0x0084D0, 0x0084D0, emu.cpuType.snes, m)
emu.addMemoryCallback(L.safe(copy), emu.callbackType.exec, 0x008511, 0x008511, emu.cpuType.snes, m)
