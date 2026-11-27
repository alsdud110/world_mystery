# Season 6 Tokyo — levels and story flow

Two things every case writer follows, on top of `CASE_CONTRACT.md` and the
playbook: the English of each level, and how the story runs from mission to
mission and from case to case.

## 1. The three levels

The plan (`case.plan.json`) is the game and its English is **Rookie's**.
`cases/<caseId>/levels.json` gives every Rookie line again at **Junior** and
**Master** (`dart run tool/season_gen/case_levels.dart skeleton <case.plan.json>`
writes the file with every Rookie line; you fill `junior` and `master`).
Every level is the same game: the same facts, answers, choices (as many, same
order), clues, evidence, pictures. Only the English changes.

### Rookie (A1, the plan's own English) — stricter than the tool

- **At most 10 words a sentence** (the tool allows 15; we do not use it).
  One idea per sentence. Break long thoughts into two.
- **Basic words only**: the words a beginner meets first (go, see, find,
  big, small, door, box, man, time, night, after, before, left, right, eat,
  cook, soup, shop, card, cap, tube, step, safe). A Tokyo or food word the
  story needs (ramen, broth, scroll, lacquer, rickshaw, locker, receipt,
  latch, sardines, alibi) goes in the glossary and is explained once in
  easy words the first time ("A latch keeps a door shut.").
- Present simple and past simple; can / will / must. No idioms, no phrasal
  verbs that hide their meaning ("figure out", "come across" → "find").
- Say the noun again instead of an unclear "it/he". Numbers and times in
  digits (11:20 PM, size 28, 0815).
