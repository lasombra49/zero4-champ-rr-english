# Status

Updated at the end of every session. Keep it to what the next session needs; history is in git.

- **Phase:** 1.0 built (2026-11-04): release/v1.0/Zero4ChampRR_EN_v1.0.zip, patched CRC32 11721198 (2026-12-16:
  pre-publish check after a workspace reset: tools/textview.py showed all 1534 scene messages in game, 0 clipped;
  tour with --probe/--cover on both ROMs, no hangs vs the JP; VS.COM race driven to GAME OVER (identical to JP);
  centred the lines the JP centres with spaces (r18/r19); gate: 398 sheets pixel-identical to the 41CAE53D run,
  3 re-reviewed. 2026-11-13: VS 2-4 player TUNE / PARTS labels in English (D21, tools/vsparts.py), VS race sound and acceleration checked identical to the original; playtest fixes 2026-11-11: item-name lists read via [$04],y repointed (tools/inventory.py), Roach Panic rules page reflowed around the icons; lowercase a redrawn one row shorter, tools/mkfont.py ART; rebuilt after
  the user's graphics-text audit: race setup labels clear of the part art; shop icon words lowered/centred;
  ranking banners' bottom outline redrawn, MEDLEY narrow; ROACH logo centred, katakana scraps above PANIC
  erased; vs_ranking added to the tour), visual-QA gate 101/101 sheets (tools/tour.py, docs/visual-qa-brief.md, 4 review
  rounds, fixes D20). Publishing: this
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
  1. The user publishes v1.0 (`gh release create`, notes in release/v1.0/notes.md).
  2. Not seen live (data checked only): Roach Panic clear message and IS THIS OK? banner; Tank Battle
     result screens. Direct-table text never displayed in a run (menus, item and RPG descriptions; 1169 lines)
     is bounded by the JP's widest line per box (textfit). Player reports go into a 1.0.1.
- **Open bugs:** none logged.
- **Setup notes:** a fresh workspace needs AGENTS.md setup, `TRANSLATE_SKILL` set, `warp.py regen`, the JP
  debug ROM + work/states/jp_hub.mss, and work/mesen_mt (docs/re/debug.md); VS routes are in tools/routes.
  asar 1.91 built from source (AGENTS.md). build/jp_debug.sfc = original ROM + asm/debug.asm
  (pad the dump to 3 MB, apply with asar) for "is this the original game's behaviour?" checks.
- **Waiting on the user:** creating the GitHub release; repo visibility. D12-D20 can be revisited.
