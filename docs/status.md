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
  - VS tuning-points screen ("YOUR POINT") in English: tools/vspoints.py repacks block 0x191881 (2026-10-29).
  - VS menus: 13 clipped items widened (tools/vsmenu.py), VS RANKING in English (tools/vsrank.py default
    names, tools/rankbanner.py banners); all checked in-game.
  - In-game overflow probe: `tools/lua/overflow.lua` + `tools/overflow.py` (docs/re/windows.md); build writes
    build/segs.json.
  - Tank battle (Katashina) goes black from the warp: the original ROM does the same (JP debug ROM test), so it
    needs real story state, not a translation bug.
- **Next:**
  2. Run the overflow probe over every reachable list/menu (shops, tune menu, RPG, file/save menus) and fix.
  3. Car spec panel in VS car select still shows "1308000円" (a different drawer from PriceYen; also "cc", "ps",
     "kgm", "kg", "SEC" unit tiles: check which are Japanese) - find its tiles/code.
  4. Unreached screens: results/rankings, ending/credits (finale 1F63EF needs the race won), tank battle (needs
     story state), parts list with a car ($17FD; mechanic scenes end without a car).
  5. Re-check $7F:FFF0-FFF5 (VWF RAM) is untouched during races; release script (bps + README + qa_gate).
- **Open bugs:** Car-select 円 (Next 3).
- **Setup notes:** asar 1.91 built from source (AGENTS.md). build/jp_debug.sfc = original ROM + asm/debug.asm
  (pad the dump to 3 MB, apply with asar) for "is this the original game's behaviour?" checks; its hub state
  comes from the same name_ken route.
- **Waiting on the user:** nothing (D12/D13 can be revisited).
