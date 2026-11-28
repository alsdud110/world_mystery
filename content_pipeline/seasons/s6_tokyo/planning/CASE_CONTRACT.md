# Season 6 Tokyo — case contract

The truth, people, places and threads are in `story_bible.json` and
`season.plan.json`. This file fixes what each case **gives** (its clues
`<caseId>_c1..c3`, one per mission, and evidence `<caseId>_e1..e4`, e4 from
the final) and **takes** (clue inputs from earlier cases), so cases written
apart fit together. Write each case so its outputs say what is below (titles
and values may be worded better, facts may not change). Use the listed ids in
`clueOutputs` and in later cases' `clueInputs`.

Every name, time, number and place below is fixed for the whole season.

## Fixed facts (never change)

- Hoshi-ya: tiny ramen shop near Senso-ji, Asakusa. Closes at 10 PM. Star is its sign (white star on the blue curtain, apron badge, gold star on the scroll tube's cap).
- The scroll: 1925, seven steps. Steps 1–6 written on the scroll; step 7 on a small **blue strip** kept in a slot in the wooden roller. Kept in a black lacquer box on a shelf, inside a **black tube with a gold star** on its cap.
- Step 7 (told only in Case 12): "A handful of dried sardines from Mika's stall, cooked slowly at the end."
- Thursday 6:30 PM, alley: "Get the scroll on Friday night. Our new cup noodle needs its secret." Taiga sees only a grey cap from behind.
- Thursday 11 PM: Taiga slides the blue strip out; keeps it in his apron notebook.
- Friday 8 PM: a tall man in a grey cap eats at the table by the back door, signs the guest book "K.", tapes the back-door latch.
- Friday 10 PM close. 11:10 PM thief takes the tube. Shoe print: **size 28**, floury (flour bag by the back door).
- Friday 11:20 PM: Officer Ishida's night log: tall man, grey cap, long black tube, walking towards Kappabashi.
- Friday 11:42 PM: Kappabashi shop "Nabe-ya" (pot shop, open till midnight on Fridays): rain cover for a long tube, paid cash; he asked "Where can I keep this safe for a few days?" → "Coin lockers at Tokyo Station." Riku (going home) heard him tell a taxi "Ginza".
- Locker rule: things stay **3 days**, then go to the Lost and Found.
- Saturday 9:40 AM Ginza, 9:52 AM Tokyo (transit card). **Locker 0815** locked Saturday **9:58 AM**; opened by staff Tuesday 10:05 AM.
- Kaneda's new cup noodle: **Old Tokyo** (tastes flat; its plan says "Step 7: ???").
- Ono: short, **size 24** wooden sandals; Friday 10:35 PM to midnight at the Shinjuku public bath ("Matsu-yu"), as every Friday; wrote ten years ago to buy the recipe.
- Wednesday 5:15 PM: Taiga phones Hoshi-ya from the **green phone by the dog statue**, Shibuya: "The seventh step is safe. Trust me. Hoshi-ya will cook on Sunday."
- Water bus from Asakusa pier: boats at **6:00 PM** and **7:20 PM** (Thursday). Kaneda says he was on the boat "at 6:30"; his ticket is for 7:20. Riku saw him run from Hoshi-ya's alley to the pier at 7:15.
- Case 11: Kaneda's message to Taiga: "Bring the missing seventh step to the Skytree deck, 4 PM Saturday." The team told nobody it was missing (decided in Case 04).
- Ramen Cup: next Sunday, Ueno Park. Final word of Case 08 = **TRUST**, of Case 12 = **SHARE** (letters collected in that case's missions).

## What each case gives (ids → meaning)

| id | kind | must say |
|---|---|---|
| s6_ep01_c1 | clue | THE BIG FOOTPRINT: a floury size-28 shoe print by the shelf; a tall man. |
| s6_ep01_c2 | clue | TAPE ON THE LATCH: the back door could not lock; tape put on at dinner. |
| s6_ep01_c3 | clue | THE SCROLL LEFT IN ITS TUBE: the star tube is gone too. |
| s6_ep01_e1 | evidence | The Empty Lacquer Box (picture `objects/lacquer_box.webp`). |
| s6_ep01_e2 | evidence | The Guest Book: "Friday, 8 PM, back-door table: K." |
| s6_ep01_e3 | evidence | Grandma's Scroll Card: black tube, gold star; seven steps; step 7 on a blue strip in the roller (picture `objects/recipe_scroll.webp`). |
| s6_ep01_e4 | evidence | The Taped Latch (picture `objects/taped_latch.webp`). |
| s6_ep02_c1 | clue | THE MAN IN THE GREY CAP: tall, long black tube, 11:20 PM. |
| s6_ep02_c2 | clue | WET FOOTPRINTS TO THE LEFT: they lead out of the alley towards Kappabashi. |
| s6_ep02_c3 | clue | AFTER CLOSING: 10 PM close + 11:20 PM sighting → he came back after closing. |
| s6_ep02_e1 | evidence | Officer Ishida's Night Log (11:20 PM line). |
| s6_ep02_e2 | evidence | A Kappabashi Price Sticker (a pot-shop sticker with a pot drawing). |
| s6_ep02_e3 | evidence | (case's choice; alley-related) |
| s6_ep02_e4 | evidence | (case's choice; the route to Kappabashi) |
| s6_ep03_c1 | clue | A RAIN COVER AT MIDNIGHT: bought at 11:42 PM, paid cash. |
| s6_ep03_c2 | clue | A LOCKER AT TOKYO STATION: he asked where to keep it safe. |
| s6_ep03_c3 | clue | "TO GINZA": Riku heard him tell the taxi. |
| s6_ep03_e1 | evidence | Nabe-ya's Receipt: rain cover for a long tube, 11:42 PM, cash (picture `objects/rain_cover_receipt.webp`). |
| s6_ep03_e2 | evidence | (case's choice) |
| s6_ep03_e3 | evidence | (case's choice; Ono is at Kappabashi buying knives — first meeting, grumpy) |
| s6_ep03_e4 | evidence | The Locker Rule Card: 3 days, then Lost and Found (picture `objects/locker_card.webp`). |
| s6_ep04_c1 | clue | THE WAY TO THE LOST AND FOUND (signs/directions read). |
| s6_ep04_c2 | clue | THE STAR TUBE IS FOUND. |
| s6_ep04_c3 | clue | THE SEVENTH STEP WAS TAKEN OUT NEATLY: the roller's slot is empty and clean, no tear; done before the theft. Team: tell nobody. |
| s6_ep04_e4 | evidence | The Locker Record: locker 0815, locked Saturday 9:58 AM, opened Tuesday 10:05 AM. |
| s6_ep05_c1 | clue | WHAT STEP SEVEN DOES: the last step gives the broth its deep taste, cooked slowly at the end (no ingredient named). |
| s6_ep05_c2 | clue | OLD TOKYO TASTES FLAT: Kaneda's new cup noodle. |
| s6_ep05_c3 | clue | ONO ONCE WANTED THE RECIPE. |
| s6_ep05_e3 | evidence | Ono's Old Letter (ten years ago, offering to buy the recipe). |
| s6_ep06_c1 | clue | (Ono's letter is old / he gave up long ago — case's wording) |
| s6_ep06_c2 | clue | ONO WAS AT THE BATH: 10:35 PM to midnight Friday. |
| s6_ep06_c3 | clue | SIZE 24, NOT 28: Ono is short; his sandals are small. |
| s6_ep06_e2 | evidence | Ono's Own Recipe Strip (his soup's last step, on a white strip; later the decoy in Case 11). |
| s6_ep06_e4 | evidence | Ono's Tip: "Ask the boy. Taiga knows the seventh step." |
| s6_ep07_c1 | clue | "THE SEVENTH STEP IS SAFE" (the phone message). |
| s6_ep07_c2 | clue | FLOUR BY THE PHONE. |
| s6_ep07_c3 | clue | WHITE HEADBAND, STAR BADGE: Hoshi-ya's apron. |
| s6_ep07_e1 | evidence | The Phone Message (Wednesday 5:15 PM, green phone, Shibuya). |
| s6_ep08_c1 | clue | TAIGA'S WISH PLAQUE: "Please keep Grandma's seventh step safe until Sunday." |
| s6_ep08_c2 | clue | TAIGA TOOK THE STRIP: Thursday 11 PM. |
| s6_ep08_c3 | clue | THE VOICE IN THE ALLEY: "Get the scroll on Friday night. Our new cup noodle needs its secret." |
| s6_ep08_e4 | evidence | The Seventh Step (the blue strip, folded in Taiga's notebook; its words not shown until Case 12). |
| s6_ep09_c1 | clue | TWO BOATS: 6:00 PM and 7:20 PM. |
| s6_ep09_c2 | clue | HIS TICKET SAYS 7:20. |
| s6_ep09_c3 | clue | HE RAN FROM THE ALLEY AT 7:15 (Riku). |
| s6_ep09_e4 | evidence | The Broken Alibi (water-bus ticket, 7:20 PM). |
| s6_ep10_c1 | clue | THE GREY CAP (on his coat stand; Officer Ishida knows it). |
| s6_ep10_c2 | clue | "STEP 7: ???" on the Old Tokyo plan. |
| s6_ep10_c3 | clue | SIX MINUTES BEFORE THE LOCKER: Tokyo 9:52, locker 9:58. |
| s6_ep10_e3 | evidence | The Transit Card Record (Ginza 9:40, Tokyo 9:52, Saturday). |
| s6_ep11_* | | the meeting decoded; Kaneda gives himself away ("missing seventh step"; "This is not Hoshi-ya's seventh step"); confession. |
| s6_ep12_* | | Mika's dried sardines; the seven steps cooked in order; SHARE. |

Unlisted ids (e2/e3 marked "case's choice", every m-level detail) are the
case writer's, true to the bible.

## What each case takes (put in `clueInputs`)

From `story_bible.json` `clueThreads` (`from` → the mission in `to`): each
mission listed in a thread's `to` has that `from` id as an input (use
`recall` for evidence shown again from the notebook — at most one per
mission —, `answerDerivation` when the answer is worked out from it,
`textMention` when its words are only mentioned, `evidenceLink` with
`evidenceLinkLine` at most once per mission). Every case after Case 01 uses
at least one earlier clue.

## Play per mission — 70% on pictures, 30% reading (the user's rule)

The user wants about **70% of the season's 48 puzzles played on pictures or
with people** (look round, search, traces, lens, picture choice, witness
compare, evidence talk) and **at most 30% solved by reading a text**
(text_choice, word_entry, number_entry, order_sequence, timeline_board,
record_mismatch, letter_tile_lock, combo_dial_lock). Too many
"read the letter/guide/notice and answer" puzzles is the thing to avoid.
This grid gives 34 picture/people puzzles (71%) and 14 reading ones (29%):
**keep it**. A mission on pictures still has words (a short report line, a
note, a witness's line), but the player solves it by looking, tapping,
dragging, comparing or showing evidence — not by reading a long text.

| case | m1 | m2 | m3 | final |
|---|---|---|---|---|
| 01 | spot_difference (Taiga's phone photo of the shop at closing vs the shop now: box open and empty, tube gone, tape on the latch, floury footprint) | witness_compare (Mika, Chiyo, Taiga: when was the box last seen) | picture_choice (which tube is Hoshi-ya's, from the scroll card) | number_entry (the time window, e.g. 10 PM close) |
| 02 | evidence_talk (Officer Ishida; show the footprint and the latch) | dark_room_search (back alley: finds by report lines) | trace_deduction (wet footprints and sticker → which way) | order_sequence (the night's events) |
| 03 | scene_explore_choose (Kappabashi: find the shop, choose the right shop picture) | witness_compare (Riku, Nabe-ya's owner) | lens_inspect_word (the receipt on Nabe-ya's counter) | text_choice (where did the scroll go) |
| 04 | scene_explore_choose (station dome: the locker rule card, choose the way) | dark_room_search (Lost and Found shelves: find the tube by report lines) | spot_difference (Grandma's old photo of the open scroll vs the found scroll: the blue strip gone, the roller slot empty and clean, plus 1-2 harmless changes) | combo_dial_lock (0815) |
| 05 | timeline_board (broth steps 1-6 + step 7 missing) | scene_explore_choose (showroom) | evidence_talk (Kaneda; he gives Ono's letter) | picture_choice (which bar is Ono's, from the letter's description) |
| 06 | lens_inspect_word (Ono's letter: its date, ten years ago) | witness_compare (bath owner, Riku) | number_entry (sandal size 24) | evidence_talk (Ono, cleared, gives the tip) |
| 07 | witness_compare (people near the green phone) | trace_deduction (Shibuya: flour, footprints, phone) | picture_choice (which apron, by headband and star badge) | word_entry (the caller: TAIGA) |
| 08 | scene_explore_choose (wish plaques: find Taiga's) | evidence_talk (Taiga; show the message and the slot) | lens_inspect_word (Taiga's notebook page: the strip) | letter_tile_lock (TRUST) |
| 09 | lens_inspect_word (pier: timetable board and ticket) | witness_compare (Riku, ticket seller) | record_mismatch (his words vs his ticket) | number_entry (the boat time 7:20) |
| 10 | dark_room_search (office: cap, receipt, plan by report lines) | lens_inspect_word (the Old Tokyo plan: "Step 7") | timeline_board (transit card + locker) | evidence_talk (with Officer Ishida, show the proof) |
| 11 | scene_explore_choose (Skytree deck: where to wait, choose the spot) | evidence_talk (Kaneda: show cap, receipt, record, ticket) | picture_choice (which strip: Ono's decoy vs the real blue strip) | order_sequence (what happened, Friday night to Saturday) |
| 12 | scene_explore_choose (Tsukiji: find Mika's stall, choose the sardines) | spot_difference (the Cup stage as Grandma's set-up sketch shows it vs as it is: what is still missing to cook) | order_sequence (cooking the seven steps) | letter_tile_lock (SHARE) |

Reading count: 01 F, 02 F, 03 F, 04 F, 05 m1, 06 m3, 07 F, 08 F, 09 m3+F,
10 m3, 11 F, 12 m3+F = 14. Change a kind only when the clue truly needs it,
keep the reading count at 14 or less, and say why in `notes`.
Puzzles on pictures need their pictures in `assets_part_<caseId>.json`
(scene picture, cut-outs, choice pictures, witness portraits).

The user also asked for finding hidden things and zooming in: that is
`dark_room_search` (find things by the report's lines, zoom and drag) and
`lens_inspect_word` (a magnifying glass over the picture) — use them fully,
small things placed in busy scenes.

### spot_difference (new for the generator — Cases 01 m1, 04 m3, 12 m2)

Paris Case 02 M1's engine (`SpotDifferences`, `CompareScene`,
`lib/data/models/painter_puzzles.dart`; its data in
`lib/data/mock/season2/episode02_mock.dart` and the Paris compare table).
The generator does not make it yet; the lead adds that before the pictures
are made. Plan it like this (the generator will read exactly this):

- `puzzle`: `paletteId: spot_difference`, `engineTable: compares`,
  `missionType: spotDifferences`, `surface: mission`, `status:
  awaitingAssets`, `assetNeeds` = the two pictures' asset ids.
- `answerSpec`: `options` = one per change (`id`, `label` a short Rookie
  line of what changed, e.g. "The lid is open"), 3–5 options, every one a
  real change; `answer` = all option ids joined by commas in option order.
- `play.compare`: `before` and `after` (each `{ "file": "assets/…webp" }`),
  `pixels` `{width: 1536, height: 1024}` (the two pictures the same size and
  the same view), `beforeLabel` / `afterLabel` (tab names, CAPS, e.g.
  "LAST NIGHT" / "THIS MORNING"), `task` (what to do, one Rookie line),
  `missLine` (a tap on no change), `changes`: `[{ "optionId", "area":
  [left, top, right, bottom] in the picture's pixels, "found": the line said
  when found, "checklist": the note's line ticked when found }]`, `opening`
  ([left, top, right, bottom] in the picture's pixels, optional).
- Pictures: the `before` is drawn first; the `after` asset `references` the
  `before` and its prompt says "the same picture exactly, with only these
  changes: …" so nothing else differs. Each change big enough for a finger
  (≥ 80 px on 1536), apart from the others. Note in `notes` that the areas
  are to be measured on the made pictures.
Witnesses and talk speakers who are not season characters get their own
portrait asset (`use: puzzle`); season characters reuse their base portrait
(`characters/<firstname>_base.webp`).

## Pictures for puzzles

Each case writer puts the case's new puzzle pictures (scene pictures for a
look round / search / traces / lens, cut-outs, choice pictures, extra
portraits) in `planning/assets_part_<caseId>.json` as a JSON array of
manifest entries (the shape of `assets.manifest.json` `assets[]`,
`status: planned`, `outputPath` under `assets/seasons/season_06_tokyo/`,
`.webp`, scenes 1536x1024 `stylePreset: tokyo_scene`, objects 1024x1024
`object`, portraits 1024x1536 `character`). They are merged into the
manifest afterwards. Already in the manifest (reuse, do not add again):
places (`locations/<placeName>.webp`), character portraits
(`characters/<firstname>_base.webp`), `objects/lacquer_box.webp`,
`objects/recipe_scroll.webp`, `objects/taped_latch.webp`,
`objects/rain_cover_receipt.webp`, `objects/locker_card.webp`.
