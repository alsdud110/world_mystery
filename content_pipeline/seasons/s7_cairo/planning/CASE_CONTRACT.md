# Season 7 Cairo — case contract

The truth, people, places and threads are in `story_bible.json` and
`season.plan.json`. This file fixes what each case **gives** (clues
`<caseId>_c1..c3`, one per mission m1..m3 in that order, and evidence
`<caseId>_e1..e4`, e4 from the final) and **takes** (clue inputs from earlier
cases), so cases written apart fit together. Titles and wording may be
improved; facts, ids and puzzle kinds may not change. If a fact must change,
stop and report it to the lead instead.

## Fixed facts (never change)

- **The Sun Queen's Scarab**: 3,000 years old, about 6 cm, old gold with a deep blue stone back. **52 grams.** A **small chip on its front left leg.** Star of the new Sun Queen gallery at the Egyptian Museum (Tahrir), opening in twelve days.
- **The copy**: Farid's "heaviest copy", painted metal, **31 grams**, brighter yellow gold, pale sky-blue back, all legs whole, a **small blue lotus painted underneath** (Farid's mark on every copy). Bought **Sunday 5 PM**, cash, in a plain box, by a tall man in a **wide safari hat and big sunglasses** with a **black wristband with a red dot**, British voice.
- **Monday filming** in the restoration room, permit **3 to 5 PM**: in the room Dr. Layla, Karim (guard), Rex Halden, Dina Fouad (camera). The glass case was open **only once**, for a close-up. **4:40 PM** the lights go out (the film light's plug pulled — by Rex's foot, proved only in Act 3); **4:42 PM** lights back; Layla closes the case. Dina's camera kept filming in **night mode**; at **4:41 PM** it shows a hand with the red-dot wristband at the tray.
- **Farid on Monday**: **4:05 PM** signs the delivery note at the museum **gift shop** (not the restoration room); **4:30–5:30 PM** at his grandson Yusuf's school play, open-air stage, Al-Azhar Park.
- **Tuesday 8 AM**: Layla weighs the scarab for its gallery card: 31 g. A folded **curse note** (new papyrus, shiny gold signs) lay under the copy.
- **Picture-writing card** (the museum gift shop's children's alphabet card; give the needed lines in the letter, never rely on outside knowledge): A vulture · B foot · C basket · D hand · E reed · F horned snake · G jar stand · H twisted rope · I two reeds · J cobra · K cup · L lion · M owl · N water · O lasso · P stool · Q hill · R mouth · S folded cloth · T bread loaf · U rope loop · V feather · W quail chick · X basket and cloth · Y two lines · Z door bolt.
- **Curse note 1** (under the copy): foot, reed, quail chick, vulture, mouth, reed = **BEWARE**.
- **Cat notes** (Salma's; orange crayon on sketchbook paper, a small sitting cat drawn under the signs): note 1, left at the museum gate for "the detective" Tuesday noon, passed on by Karim: twisted rope, vulture, bread loaf = **HAT**. Note 2, pinned among the tentmakers' cloths at Bab Zuweila: mouth, reed, hand / hand, lasso, bread loaf = **RED DOT**. Note 3, on the felucca: picture-writing **signature** folded cloth, vulture, lion, owl, vulture = **SALMA**, and a line in English: "Where the city looks small." (= the Citadel terrace).
- **Curse note 2**: tied to the great wooden door of **Bab Zuweila**, **Wednesday 6 AM**, by a tall man in a safari hat (seen by tentmaker **Hosni**). Papyrus new; gold paint still fresh and sticky.
- **Rex Halden**: host of **Lost Treasures**; live special "Return of the Sun Queen" **next Friday night at Giza**, by the Sphinx; rehearsal Thursday night. Says he came "from Alexandria on the **6 PM** train on Sunday evening". His own ticket: Alexandria → Cairo, **11 AM** train, which arrives at Ramses Station at **1:30 PM**.
- **Felucca**: Captain Mahmoud's boat (white sail; a cat painted small on the sail bag by Salma). Booking book: **Monday 9 PM, Lost Treasures TV crew**, two hours.
- **What Salma heard** (Monday ~9:30 PM, at the front of the boat, a tall man with a red-dot wristband, on the phone): "**The scarab is safe. Friday night, live, by the Sphinx.**" She hid because she was afraid her father would lose his boat work.
- **TV van** (white, outside the made-up Nile Palm Hotel, Zamalek): a wide safari hat, big sunglasses, a gold paint pen, a roll of new papyrus, a plain empty box, and the show script: "Rex opens the secret chamber and finds the scarab."
- **The secret chamber**: a fake stone box with a carved lid. The one on stage at the rehearsal is empty; the real one, with the scarab inside, is in **prop crate 14** of **sixteen** backstage (Dina's prop list: "Crate 14: the chamber box, top row, third from the left").
- Final words (letters collected in that case's missions): Case 08 = **BRAVE**, Case 12 = **TRUTH**.
- Partner: **Nour Hassan** says "Yalla!" (= let's go; put it in the glossary).

## What each case gives (ids → meaning)

| id | kind | must say |
|---|---|---|
| s7_ep01_c1 | clue | NOT THE REAL SCARAB: brighter, paler blue, no chip on the left leg; 31 g, not 52 g. |
| s7_ep01_c2 | clue | A BLUE LOTUS UNDERNEATH: a mark painted under the copy. |
| s7_ep01_c3 | clue | TWO MINUTES IN THE DARK: the case was open only at the close-up; lights out 4:40–4:42 PM Monday. |
| s7_ep01_e1 | evidence | The Copy Scarab (picture `objects/copy_scarab.webp`). |
| s7_ep01_e2 | evidence | Dr. Layla's Scarab Card: 52 g, chip on the front left leg (picture `objects/sun_queen_scarab.webp`). |
| s7_ep01_e3 | evidence | The Folded Note: six gold signs on new papyrus (picture `objects/curse_note.webp`). |
| s7_ep01_e4 | evidence | The Filming Log: Monday 3–5 PM, Layla, Karim, Rex, Dina; 4:40 lights out, 4:42 lights on. |
| s7_ep02_c1 | clue | THE PICTURE-WRITING CARD: one sign for each letter (the card above). |
| s7_ep02_c2 | clue | THE CURSE NOTE SAYS BEWARE (gold paint on papyrus). |
| s7_ep02_c3 | clue | A NOTE SIGNED WITH A CAT: left at the gate for "the detective"; a friend, not a curse. |
| s7_ep02_e1 | evidence | The Picture-Writing Card (case's choice of picture or none). |
| s7_ep02_e2 | evidence | The Cat Note (picture `objects/cat_note_hat.webp`). |
| s7_ep02_e3 | evidence | (case's choice) |
| s7_ep02_e4 | evidence | HAT: the cat note's word. |
| s7_ep03_c1 | clue | FARID'S BLUE LOTUS SHOP in Khan el-Khalili. |
| s7_ep03_c2 | clue | THE SAFARI-HAT BUYER: Sunday 5 PM, safari hat, sunglasses, cash, plain box. |
| s7_ep03_c3 | clue | FARID HAS THE MOULD: he could make a perfect copy — a suspect. |
| s7_ep03_e1 | evidence | Farid's Sales Book: "Sunday, 5 PM. The heaviest scarab copy, 31 g. Cash. Plain box." (picture `objects/sales_book.webp`). |
| s7_ep03_e2–e3 | evidence | (case's choice; the mould is a good one) |
| s7_ep03_e4 | evidence | Why the heaviest copy: so it feels real in the hand. |
| s7_ep04_c1 | clue | FRESH GOLD PAINT: the curse note was written this week. |
| s7_ep04_c2 | clue | THE HAT MAN AT 6 AM: a tall man in a safari hat tied it, Wednesday 6 AM. |
| s7_ep04_c3 | clue | THE CAT NOTE SAYS RED DOT. |
| s7_ep04_e4 | evidence | No curse, a trick: a person made the curse so nobody looks for a thief. |
| s7_ep05_c1 | clue | REX'S PHOTO OF FARID at the museum on Monday. |
| s7_ep05_c2 | clue | REX'S SUNDAY STORY: "I came from Alexandria on the 6 PM train." |
| s7_ep05_c3 | clue | LIVE NEXT FRIDAY: Rex's special at Giza, by the Sphinx. |
| s7_ep05_e4 | evidence | Monday at the Museum: 4:05 Farid at the gift shop, 4:40–4:42 the dark (Farid's photo is from before the dark, at another door). |
| s7_ep06_c1 | clue | FARID AT THE GIFT SHOP, 4:05 PM. |
| s7_ep06_c2 | clue | FARID AT THE SCHOOL PLAY, 4:30–5:30 PM. |
| s7_ep06_c3 | clue | THE RED-DOT WRISTBAND: the buyer's, and a British voice. |
| s7_ep06_e4 | evidence | Farid Is Cleared. |
| s7_ep07_c1 | clue | THE TV CREW ON THE BOAT: Monday 9 PM, booking book. |
| s7_ep07_c2 | clue | (case's choice: the captain's worry, the cat on the sail bag) |
| s7_ep07_c3 | clue | "WHERE THE CITY LOOKS SMALL": the last cat note's line. |
| s7_ep07_e4 | evidence | The cat notes are signed SALMA. |
| s7_ep08_c1 | clue | SALMA ON THE CITADEL TERRACE. |
| s7_ep08_c2 | clue | WHAT SALMA HEARD: "The scarab is safe. Friday night, live, by the Sphinx." |
| s7_ep08_c3 | clue | THE RED DOT ON THE BOAT: the man on the phone wore the wristband. |
| s7_ep08_e4 | evidence | BRAVE. |
| s7_ep09_c1 | clue | THE ALEXANDRIA TRAINS: 11 AM arrives 1:30 PM; 6 PM arrives 8:30 PM. |
| s7_ep09_c2 | clue | (case's choice: a witness at the station on Sunday) |
| s7_ep09_c3 | clue | REX'S TICKET SAYS 11 AM, not 6 PM. |
| s7_ep09_e4 | evidence | In Cairo at 1:30 PM: long before 5 PM. |
| s7_ep10_c1 | clue | THE HAT, THE GLASSES AND THE GOLD PEN in the van. |
| s7_ep10_c2 | clue | THE SCRIPT: "Rex opens the secret chamber and finds the scarab." |
| s7_ep10_c3 | clue | THE DOT IN THE DARK: Dina's night-mode film, 4:41 PM: a wristband with one round dot. |
| s7_ep10_e4 | evidence | Rex's plan for Friday night. |
| s7_ep11_c1 | clue | THE STAGE BOX IS EMPTY. |
| s7_ep11_c2 | clue | THE CHAMBER IS IN A CRATE backstage. |
| s7_ep11_c3 | clue | (case's choice: what Dina or the stage manager saw Rex carry) |
| s7_ep11_e4 | evidence | Rex's Confession. |
| s7_ep12_c1 | clue | CRATE 14. |
| s7_ep12_c2 | clue | THE REAL SCARAB: chip on the left leg, deep blue, 52 g. |
| s7_ep12_c3 | clue | (case's choice: putting it back safely) |
| s7_ep12_e4 | evidence | TRUTH. |

Unlisted e2/e3 are the case's choice (a thing seen in the case). Every case
after Case 01 takes at least one earlier clue (`clueInputs`); the story
bible's `clueThreads` say which mission takes which — honour them (`from` →
mission ids like `s7_ep05_final`). At most one `recall` and one
`evidenceLink` per mission.

## Play per mission — about 70% on pictures/people, at most 30% reading

Same rule as Season 6 (the user's): 13 of 48 puzzles are reading
(text_choice, word_entry, number_entry, order_sequence, timeline_board,
record_mismatch, letter_tile_lock, combo_dial_lock). Keep it.

| case | m1 | m2 | m3 | final |
|---|---|---|---|---|
| 01 | spot_difference (Layla's Monday-morning photo of the tray vs now: brighter gold, paler blue, chip gone, the folded note under it) | lens_inspect_word (the copy turned over on the tray: the mark → type LOTUS) | witness_compare (Layla, Karim, Dina: when was the case open?) | number_entry (the dark began: 0440, `codeFormat: time`) |
| 02 | dark_room_search (gift shop: find the alphabet card and things by a report's lines) | word_entry (decode the curse note: BEWARE) | evidence_talk (Karim, scared; show the copy and the note; he gives the cat note) | picture_choice (the cat note's word as a picture: hat / cat / mat / bat — HAT) |
| 03 | scene_explore_choose (bazaar lane: find the lotus sign, choose the shop) | witness_compare (Farid, the tea seller, a scarf seller: Sunday's buyer) | dark_room_search (Farid's workshop: the mould, the sales book, the scale) | text_choice (why the heaviest copy) |
| 04 | trace_deduction (Bab Zuweila: gold paint drips, big footprints, a papyrus scrap → where the note was tied) | witness_compare (Hosni the tentmaker, a juice seller) | lens_inspect_word (the tentmakers' cloth wall: the cat note pinned among the cloths → type RED; the note says RED DOT) | text_choice (is the curse real?) |
| 05 | scene_explore_choose (Cairo Tower deck: Rex's photo folder) | evidence_talk (Rex, all smiles: his Sunday story, his live show) | picture_choice (which poster is Rex's show, by Dina's description) | order_sequence (Monday at the museum; timeline_board is mission-only) |
| 06 | lens_inspect_word (the gift shop's delivery note: 4:05) | witness_compare (Yusuf's teacher, the park guard) | picture_choice (which wristband, from Farid's words) | evidence_talk (Farid, cleared) |
| 07 | dark_room_search (felucca dock: booking book, crayons, cat note by report lines) | evidence_talk (Captain Mahmoud) | trace_deduction (on the deck: crayon bits, small footprints → where Salma went) | word_entry (decode the signature: SALMA) |
| 08 | scene_explore_choose (Citadel terrace: find Salma's hiding place) | evidence_talk (Salma: show the cat notes and the booking book) | order_sequence (Monday night on the boat, in order) | letter_tile_lock (BRAVE) |
| 09 | lens_inspect_word (Ramses timetable board: the Alexandria trains) | witness_compare (ticket clerk, porter) | record_mismatch (Rex's words vs his ticket) | number_entry (when the 11 AM train arrives: 0130) |
| 10 | dark_room_search (TV van: hat, sunglasses, gold pen, papyrus) | evidence_talk (Dina, worried; she shows the script) | spot_difference (Dina's footage: 4:39 vs 4:41 night mode: tray empty, a hand with a red dot, the plug out, Rex's chair empty) | text_choice (Rex's plan for Friday) |
| 11 | scene_explore_choose (Sphinx set: the stage box, empty) | trace_deduction (the sand: crate marks, footprints, cable → backstage) | witness_compare (Dina, the stage manager: what Rex carried) | evidence_talk (Rex confesses: wristband, ticket, hat, script) |
| 12 | dark_room_search (backstage: crate 14 by the prop list's lines) | picture_choice (which scarab is real) | order_sequence (putting it back in the gallery case) | letter_tile_lock (TRUTH) |

Change a kind only when the clue truly needs it, keep the reading count at
13, and say why in `notes`.

## Worked examples in Season 6 Tokyo (copy the shapes, not the story)

`content_pipeline/seasons/s6_tokyo/cases/…`: spot_difference s6_ep01 m1 ·
witness_compare s6_ep01 m2 · picture_choice s6_ep01 m3 · number_entry
s6_ep01 final · evidence_talk s6_ep02 m1 (and as a final: s6_ep06 final) ·
dark_room_search s6_ep02 m2 · trace_deduction s6_ep02 m3 · order_sequence
s6_ep02 final · scene_explore_choose s6_ep03 m1 · lens_inspect_word s6_ep03
m3 · text_choice s6_ep03 final · timeline_board s6_ep05 m1 · word_entry
s6_ep07 final · letter_tile_lock s6_ep08 final · record_mismatch s6_ep09 m3.
Tokyo's areas were measured on made pictures; ours are planned from the
prompts: write each prompt so every target sits where the plan's pixels
say, and say in `notes` that the areas are measured on the made picture.

## Pictures for puzzles

Each case writer puts the case's new pictures (scene pictures for a look
round / search / traces / lens / compare / records, cut-outs, choice
pictures, extra witness portraits, optional evidence objects) in
`planning/assets_part_<caseId>.json` as a JSON array of manifest entries
(the shape of `assets.manifest.json` `assets[]`, `status: planned`,
`outputPath` under `assets/seasons/season_07_cairo/`, `.webp`; scenes
1536x1024 `stylePreset: cairo_scene`; objects 1024x1024 `object`; portraits
1024x1536 `character`; case pictures under `cases/case_NN/`). They are merged
into the manifest by the lead. Already in the manifest (reuse, do not add):
places (`locations/<placeName>.webp`, see `season.plan.json`), character
portraits (`characters/<firstname>_base.webp`: nour, layla, karim, farid,
salma, mahmoud, dina, rex), `objects/sun_queen_scarab.webp`,
`objects/copy_scarab.webp`, `objects/curse_note.webp`,
`objects/cat_note_hat.webp`, `objects/sales_book.webp`.
No text in any picture: papers, signs and boards are blank; the game writes
the words. Picture-writing signs may be drawn (they are pictures), but the
game always writes their meaning.

## Writing rules (short)

- Ages 8–12, Rookie English (the plan's own text is Rookie): one sentence
  per line, **at most 10 words a sentence** and **letters under 80 words**, as
  in Tokyo's `LEVELS_AND_FLOW.md` (this replaces the older ≤ 15 words /
  ~110-word line; the checker's 15 is only its outer limit). Captions, option
  labels and the case summary count too. Harder words in the case glossary
  (one lower-case word → Korean): each case's glossary covers that case,
  including story words carried over from earlier cases.
- No Hangul in a mission's letter, question, hints, success, feedback or
  evidence (glossary only).
- Hints: first says where to look, second how to think; neither says the answer.
- Wrong-answer feedback points back to the text without giving the answer.
- Nothing frightening: the curse is rumour and notes only.

## Calendar (fixed after the continuity pass)

Week 1: Tue Cases 01–03 · Wed 04–06 · Thu 07 (4 PM, after school) and 08
(Citadel, 5 PM) · Fri 09 (9 AM). Rex's crew films in Luxor until Thursday of
week 2. Week 2: Thu 10 (9 AM) and 11 (9 PM rehearsal) · Thu night/Fri/Sun 12.
Rex's live show is Friday of week 2 ("next Friday" as said on Wednesday of
week 1); the gallery opens Sunday of week 2 (twelve days after Case 01).

## Clue distance (the user's rule, 2026-12-06)

A clue or evidence card is used (clueInputs, cards shown in a talk, recall)
at most **two cases** after the case that gives it. When a later puzzle needs
an older fact, the fact is given again in that case's own words (a card, a
person, a document of that case) — the player never has to remember it.
