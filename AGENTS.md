# Zero4 Champ RR (SNES, 1994) English translation

Skill: translate-retro-game; `python3 tools/skill.py` prints its folder. Read its SKILL.md before ROM, text or QA work.

## Commands (run from repo root)
- Build:    `python3 -X utf8 build.py` -> build/zero4rr_en.sfc (3 MB; checks the dump against `rom.sha1` first). `--identity`, `--marker`, `--reloc-jp` for the test builds.
- Check:    `python3 -X utf8 tools/check.py` (roundtrip test + lint incl. period/terminology rules in `tools/terms.json`; the pre-commit hook runs this)
- Smoke:    `MESEN=$PWD/tools/mesen/Mesen python3 -X utf8 "$(python3 tools/skill.py)/scripts/emu.py" build/zero4rr_en.sfc --out work/qa/smoke --route tools/routes/boot.txt --smoke`
- Opening scene: same with `--route work/r_open.txt --mash 45 --frames 9000` (route = tools/routes/to_name.txt + start)
- Warp (debug build): `python3 tools/debug/warp.py regen` once per build, then `python3 tools/debug/warp.py <scene>` (`list` for names; docs/re/debug.md). Never ask the user to play to a scene.
- Text: `tools/batches.py export|check|merge TABLE`; review: `tools/review_dump.py TABLE`, fixes `tools/fix.py work/review/rNN.tsv` (id<TAB>English, any tables)
- Release:  `python3 -X utf8 tools/release.py --version X.Y` (build, check, smoke, Japanese-in-strings, qa_gate, debug off, BPS made + re-applied + compared, README, zip in release/). `--test` skips the QA gate for test patches. Never publish without the user.
- Native warps (debug build): `python3 tools/debug/warp.py room --var STUB=0x01F758` Tank Battle, `0x01F733` Roach Panic; mid-script entry: `--script tools/debug/entry.lua --var SCRIPT=0x02C113` (win ending; docs/re/debug.md).

## Fresh session setup (nothing copyrighted is in git; the user attaches these)
- ROM -> `rom/Zero 4 Champ RR (Japan) (Rev 1).sfc` (`python3 tools/check_rom.py` verifies it).
- Mesen 2.2.1 Linux zip -> unzip into `tools/mesen/`; DSP-1: `SNES_dsp1.rom` -> `tools/mesen/Firmware/dsp1.rom`,
  `SNES_dsp1b.rom` -> `tools/mesen/Firmware/dsp1b.rom`. Copy `tools/emu-config/mesen-settings.json` to `tools/mesen/settings.json`.
- Asar 1.91 -> `tools/asar/asar` (Linux: `git clone --branch v1.91 https://github.com/RPGHacker/asar`, `cmake -S src -B b`,
  `cmake --build b`, copy `b/asar/bin/asar`).
- Skill: clone github.com/minhnhattonthat/translate-retro-game (used so far at commit 8f2ddb5, 2026-10-26, unmodified;
  newer is fine) and point `TRANSLATE_SKILL` at its `skills/translate-retro-game`
  (or symlink it to the default path `tools/skill.py` prints). Install the pre-commit hook: copy `$SKILL/scripts/hooks/pre-commit`
  to `.git/hooks/` with `CHECK='python3 -X utf8 tools/check.py'`. Then `python3 build.py` and `python3 tools/debug/warp.py regen`.

## Paths
- Original ROM: `rom/Zero 4 Champ RR (Japan) (Rev 1).sfc` (gitignored; SHA-1 in `rom.sha1`). DSP-1 game.
- Emulator: `tools/mesen/Mesen` = Mesen 2.2.1 Linux x64 from the user (gitignored), firmware in `tools/mesen/Firmware/` (dsp1.rom, dsp1b.rom from the user). Pass `MESEN=` since emu.py looks for Mesen.exe. Settings copy: `tools/emu-config/`.
- Text: `script/*.json` (one file per table; jp/en/max/list). Tables: `tbl/`. Engine: `asm/main.asm`. RE notes: `docs/re/`.
- Glossary: `glossary.md`. Voice, era, series canon, terminology: `docs/style-reference.md` (binding; reused for RR-Z). Decisions: `docs/decisions.md`.

## Rulings
- QA records survive resets (user, 2026-12-16): after every review round run
  `python3 -X utf8 tools/qa_records.py save` and commit `qa-records/` (manifests, verdict TSVs, chunk lists; no
  screenshots). In a fresh workspace run `tools/qa_records.py restore` before any gate check.
- Edit source files (.py .lua .asm .tbl .json) only with the file-edit tool or tools/fix.py; never sed/heredoc.
- Period-correct 1994 English (D8): the lint enforces terms; tone is reviewed by reading against the style reference.
- `review_dump.py` shows {br} as " / ": never paste that into English (lint bans it).
- Menus ignore input while their text prints: keep the waits in routes.

## Status
`docs/status.md`: done, next, open bugs. Update it at the end of every session.
