# Season 8 Sydney — case contract

The truth, people, places and timeline are in `story_bible.json` and
`season.plan.json`. This file fixes what each case **gives** (clues
`<caseId>_c1..c3`, one per mission m1..m3 in that order, and evidence
`<caseId>_e1..e4`, e4 from the final) and **takes** (clue inputs), so cases
written apart fit together. Titles and wording may be improved; facts, ids
and puzzle kinds may not change. If a fact must change, stop and report it
to the lead instead.

## Standing rules (the user, 2026-12-07 — every season)

1. **No logic dead ends.** A child must never be stuck by a story-logic
   error. Every answer is fully deducible from what this case shows (its
   letter, people, pictures, cards) plus cards of this case or the case just
   before. Walk every mission as a child before you finish.
2. **Clue distance ≤ 1 case.** A clue/evidence card is used (clueInputs,
   cards shown in a talk, recall) only in its own case (a later mission) or
   the very next case. `plan_season.dart check` now reports `clue_too_far`
   as an ERROR. When a later case needs an older fact, that case says it
   again itself (Nan repeats it, a card of this case, a document).
3. **Rookie English** (the plan's text is Rookie): at most **10 words a
   sentence**, letters under **80 words**, one sentence per line where you
   can; captions, options and summaries count. Everyday words.
4. **Glossary covers the screen.** Each case's glossary (one lower-case word
   → Korean) covers its harder words, including story words carried over
   (opal, cockatoo, magician, puppet, lifesaver ...). The game finds a base
   word for regular plurals, -ed, -ing, -ly (`Episode.meaningOf`), so give
   the base form; but an irregular or ambiguous form on screen (e.g. *flew,
   caught, hid, left, saw, lay*) needs its own entry if its meaning matters.
   No hyphenated keys (a tap never sees them): write "lifesaver", not
   "life-saver"; avoid hyphens in glossary words.
5. **Australian culture in the play**, not just the backdrops: what the case
   says below (flags, nippers, ferries, Christmas in summer, slang) is used
   in a line, a clue or a puzzle. Respectful: Jarrah welcomes visitors to
   Gadigal Country; no sacred Aboriginal objects or stories as props.

## Fixed facts (never change)

- **The Rainbow Heart**: a black opal the size of a walnut, dark with flashes
  of **red, green and blue** that **move when you turn it**. On its **back,
  five tiny white specks shaped like the Southern Cross**. Nan Pearl's family
  found it at Lightning Ridge in 1968. Glass copies show the same colours
  from every side and have **tiny round bubbles** inside under a lens.
- **Summer Lights**: a free children's concert on the **Opera House
  forecourt** outdoor stage, **Saturday** six days before Christmas. Priya's
  **run sheet**: Max Marvel 3:45–4:15 PM; "The Vanishing Rainbow" **4:00 PM**.
- **The trick**: the opal sits in a small glass box on a round table; Max
  covers it with a silk scarf, says "Abra-kanga-dabra!", lifts the scarf: the
  box is empty. He "finds" the opal behind a girl's ear and holds it up. At
  **4:02 PM** a white cockatoo lands on his hand, takes it, and flies toward
  the Botanic Garden. Everyone saw a red-green-blue flash. Truth: what he
  held up was the glass stone; the real opal went into his sleeve and then
  into **Kevin's zip tummy pocket** while he bowed holding Kevin.
- **Kevin**: Max's grey koala hand puppet, **blue bow tie**, a **tiny white
  star stitched on one ear**, a **zip pocket on its tummy**. Max: "Nobody
  touches Kevin!"
- **Cookie**: sulphur-crested cockatoo, **yellow wing tag 18**. Opens wheelie
  bins, loves shiny things, sleeps in the **big Moreton Bay fig by Farm Cove**
  (Royal Botanic Garden), with a hollow full of bottle caps, foil and spoons.
  The garden's **Bird Watch** log: Cookie in the garden every day until
  Sunday; **Monday–Friday 4:00–4:10 PM at the Opera House stage**; Saturday
  4:02 PM at the stage. Never at the Opera House before that Monday.
