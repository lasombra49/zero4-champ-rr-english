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
  - Car spec panel 円 -> YEN (tools/carpanel.py, block 0x1B0002, style of its SEC label); checked in VS car select.
  - RPG Arts popup short labels (D14, tools/shortarts.py) and matching battle LCD labels.
  - Save slots: "0 days" fits (asm/main.asm, 4 sites widened).
  - In-game overflow probe: `tools/lua/overflow.lua` + `tools/overflow.py` (docs/re/windows.md); build writes
    build/segs.json.
  - Tank battle (Katashina) goes black from the warp: the original ROM does the same (JP debug ROM test), so it
    needs real story state, not a translation bug.
- **Next:**
  2. Overflow probe: done for all 26 scene warps (tools/debug/sweep.sh) + static list check (tools/re/listwidths.py);
     still worth probing story shops' item lists with a car owned (parts lists) when reachable.
  4. Unreached screens: results/rankings, ending/credits (finale 1F63EF needs the race won), tank battle (needs
     story state), parts list with a car ($17FD; mechanic scenes end without a car).
  5. Release script (bps + README + qa_gate). (VWF RAM $7F:FFF0-FFF5: checked untouched during a VS race.)
  6. VS race results screen not seen: with 2 controllers plugged in, the VS. COM opponent never leaves the line,
     so the race never ends; same with one controller. Check on the JP debug ROM (build/jp_debug.sfc) whether
     the original does this from a scripted run (likely needs input), then look at the results screen.
- **Open bugs:** none logged.
- **Setup notes:** asar 1.91 built from source (AGENTS.md). build/jp_debug.sfc = original ROM + asm/debug.asm
  (pad the dump to 3 MB, apply with asar) for "is this the original game's behaviour?" checks; its hub state
  comes from the same name_ken route.
- **Waiting on the user:** nothing (D12/D13 can be revisited).
