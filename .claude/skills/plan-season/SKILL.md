---
name: plan-season
description: Plan a whole new World Mystery season (12 cases, 3 acts) from just a season number and a city — story bible, SeasonPlan, 12 CasePlans, asset manifest, checks and report, no picture made. Use when the user asks only to plan or write a season's cases ("시즌 5 도쿄 기획만 해", "plan season 5 in Tokyo"). When they ask to make a season ("시즌 4 뉴욕 제작해", "이미지 예산 $10"), use create-season, which runs this planning first and then carries the season into the game.
---

# Plan a season

**Standing rules (the user, 2026-12-07, every season):** follow
`tool/season_planner/PLAYBOOK.md` "Standing rules for every season" —
no story-logic dead ends, a clue used at most one case later, level
sentence length and words checked line by line, a glossary that covers
every form on screen, the city's real culture in the story, and every
evidence card drawn as its own real picture (never an icon), and a
different place picture for every different mission place. About 60–70% of missions are
observation/manipulation, 30–40% reading/deduction (rule 8).
A typed answer's blank has one _ per letter — in the prompt and in every hint, letter or wrong-answer line, at every level — and a lens card gets a
close-up picture (rule 9). Each mission and each case follows from
the one before in a way a child can follow (rule 10). Check all ten before reporting.

The user gives a season number and a city. You plan everything else yourself
— title, mystery, characters, places, twelve cases, puzzles, answers, hints,
clue links, ending, pictures — and report back. Do not ask them for titles
or answers.

Follow `tool/season_planner/PLAYBOOK.md` step by step. In short:

1. Check git state and that the season number and folder are free; read
   `CLAUDE.md` §20 and the trial season `content_pipeline/seasons/s3_rome/`
   as the worked example (its shapes, not its story).
2. `dart run tool/season_planner/plan_season.dart init --season <n> --city <City>`
3. Write `planning/story_bible.json`, then `season.plan.json` (with its
   opening, `prologue`: PLAYBOOK §1 "The opening"), then the twelve
   `cases/<caseId>/case.plan.json`, and `assets.manifest.json` alongside
   (with its one `prologue` picture, PLAYBOOK §3).
   Choose each mission's play from its clue (PLAYBOOK §2 "Choosing how each
   mission is played"; the game's play types are in
   `tool/season_gen/GAMEPLAY_CATALOG.md`): text puzzles, and the missions on
   pictures the generator makes — a look round (`explores`), a search
   (`investigations`), a talk with witnesses (`dialogues`), a picture choice
   (`imageChoice`). Their pictures go in the manifest with `use: puzzle`;
   their areas are measured on the made pictures before generation.
   Where the story needs it (not everywhere), add the story around a
   puzzle (PLAYBOOK §2 "The story around the puzzles"): a short talk before
   or after it (`play.talk`), the mission's own Discovery Moment
   (`play.discovery`), and the final's ending (`play.ending`).
4. `plan_season.dart format <dir>` then `plan_season.dart check <dir>`; fix every
   ERROR and the real WARNINGs; repeat.
5. Write each case's `englishReview`, run `check` once more, and report in Korean.

Limits: no OpenAI call, no picture made, no `SeasonCatalog` change, no change to
London or Paris content, no commit or push unless asked. If the story must
change an existing season or a decision the user made, stop and ask.