- **The glass stone**: bought **Sunday a week before, 11 AM**, at the **Bright
  Glass** stall, The Rocks Markets (glass artist **Ollie**), the darkest
  rainbow stone, **cash**, by a man in a **green bucket hat with a little gold
  kangaroo pin** and sunglasses; at the coffee cart beside it he bought a bag
  of **sunflower seeds** "for a bird friend".
- **The feeder**: Tess at the **Sails Café** saw a man in the green bucket
  hat and sunglasses feed a white cockatoo seeds at the stage at **4 PM,
  Monday to Friday**. A sign says "Please do not feed the birds."
  Under the bench by the stage's **side gate (performers' gate)**: seed
  shells and a **little gold kangaroo pin**.
- **The run sheet** went out **two weeks before** the concert to four people
  only: Max, Nan, Brodie, Priya (with a backstage pass). **Friday rehearsal,
  2 PM**, with the real opal: the same four. Nan and Brodie argued about
  selling the opal. On Saturday the opal's glass box waited on the
  **backstage side table from 3 PM**: any of the four could have swapped it
  before the act (so after Case 03 Max is not the only suspect; Case 08's
  video shows the opal was real in the box at 4:00:05 and the swap was in
  Max's hands).
- **Brodie's Board School** (a hut on Bondi Beach) sells **green bucket hats
  with the gold kangaroo pin**; his **hat book**: "Saturday (a week before
  the concert): one hat — Max Marvel." Max asked him where cockatoos sleep.
  Brodie's school needs money; he wanted Nan to sell the opal.
- **Brodie on Saturday**: volunteer patrol at **North Bondi**, patrol log
  **in 2:55 PM, out 5:05 PM**; patrol captain **Kylie** saw him on the tower
  all afternoon (a rescue at 4:05), and he **coaches the nippers there every
  weekday 3:30–4:30 PM** (signed by Kylie: he could not be the weekday feeder); **Gus** the ice-cream van man sold him an
  ice block at 4:10. Bus from Bondi to the Opera House: **40 minutes**.
- **Max's tent at Taronga Zoo** (Christmas Eve): a green bucket hat with an
  **empty pin hole** (no pin), a bag of sunflower seeds, a **Bright Glass**
  paper bag, his cruise contract: the **Southern Star** sails **New Year's
  Day, 7 AM**. Max says: "I never fed a bird. I never went to Bondi."
- **Archie Nguyen** (10, a nipper Brodie coaches) was at the concert with his
  mum and filmed the trick in **slow motion**. Frames: 4:00:05 the opal in
  the box, Kevin's tummy zip open; 4:00:15 the box empty, Kevin's zip
  closed and its tummy round, a sparkle at Max's sleeve, Max's other hand
  holding up a stone.
- **Boxing Day, SEA LIFE**: Max's puppet has a **red bow tie, no star**, and a
  new **shop tag** on its foot. Staff member **Mai** and Archie saw a koala
  ear with a **star stitch** peeking from Max's **black backpack**.
- **Luna Park crew party** (the day after Boxing Day, 7 PM). Priya: Max's
  last day: **New Year's Eve 2 PM Harbour Bridge climb** ("goodbye Sydney"),
  **9 PM** fireworks show on a harbour boat, **New Year's Day 7 AM** ship.
- **Bridge climb rule**: climbers carry **nothing** — every bag and pocket
  item goes in a **locker**. Climb leader **Nate**: Max asked to take his
  puppet; no. Max put his black backpack in **locker 18**.
- **Case 12**: Kevin's pocket holds **two stones**: the real opal and a spare
  glass stone. The 9 PM family fireworks.
