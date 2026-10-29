# Status

Updated at the end of every session. Keep it to what the next session needs; history is in git.

- **Phase:** script done (6-7); graphics survey + debug tool (2 + 8) nearly done; in-game width checks (7) started.
- **Done:**
  - Recon, identity/roundtrip/marker builds, relocation, VWF engine + font, all script tables translated and
    tone-reviewed (D8), name entry, HUD (D9/D10), RPG menus + battle panel (D11). See git log for detail.
  - Debug tool: scene warp (docs/re/debug.md); story flags (`tools/debug/flags.lua`), RPG party fill + MP
    (`party.lua`), RAM poke (`poke.lua`), story items + item screen (`items.lua`); route
    `tools/routes/kowloon_pick.txt` (six-member party pick). docs/re/debug.md lists the RAM it uses.
  - RPG checked in-game 2026-10-29: field Arts list, party-of-six pick (its names were still Japanese: fixed in
    rpgui.json), Mudo / Ball Pops battle panels, art LCD names, Dazed / Blind / Numb. Heal arts renamed Heal /
    Healmore / Healall (match the menu header).
  - Shop prices "¥1000" (D12): PriceYen in asm/main.asm + ¥ glyph in tools/hudfont.py; 7-digit case checked.
  - List padding fix: items with $56+ glyphs (narrow VWF) never got padded, leaving old pixels ("Diamond Ring |").
    $00:D91C now pads at least once (asm/main.asm ListPad + VwfDraw pad path).
  - Story item screen: circled 使 ("in use") -> circled ON (D13).
  - Digit "1" now 2 px each side (advance 6): "1 PLAYER" read as "1PLAYER". Lint clean.
  - In-game overflow probe: `tools/lua/overflow.lua` + `tools/overflow.py` (docs/re/windows.md); build writes
    build/segs.json.
  - Tank battle (Katashina) goes black from the warp: the original ROM does the same (JP debug ROM test), so it
    needs real story state, not a translation bug.
- **Next:**
  0. NEW (found 2026-10-29 01:30): the VS "YOUR POINT" tuning-points screen (after car select in VS, e.g.
     title -> VS -> 2 PLAYERS -> A through) is entirely Japanese: 18 part names + 終了, tile-drawn graphics (not in
     the script; the ROM has no encoded copy). Blocks loaded when it opens (f2488-2544 in work/qa/vs_pts, state
     work/states/vs_points.mss): 1A8022, 1AAA1B, 098B96, 12744D, 191881 (5FA022 = our relocated HUD file). Find
     which holds the name tiles/map (vramfind.py on a VRAM dump), then redraw with the story names (01BDE7/01C087).
     Story names exist: Big Turbo, Middle Turbo... reuse them (glossary).
  1. VS mode widths (docs/re/windows.md): 7 clipped items; widen per-item `$56` + recentre the tilemap row in
     bank $08. Layout mapped: `python -X utf8 tools/re/vsmenu.py` lists every $56 / map address / $42 site.
     Screens in bank $08: Players ($08:F539; tilemap rows $08:F6E6), Game Select ($08:F88B; rows $08:F9F4: $56
     9/3/4/4, maps $416A/$41CE/$422E/$428E), Course Select ($08:FB6D; rows $08:FDE2: names $56 7 at col 7,
     400m/1000m $56 5 at col 19 = two columns). $00:DD0C writes (3*$56+1)/2 columns at map $00/$01; each item
     has 64 tiles (32 columns) of VRAM, so widening fits. Plan: a build step that rewrites these immediates from
     the English px widths, centred on column 16.5 (start = (34 - cols) / 2). Game/Course Select + the course
     names with Top Speed are drawn elsewhere (src refs in banks $0A/$25/$27/$2F of table 036E2B).
     Routes: menus ignore input while printing, so "down" right after a screen opens is lost: wait ~150 frames.
  2. Run the overflow probe over every reachable list/menu (shops, tune menu, RPG, file/save menus) and fix.
  3. Car spec panel in VS car select still shows "1308000円" (a different drawer from PriceYen; also "cc", "ps",
     "kgm", "kg", "SEC" unit tiles: check which are Japanese) - find its tiles/code.
  4. Unreached screens: results/rankings, ending/credits (finale 1F63EF needs the race won), tank battle (needs
     story state), parts list with a car ($17FD; mechanic scenes end without a car).
  5. Re-check $7F:FFF0-FFF5 (VWF RAM) is untouched during races; release script (bps + README + qa_gate).
- **Open bugs:** VS menu items clipped (Next 1). Car-select 円 (Next 3).
- **Setup notes:** asar 1.91 built from source (AGENTS.md). build/jp_debug.sfc = original ROM + asm/debug.asm
  (pad the dump to 3 MB, apply with asar) for "is this the original game's behaviour?" checks; its hub state
  comes from the same name_ken route.
- **Waiting on the user:** nothing (D12/D13 can be revisited).
