# Decisions

The user's rulings on scope, style and trade-offs, newest last. Read before asking the user anything; if a later
decision replaces one, mark the old one "replaced by D<n>" instead of deleting it. Binding term spellings live in
`glossary.md`; this file holds the why.

| # | Date | Question | Options offered | Decision and reason |
|---|---|---|---|---|
| D1 | 2026-10-28 | Honorifics and name order | Western order no -san; JP order + honorifics; given order keep honorifics | Western order, honorifics dropped (Mr./Ms. where needed) |
| D2 | 2026-10-28 | Romanization source for names | official art, earlier patch, Hepburn | No earlier English patch exists; use official romaji where the game shows it, else Hepburn |
| D3 | 2026-10-28 | Credits | stay Japanese, translate | Translate (part of "all graphics to English") |
| D4 | 2026-10-28 | Abbreviations | engine work first (default), abbreviate | Skill default: engine work first, abbreviate only as flagged last resort |
| D5 | 2026-10-28 | Graphics text left in Japanese | all to English; all but credits; text only | All to English |
| D6 | 2026-10-28 | Specs and plans | need approval, pre-approved | Pre-approved: work through checkpoints, report at the end / when builds are ready |
| D7 | 2026-10-28 | Font style | match Shutokou Battle translations; fit this game | Fit this game: font designed to match Zero4's existing UI letters |
| D9 | 2026-10-28 | HUD labels (16 px tile slots after a number) | month names / ordinals (need code changes, and fixed "th" gives "2th") vs short labels | Claude's call under D6: 月→"/" ("4/10"), 日 blank, 才→"YRS" (flagged abbreviation: 16 px slot), 位→"RANK", 円→"YEN". Revisit if the user wants "Apr 10" / "No. 15" (needs the HUD drawing code). Replaced by D10 |
| D10 | 2026-10-28 | HUD layout, revisited | keep D9; label before the number ("No. 319") and month names | User: rank label on the left, and agreed to month names. Now "APR 10 / 18 YRS / NO.319 / 2500000 YEN" (YRS still a 16 px label). Then (same day) the user asked for "RANK" stacked on top of "NO." in the rank label: done |
| D11 | 2026-10-29 | RPG menu graphics (tools/rpgui.json): tile set full, 16 px label slots | full words where they fit; short labels where the slot is fixed | Claude's call under D6. Full words: party names, Items, Arts (as 術 in the script), Equip, Heal / Healmore / Healall / Revive (Dragon Quest's own 1990s English, which the guard job parodies), Who? / On whom? / What?, Swap, Party, USE / DISCARD / DETAILS, BATTLE ITEMS / NORMAL ITEMS, Attack / Defense, 失神 = DOWN. Flagged abbreviations (16 px beside LV / HP / MP): STR STA AGI ATK DEF. Equip slots stacked small caps RIGHT/HAND, LEFT/HAND, BODY, HEAD (like the stacked RANK/NO. label, D10). Circled owner marks: AZ AK MA SH MU BP, 使 = U (probably never shown). Battle panel (40 px slots): Attack, Run, Items, Pray, Play Dead, ailments Dazed / Blind / Numb, arts without "Art" (Fire, Wind, Ice, Thunder, Hypnosis, Confuse, Weaken, Power Up, Guard, Illusion, Heal, Cure, Revive, Hades, Specter, Demon, Exorcism, Ruin, Twister, Ice Fang; HEAVEN'S/WRATH and BALL/LIGHTNING stacked small caps); the battle messages keep the full "X Art" names |
| D8 | 2026-10-28 | Tone and terminology | (user request) | Period-correct 1994 script: research the series, era and car culture from Japanese sources first; terminology and tone as intended. Binding notes in `docs/style-reference.md`, written to carry over to the RR-Z sequel |
| D12 | 2026-10-29 | Shop price lists: "1000円" (8 px cell after the digits) | trailing ¥; small "YEN" in 8 px; ¥ in front (code shift) | Claude's call under D6: ¥ in front, English order ("¥1000", up to "¥3080000"), full-height in the digits' style; the HUD keeps its "YEN" label (D10). Same session: heal arts in the Arts list renamed Heal / Healmore / Healall to match the menu header (D11) |
| D13 | 2026-10-29 | Story item screen: circled 使 ("in use") before active items (16x16 HUD tiles) | circled U (as the RPG owner mark, D11); circled ON; drop it | Claude's call under D6: circled "ON" (CAPS4 inside the original ring), plain 1990s English for an active item |