- Final words (letters collected in the case's missions): Case 08 =
  **TRICK**, Case 12 = **HEART**.
- Partner **Ruby Clarke** says "No worries!" and "Too easy!"; Nan says
  "Fair dinkum!" (= really true). Put the words in the glossary where used.

## What each case gives

| id | kind | must say |
|---|---|---|
| s8_ep01_c1 | clue | A COCKATOO TOOK IT: at 4:02 PM a white cockatoo flew off with the shiny stone toward the Botanic Garden. |
| s8_ep01_c2 | clue | WING TAG 18: a yellow tag on the bird's wing. |
| s8_ep01_c3 | clue | THE SOUTHERN CROSS MARK: five white specks on the opal's back; its colours move when you turn it. |
| s8_ep01_e1 | evidence | Priya's Run Sheet (Max 3:45–4:15; trick 4:00). |
| s8_ep01_e2 | evidence | Sam's Bird Photo (a dad's photo; tag 18). |
| s8_ep01_e3 | evidence | Nan's Opal Card (pictures `objects/rainbow_heart.webp`, `objects/opal_back.webp`). |
| s8_ep01_e4 | evidence | 4:02 PM: the bird and the flash. |
| s8_ep02_c1 | clue | COOKIE, NUMBER 18: loves shiny things, opens bins, sleeps in the big fig by Farm Cove. |
| s8_ep02_c2 | clue | THE TRAIL TO THE BIG FIG. |
| s8_ep02_c3 | clue | A HOLLOW FULL OF SHINY THINGS. |
| s8_ep02_e4 | evidence | The Rainbow Stone from the hollow (`objects/glass_stone.webp`). |
| s8_ep03_c1 | clue | IT IS GLASS: tiny round bubbles, no Southern Cross. |
| s8_ep03_c2 | clue | THE BRIGHT GLASS STALL sells the same stones. |
| s8_ep03_c3 | clue | THE GREEN-HAT BUYER: last Sunday 11 AM, green bucket hat with a gold kangaroo pin, cash; sunflower seeds "for a bird friend". |
| s8_ep03_e3 | evidence | The Green Hat (as described; `objects/green_hat.webp`). |
| s8_ep03_e4 | evidence | Someone Planned It: the bird took glass bought a week before. |
| s8_ep04_c1 | clue | HE FED COOKIE AT 4 PM, Monday to Friday. |
| s8_ep04_c2 | clue | ONLY SINCE MONDAY: someone taught Cookie to come at 4. |
| s8_ep04_c3 | clue | THE KANGAROO PIN under the bench by the performers' gate. |
| s8_ep04_e4 | evidence | Who Knew 4:00? Friday's rehearsal: Max, Nan, Brodie, Priya. |
| s8_ep05_c1 | clue | BRODIE'S BOARD SCHOOL sells green bucket hats with gold kangaroo pins. |
| s8_ep05_c2 | clue | BRODIE WANTED THE OPAL SOLD (his school needs money). |
| s8_ep05_c3 | clue | THE SAME PIN: the bench pin is from a Board School hat. |
| s8_ep05_e4 | evidence | Brodie's Story: on patrol at North Bondi, 3 to 5 PM Saturday. |
| s8_ep06_c1 | clue | THE PATROL LOG: Brodie in 2:55 PM, out 5:05 PM. |
| s8_ep06_c2 | clue | KYLIE AND GUS saw Brodie at Bondi at 4:05 and 4:10. |
| s8_ep06_c3 | clue | 40 MINUTES BY BUS: he could not be at the Opera House at 4. |
| s8_ep06_e4 | evidence | Brodie Is Cleared + his hat book: Max Marvel bought a hat, asked where cockatoos sleep; Max's Christmas Eve show at Taronga Zoo. |
| s8_ep07_c1 | clue | MAX'S SHOW TENT at the zoo. |
| s8_ep07_c2 | clue | MAX'S WORDS: "I never fed a bird. I never went to Bondi." Ship on New Year's Day, 7 AM. |
| s8_ep07_c3 | clue | THE HAT WITH NO PIN, the seeds and the Bright Glass bag in his tent. |
| s8_ep07_e4 | evidence | Max Lied. |
| s8_ep08_c1 | clue | ARCHIE'S FAMILY at the beach (Christmas lunch). |
| s8_ep08_c2 | clue | THE SLOW-MOTION VIDEO of the trick. |
| s8_ep08_c3 | clue | INTO KEVIN'S POCKET (the two frames). |
| s8_ep08_e4 | evidence | TRICK: the opal is in Kevin's tummy pocket. |
| s8_ep09_c1 | clue | MAX'S SHOW at the aquarium. |
| s8_ep09_c2 | clue | NOT KEVIN: red bow tie, no star, a new shop tag. |
| s8_ep09_c3 | clue | THE STAR IN THE BACKPACK (Mai and Archie). |
| s8_ep09_e4 | evidence | The real Kevin rides in the black backpack. |
| s8_ep10_c1 | clue | (case's choice: what is found at the party: the backpack never leaves Max) |
| s8_ep10_c2 | clue | MAX'S LAST DAY (Priya). |
| s8_ep10_c3 | clue | THE PLAN IN ORDER. |
| s8_ep10_e4 | evidence | 2 PM: the climb, the one time the backpack leaves his hands. |
| s8_ep11_c1 | clue | CLIMBERS CARRY NOTHING: every bag in a locker. |
| s8_ep11_c2 | clue | NATE: Max asked to take his puppet; locker 18. |
| s8_ep11_c3 | clue | LOCKER 18 found. |
| s8_ep11_e4 | evidence | Max's Confession (and the locker key). |
| s8_ep12_c1 | clue | NAN AND BRODIE on the steps. |
| s8_ep12_c2 | clue | THE REAL OPAL: Southern Cross specks, moving colours. |
| s8_ep12_c3 | clue | THE WHOLE STORY IN ORDER. |
| s8_ep12_e4 | evidence | HEART. |

Unlisted e1–e3 are the case's choice (a thing seen in the case). **Every
evidence card gets a picture**: an existing one (above, or a base object:
`objects/rainbow_heart`, `opal_back`, `glass_stone`, `kevin`, `green_hat`) or
a new `ev_<name>` object/document in your assets part (1024x1024,
`stylePreset: object`, subject = the evidence id). Every case after Case 01
takes at least one clue of the case before (`clueInputs`); never a clue of a
case two or more back.

## Play per mission — 13 of 48 reading kinds, the rest on pictures/people

Reading kinds: text_choice, word_entry, number_entry, order_sequence,
timeline_board, record_mismatch, letter_tile_lock, combo_dial_lock.

| case | m1 | m2 | m3 | final |
|---|---|---|---|---|
| 01 | witness_compare (Nan, Max, Sam the dad: what happened 4:00–4:02) | lens_inspect_word (Sam's photo: the wing tag → type EIGHTEEN) | picture_choice (which opal is the Rainbow Heart, by Nan's words: back with the Southern Cross) | number_entry (when the bird took it: 0402, `codeFormat: time`) |
| 02 | evidence_talk (Jarrah; show Sam's bird photo) | trace_deduction (garden lawn: opened bin lid, feather, seed shells → the big fig) | scene_explore_choose (the big fig: find the hollow) | picture_choice (which shiny thing from the hollow made the 4:02 flash: the rainbow stone) |
| 03 | lens_inspect_word (opal shop loupe: bubbles → type BUBBLES) | scene_explore_choose (the market: find the Bright Glass stall) | witness_compare (Ollie, the coffee-cart seller Bec, a busker) | text_choice (what Cookie really took) |
| 04 | evidence_talk (Tess at the Sails Café) | record_mismatch (the Bird Watch log vs "Cookie always comes here") | trace_deduction (by the stage: seed shells, the kangaroo pin under the bench by the side gate) | order_sequence (the plan in order) |
| 05 | scene_explore_choose (Bondi: the flags, the tower, find Brodie's hut with green hats) | evidence_talk (Brodie: show the pin and the rehearsal card) | picture_choice (which hat has the same gold kangaroo pin) | text_choice (why Brodie is a suspect now) |
| 06 | lens_inspect_word (the patrol log: Brodie's in/out line) | witness_compare (Kylie, Gus) | number_entry (Bondi bus 40 min: could he be at the stage at 4:00?) | evidence_talk (Brodie, cleared; his hat book) |
| 07 | scene_explore_choose (zoo path after the ferry: koalas, kangaroos; find Max's show tent) | evidence_talk (Max; show Brodie's hat book) | dark_room_search (Max's dim prop tent: hat with empty pin hole, seeds, Bright Glass bag, contract) | record_mismatch (Max's words vs his tent) |
| 08 | scene_explore_choose (Bondi on Christmas Day: find Archie's family picnic) | evidence_talk (Archie; show "Max lied") | spot_difference (slow-motion frames 4:00:05 vs 4:00:15) | letter_tile_lock (TRICK) |
| 09 | scene_explore_choose (aquarium tunnel: find Max's show corner) | lens_inspect_word (today's puppet up close → type NEW, the shop tag) | witness_compare (Mai, Archie, a girl in the front row) | text_choice (why a new puppet) |
| 10 | dark_room_search (Luna Park at night, the party corner: things by a report's lines) | evidence_talk (Priya) | order_sequence (Max's last day in order) | number_entry (the climb time: 1400, `codeFormat: time`) |
| 11 | lens_inspect_word (the climb rules board → type LOCKER) | witness_compare (Nate, a climber, the key desk) | dark_room_search (the locker room: find locker 18 by its lines) | evidence_talk (Max, back from the climb: confession) |
| 12 | scene_explore_choose (the steps on New Year's Eve: find Nan and Brodie) | picture_choice (two stones from Kevin's pocket and two more: which is the Rainbow Heart) | order_sequence (the whole story) | letter_tile_lock (HEART) |

Change a kind only when the clue truly needs it, keep the reading count at
13, and say why in `notes`. `timeline_board` cannot be a final.

## Worked examples (copy the shapes, not the story)

Season 7 Cairo is the newest worked example of every kind:
`content_pipeline/seasons/s7_cairo/cases/…` — spot_difference s7_ep01 m1 ·
lens_inspect_word s7_ep01 m2 · witness_compare s7_ep01 m3 · number_entry
s7_ep01 final · dark_room_search s7_ep02 m1 · word_entry s7_ep02 m2 ·
evidence_talk s7_ep02 m3 (final: s7_ep06) · picture_choice s7_ep02 final ·
scene_explore_choose s7_ep03 m1 · text_choice s7_ep03 final ·
trace_deduction s7_ep04 m1 · order_sequence s7_ep05 final · letter_tile_lock
s7_ep08 final · record_mismatch s7_ep09 m3. Read their `case.plan.json` and
their `planning/assets_part_<caseId>.json`.

## Pictures for puzzles

Each case writer puts the case's new pictures (scene pictures for a look
round / search / traces / lens / compare / records, cut-outs, choice
pictures, extra witness portraits, evidence objects) in
`planning/assets_part_<caseId>.json` as a JSON array of manifest entries
(the shape of `assets.manifest.json` `assets[]`, `status: planned`,
`outputPath` under `assets/seasons/season_08_sydney/`, `.webp`; scenes
1536x1024 `stylePreset: sydney_scene`; objects 1024x1024 `object`; portraits
1024x1536 `character`; case pictures under `cases/case_NN/`). Already in the
manifest (reuse, do not add): places (`locations/<placeName>.webp`, see
`season.plan.json`), portraits `characters/<firstname>_base.webp` (ruby,
pearl, max, priya, jarrah, brodie, archie), the five base objects above.
A one-case witness (Sam, Helen at the opal shop, Ollie, Bec, a busker, Tess,
Kylie, Gus, Mai, Nate ...) gets a portrait in your part (subject
`s8_sydney.<name>`). **No text in any picture**: papers, signs, tags and
boards are blank; the game writes the words. Find cut-outs need "plain flat
pure white background … clear white margin all round".

## Calendar

Saturday (six days before Christmas): Case 01 4:30 PM, Case 02 6 PM ·
Sunday: 03 10 AM, 04 3:45 PM · Monday: 05 9 AM · Tuesday: 06 8 AM ·
Christmas Eve: 07 · Christmas Day: 08 · Boxing Day: 09 ·
the day after Boxing Day: 10 (7 PM) · New Year's Eve: 11 (1:30 PM), 12 (8:30 PM).
In Australia December is summer: sun, beach, sunscreen, Christmas outdoors.
