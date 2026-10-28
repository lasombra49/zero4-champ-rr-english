# Style reference - Zero4 Champ RR (and the RR-Z sequel)

Read before translating any batch. Binding spellings are in `glossary.md`; this file is the voice and the world.

## The series and the era
- **Zero4 Champ** (ゼロヨンチャンプ), Media Rings. PC Engine 1991 and 1993, Super Famicom **RR** July 1994,
  **RR-Z** November 1995. Created by Yutaka Kaminaga. Seen as a precursor to *Initial D* and *Wangan Midnight*.
- **Zero-yon** (ゼロヨン) = "zero-four", the 0-400 m standing drag race (a quarter mile is 402 m), run legally at
  events and illegally on industrial straights and wharves at night. Keep the Japanese name as **Zero-Yon** when it
  names the sport or the title ("the Zero-Yon Champ"); use "drag race" / "quarter-mile run" in plain description.
- Setting: Japan, spring 1994, the tail of the bubble economy. The hero is 18, just out of high school, failed his
  university entrance exams and is a **ronin** (浪人): a student spending a year studying to retake them. In 1994
  Japan that is common and slightly shameful; parents nag about **cram school** (予備校). Driving licences come at 18,
  so he is only now at **driving school** (教習所) - he has been riding a bicycle (チャリンコ) everywhere.
- Car culture of the period: Japanese domestic market (JDM) cars from Toyota, Nissan, Mitsubishi, Mazda, Honda;
  bolt-on tuning bought at a **tuning shop** (チューニングショップ / ショップ): turbos (small / medium / big turbo,
  supercharger), **ECU tune** (ＣＰＵチューン = reflashed engine computer), **port polishing** (ポート研磨),
  **bore-up** (ボアアップ), **speed limiter removal** (リミッター解除 - JDM cars were limited to 180 km/h), traction
  compound **VHT** (a real US brand of drag-strip traction compound: keep "VHT"). Units stay metric (km/h, m), money
  in **yen** ("1,000,000 yen", "200,000 yen"; the font has no ¥ in the English set).
- Car model names use the makers' official English spellings of the period: Toyota Starlet GT, Corolla Levin GT-Z,
  Celica GT-Four, MR2, Supra; Nissan Skyline GT-R, Silvia, 180SX, Fairlady Z; Mazda RX-7 (Efini), Eunos Roadster;
  Mitsubishi GTO, Lancer Evolution; Honda NSX, Civic, CR-X... (check each against `glossary.md`).

## Voice
- Register: a 1994 anime-style comedy with a car-nut hero. Natural, casual American English with period flavour,
  no modern slang ("vibe", "lowkey", "lit", "sus", "bro" are out). Early-90s-safe: "man", "dude" (sparingly),
  "cool", "no way", "geez", "jerk", "dork", "babe" (from the hero, in his flirting), "ride" (car).
- Mild profanity only where the Japanese is rough (くそ "Dammit", ちくしょう "Damn it all", てめー "you jerk/you
  punk"). Nothing stronger than the source.
- Jokes and puns keep their punch even if the wording changes (skill rule). Note any rewrite in `notes`.

| Character | JP voice | English voice |
|---|---|---|
| Hero ({c05} Akazawa) | オレ, rough casual, quick temper, girl-crazy, big talker | brash, slangy, impatient, self-mocking ("Man...", "Dammit", "Heh") |
| Aki Akazawa, older sister | teasing, bossy | sarcastic big sister |
| Masaaki Akazawa, father | stern novelist, sword collector, old-fashioned | clipped, gruff dad |
| Hiromi Akazawa, mother | airheaded, sweet | breezy, cheerful |
| Old tuner / weapon-shop elder (～じゃ, ～のお) | old-man speech | old-timer: "I reckon", "eh?", "young'un" - light touch |
| Kansai thugs (～やんけ, けつかんねん) | Osaka-dialect tough guys | street-tough slang ("Watch where ya goin', punk!") |

## Names and address (decisions D1, D2)
- Western order, given name first: "{c05} Akazawa", "Aki Akazawa", "Daisuke Fujiwara", "Mayumi Matsunaga".
- Honorifics dropped. 〜君/〜くん/〜さん -> name alone; 〜ちゃん -> name alone (or a pet form only if the line
  is about the nickname). お姉ちゃん -> "Sis" / "big sister" (Aki wants to be called that: keep the joke).
  お父さん/お母さん -> "Dad"/"Mom" in the family, "your father" etc. elsewhere.
- Hepburn without macrons for names (Daisuke, Shohei, Ryota); keep official spellings where the game shows romaji.

## Typography
- ・・・ -> "..." (three periods, no spaces). ！？ -> "?!". ～ at a word end (えりちゃ～ん) -> stretch the
  word ("Eriii!"), or "~" sparingly.
- 「」 quoted names/titles -> "double quotes"; （ ） thoughts -> keep parentheses: "(Wow, she's gorgeous...)"
- Stutters ({sp2} between a repeated syllable: オ{sp2}オレ) -> "I-I'll". Drop {sp2}; it is only a narrow space.
- Sound effects: ドンッ！ -> "*Bump!*" is NOT available (no asterisk glyph): write "WHAM!", "Thud!", "Giggle"
  in plain words, capitalised for impacts.
- Numbers as digits; dates "March 8"; ages "age 18".
- Character profile cards (name / birthday / age / job / hobby lines) keep the card layout: "Job: Novelist".

## Text engine notes for translators
- Dialogue box: 236 px x 3 lines per page, ~38 characters per line; the build wraps and adds pages, so write
  natural sentences. Use `{p}` to force a page break where a dramatic pause belongs (where the JP has {end}).
- `{c05}` = the player's given name (in story scenes) or another spliced word (item name, number) in menus.
  Keep every {c05} in the same order. Never glue a suffix to it ("{c05}'s" is fine; no "a/an" right before it).
- Menu items are one line and must fit the JP item's width (12 px per JP character).