- Hints: direct and concrete. First "where to look" ("Read the time on the
  receipt."), second "how to think" ("Is it before or after 10 PM?").
- Talks: 3-8 words a line.
- Letters: under 80 words, short lines.

### Junior (A2–B1)

- Up to about 15 words a sentence; join ideas with because, so, when,
  before, after, but, while.
- More varied everyday words (notice, discover, explain, borrow, nervous,
  careful, closed, important), present perfect and past continuous.
- Hints step by step: point to the place and to the comparison to make.
- Harder words it brings: `glossary.junior` (one lower-case word → Korean).

### Master (B1–B2)

- Longer sentences (up to about 22 words), relative clauses, richer words
  (meticulous, reluctant, apprentice, deliberately, alibi, confess,
  suspicious) — rich, never obscure or old-fashioned.
- Hints indirect: a question that leads to the reasoning ("Which line of
  the log could not be true if he was on the boat?"). Never leave out what
  the answer needs; never add a reasoning step.
- Still tells clearly how to play (Tap…, Drag…, Choose…).
- Harder words it brings: `glossary.master`.

### The same at every level (never reworded)

Names (people, places, evidence, titles, ALL-CAPS labels), numbers, times,
codes, answers, the words a puzzle reads or the player types (a search's
`reportLine`, a timeline `relations[].line`, an inspect `taskLine`/`checks`
line, letter-tile words), short choices, `{detectiveName}`, a mission's short
learning expressions (keep them inside the level sentences too). A short
title or label may stay the same; everything else is really rewritten —
`case_levels.dart check` refuses a level that gives back more than half its
sentences (six words or more) as Rookie's.

### One line at three levels (examples for this season)

| Rookie | Junior | Master |
|---|---|---|
| The box is empty. The scroll is gone! | The lacquer box is empty, and the old scroll has disappeared! | The lacquer box lies open and empty: the hundred-year-old scroll has vanished. |
| Look at the shoe print. It is very big. | Look closely at the shoe print by the shelf. It is much bigger than Taiga's. | Study the floury shoe print beside the shelf; whoever left it must have unusually large feet. |
| The shop closes at 10 PM. | Hoshi-ya closes its doors at 10 PM every night. | Every night, without exception, Hoshi-ya closes its doors at 10 PM. |
| Hint: Read the time in the night log. | Hint: Find the line in the night log that gives a time after closing. | Hint: Which entry in the officer's log shows someone was still about after the shop had shut? |

### Checking the levels

```sh
dart run tool/season_gen/case_levels.dart skeleton content_pipeline/seasons/s6_tokyo/cases/<caseId>/case.plan.json
dart run tool/season_gen/case_levels.dart check --season content_pipeline/seasons/s6_tokyo/season.plan.json content_pipeline/seasons/s6_tokyo/cases/<caseId>/case.plan.json
dart run tool/season_gen/case_levels.dart review content_pipeline/seasons/s6_tokyo/cases/<caseId>/case.plan.json
```

Write levels only once the case plan is final (the skeleton follows the plan's
lines). Read `review` (R / J / M one under another) and fix any line where a
level leads to another answer, leaves out what the answer needs, makes a
wrong choice right, or gives the answer away more than Rookie does.

## 2. The story flow

### Inside a case: the missions climb to the case's question

- The case's `question` (story bible) is answered by its final; each mission
  answers one smaller question on the way, and the next mission starts from
  what the last one found. Write each mission's `transition` so it leads
  straight into the next mission's `story` (same people, the next place or
  the next thing to look at, a reason to go there).
- The final's `story` sums up what the three missions found, in one or two
  lines, before its puzzle.
- No mission is a detour: if a mission's clue does not help the case's
  question or a later case (CASE_CONTRACT), change the mission.

### Between cases: one case ends where the next begins

The last lines of a case (the final's `transition`, its `play.ending` if
any, `caseSummary`) and the first lines of the next (case `intro`, `synopsis`,
Mission 1's `story`) meet at the same moment. Use these handoffs exactly
(day, time, place, who, the reason to go):

| from → to | the old case ends with… | the new case opens with… |
|---|---|---|
| 01 → 02 | Saturday ~7 AM at Hoshi-ya. Grandma: "Officer Ishida works at night. His police box is on the corner." | Saturday 8 AM at the police box; Officer Ishida is finishing his night shift, his night log on the desk. |
| 02 → 03 | Saturday ~9 AM in the back alley: the pot sticker is from Nabe-ya on Kappabashi Street; the wet footprints went that way. Nabe-ya opens at 10. | Saturday 10 AM on Kappabashi Street; Nabe-ya opens its shutter. Riku, who lives above the shop next door, is outside. |
| 03 → 04 | Saturday ~noon: lockers keep things 3 days, then the Lost and Found. "If he used a locker on Saturday, we go on Tuesday." | Tuesday 10:30 AM in the domed hall of Tokyo Station, with Grandma Chiyo. |
| 04 → 05 | Tuesday ~noon at the Lost and Found: tube found, step 7 missing; the team agrees to tell nobody. Grandma's phone rings: the Ramen Cup's sponsor, Mr. Kaneda, heard the scroll was found and wants to help: "Come to my showroom in Ginza tomorrow at 10." | Wednesday 10 AM at the Kaneda Noodles showroom, Ginza; Kaneda welcomes Grandma and the detective. |
| 05 → 06 | Wednesday ~11 AM: Ono's old letter. "Ono's bar in Shinjuku opens at 5 PM." | Wednesday 5 PM at Ono's tiny ramen bar in Omoide Yokocho. |
| 06 → 07 | Wednesday ~7 PM, Ono cleared: "Ask the boy." Then Grandma phones: "A strange message came to the shop at 5:15 PM, from a phone in Shibuya." | Wednesday 8 PM at Shibuya Crossing, by the green phone next to the dog statue; Hana plays the message Grandma sent her. |
| 07 → 08 | Wednesday ~9 PM: the badge is Hoshi-ya's; the caller is Taiga. Hana: "Taiga goes to Meiji Shrine early every Thursday." | Thursday 7 AM at Meiji Shrine. |
| 08 → 09 | Thursday ~8 AM: "Our new cup noodle" means Old Tokyo, Kaneda's. Hana phones him; he says: "Last Thursday at 6:30 PM? I was on the water bus from Asakusa." | Thursday 6 PM, one week to the day, at the Asakusa water-bus pier. |
| 09 → 10 | Thursday ~7:30 PM, the alibi broken. Officer Ishida: "We need proof." Kaneda phones: come to his office tomorrow at 6 PM to see the Cup's stage plans. | Friday 6 PM at Kaneda Noodles, Ginza: Kaneda takes a long phone call downstairs; Officer Ishida and the detective wait in his office. |
| 10 → 11 | Friday ~8 PM: the proof is found. That night Taiga gets a message from Kaneda: "Bring the missing seventh step to the Skytree deck, 4 PM Saturday." | Saturday 3:30 PM, Tokyo Skytree, the plan ready. |
| 11 → 12 | Saturday ~5 PM: Kaneda confesses; Taiga gives Grandma the blue strip. Grandma: "Tomorrow at dawn, we go to Tsukiji." | Sunday 5 AM at Mika's stall, Tsukiji; then the Ramen Cup in Ueno Park. |

Within these, the case writer decides every detail; the facts of
`CASE_CONTRACT.md` and the bible never change.
