-- Text viewer for the DEBUG build: show every message of a scene table in its own window, in order, so each line
-- is seen in game (with tools/lua/overflow.lua watching for clipping) even where the story never reaches it.
-- Writes an event script to WRAM: `28 00` (group 0), `36 SPEAKER n` for n = FIRST..FIRST+COUNT-1, then `50 lo hi`
-- jumping to itself (the VM idles there), plus a scene stub at $7F:FF80 (group table from the scene's own stub
-- STUB, script = the WRAM one) and the warp request (asm/debug.asm). Mash A to page through.
-- Globals: STUB (scene stub, tools/debug/scenes.json via warp.scenes()), COUNT, FIRST (default 0), SPEAKER (1).
--   emu.py build/zero4rr_debug.sfc --state-in work/states/hub.mss --script tools/debug/textview.lua
--          --var STUB=0x02B163 --var COUNT=65 --mash 30      (tools/textview.py runs every scene table)
local m = emu.memType.snesMemory
assert((STUB or GROUP) and COUNT, "set --var STUB=0x.. (or GROUP=0x.. = the group table) --var COUNT=n")
local base, stub = 0x7FF000, 0x7FFF80
local first, spk = FIRST or 0, SPEAKER or 1
L.on_frame(function(f)
  if f ~= (AT or 30) then return end
  local s = {0x28, 0x00}
  for n = first, first + COUNT - 1 do
    s[#s + 1] = 0x36; s[#s + 1] = spk; s[#s + 1] = n
  end
  local loop = base + #s
  s[#s + 1] = 0x50; s[#s + 1] = loop & 0xFF; s[#s + 1] = (loop >> 8) & 0xFF
  for i, b in ipairs(s) do emu.write(base + i - 1, b, m) end
  local g = GROUP or (emu.read(STUB + 1, m) | (emu.read(STUB + 5, m) << 8) | (emu.read(STUB + 9, m) << 16))
  local code = {}
  local function lda_sta(v, zp) for _, b in ipairs({0xA9, v, 0x85, zp}) do code[#code + 1] = b end end
  lda_sta(g & 0xFF, 0x61); lda_sta((g >> 8) & 0xFF, 0x62); lda_sta((g >> 16) & 0xFF, 0x63)
  lda_sta(base & 0xFF, 0x5E); lda_sta((base >> 8) & 0xFF, 0x5F); lda_sta((base >> 16) & 0xFF, 0x60)
  for _, b in ipairs({0x5C, 0x1D, 0x8D, 0x00}) do code[#code + 1] = b end
  for i, b in ipairs(code) do emu.write(stub + i - 1, b, m) end
  emu.write(0x7FFFF9, stub & 0xFF, m); emu.write(0x7FFFFA, (stub >> 8) & 0xFF, m); emu.write(0x7FFFFB, stub >> 16, m)
  emu.write(0x7FFFF8, 1, m)
  L.log(string.format("textview: group %06X, messages %d-%d, script at %06X", g, first, first + COUNT - 1, base))
end)
-- log which message the VM is on (opcode fetch at a 36 in our script), so a shot can be matched to its message
emu.addMemoryCallback(L.safe(function()
  local pc = emu.read(0x5E, m) | (emu.read(0x5F, m) << 8) | (emu.read(0x60, m) << 16)
  if pc >= base and pc < base + 2 + 3 * COUNT and emu.read(pc, m) == 0x36 then
    local n = emu.read(pc + 2, m)
    if n ~= LAST then LAST = n; L.log(string.format("MSG %d f%d", n, L.frame)) end
  end
end), emu.callbackType.exec, 0x008D4B, 0x008D4B, emu.cpuType.snes, m)
