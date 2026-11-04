# Status

Updated at the end of every session. Keep it to what the next session needs; history is in git.

- **Phase:** 1.0 built (2026-11-04): release/v1.0/Zero4ChampRR_EN_v1.0.zip, patched CRC32 BCB442F3, visual-QA
  gate 101/101 sheets (tools/tour.py, docs/visual-qa-brief.md, 3 review rounds, fixes D20). Publishing: this
  session may not create GitHub releases (403); the user runs `gh release create` (notes in release/v1.0/notes.md).
  The repo is private: making it public is the user's call.
- **Done:**
  - Recon, identity/roundtrip/marker builds, relocation, VWF engine + font, all script tables translated and
    tone-reviewed (D8), name entry, HUD (D9/D10), RPG menus + battle panel (D11). See git log for detail.
  - Debug tool: scene warp, mid-script entry (`tools/debug/entry.lua`), native warps for the minigames, story
    flags, RPG party, RAM poke, story items (docs/re/debug.md). Probes: `tools/lua/vmtrace.lua` (event VM),
    `loadlog.lua` (graphics loads), `overflow.lua`, `p2mash.lua`.
  - Shop prices ¥ (D12), circled ON (D13), RPG art labels (D14/D15 Heal 1/2/3), save slots, VS mode screens.
  - 2026-10-29/11-04: win ending dialogue + staff credits (D16, tools/credits.py); story shop icons BUY / SELL /
    TUNE / PARTS (D17) + five clipped shop prompts; parts and tune shops checked with a car; Tank Battle (D18:
    logo, help screens, power-up icons) and Roach Panic (D19: logo, INFORMATION pages, HUD, banners)
    minigames; four placeholder item names (0031C7, never shown) blanked; tools/release.py; README filled in.
  - Overflow probe clean on all 26 scene warps, both endings and the shops.
- **Next:**
  1. Visual-QA tour: contact sheets of every screen (scene warps, endings, shops, minigames, VS), then
     `qa_gate.py init work/qa/manifest.tsv <tour dirs>` and visual-qa subagent verdicts (skill
     references/emulator-qa.md). `tools/release.py` (without --test) stops at the gate until then.
  2. Ask the user: version number, credit line in the release README (now "lasombra49"), publish or not.
  3. Not seen live (data checked only): Roach Panic clear message and IS THIS OK? banner; Tank Battle
     result screens; VS race results (the player car never leaves neutral from scripted input, original too).
- **Open bugs:** none logged.
- **Setup notes:** asar 1.91 built from source (AGENTS.md). build/jp_debug.sfc = original ROM + asm/debug.asm
  (pad the dump to 3 MB, apply with asar) for "is this the original game's behaviour?" checks.
- **Waiting on the user:** release version / credits / publish (see Next 2). D12-D19 can be revisited.
