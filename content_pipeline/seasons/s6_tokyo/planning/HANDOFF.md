# 시즌 6 도쿄 — 이어서 작업하기 (2026-11-27 기준)

다른 세션에서 이 문서만 읽고 이어갈 수 있게 쓴 인수인계 문서입니다.
작업 절차의 기준은 `.claude/skills/create-season` 스킬과 `tool/season_factory/README.md`입니다.

## 1. 지금 상태 한 줄

기획·그림 97장·코드 생성까지 끝났고, **`flutter analyze`와 시즌 테스트 통과 확인이 안 된 상태**에서 멈췄습니다.
멈춘 이유는 코드 오류가 아니라 PC 메모리 부족입니다(§5).

## 2. 끝난 것

- 기획: `plan_season.dart check` 0 ERROR. 12개 케이스, 레벨(Junior/Master) 전부 작성.
- 그림: 97장 전부 생성, 한 장씩 검토, `assets/seasons/season_06_tokyo/`에 반영.
  - 다시 만든 4장: `skytree_deck`, `c02_find_prints`, `c04_scroll_today`, `tsukiji_stalls`.
  - 찾기 물건 9장은 흰 배경으로 만들어 `tool/asset_cutout/cutout.dart`로 오려냄(모델이 투명 배경을 못 만듦).
- 좌표 측정: 지도 랜드마크, 모든 탐색·수색·흔적·돋보기·기록·비교 장면. `measuredOn` 해시 기록.
- 생성: `lib/data/generated/s6_tokyo/*`, `generated_seasons.g.dart`, `generated_season_art.g.dart`, `generated.manifest.json` (팩토리 실행 24번).
- 새 기능: `spot_difference` 퍼즐을 기획에서 생성할 수 있게 함(`play.compare` → `compares` 표 → `CompareScene`).
  - `tool/season_gen/plan_models.dart`, `play_check.dart`, `generate_case.dart`, `schema/mission_plan.schema.json`
  - `lib/data/models/painter_puzzles.dart`, `lib/features/mission/widgets/spot_differences.dart` (라벨 3개를 선택 인자로; 파리 기본값 유지)
  - `test/season_gen/spot_difference_generation_test.dart` (3개 통과)
- 비용: 약 $5.18 사용 / 예산 $12 (`content_pipeline/image_budgets.json`). 계정 충전액은 $10.70.

## 3. 바로 다음에 할 일

```sh
dart run tool/season_factory/season_factory.dart status content_pipeline/seasons/s6_tokyo
dart run tool/season_factory/season_factory.dart run content_pipeline/seasons/s6_tokyo
```

`run`은 멈춘 곳(생성 → analyze → 시즌 테스트)부터 이어집니다. 종료 코드별 대응은 create-season 스킬의 표를 따릅니다.

확인이 필요한 것: 실행 23에서 analyze가 생성 파일의 `unused_shown_name`(`dart:ui`의 `Size`) 경고로 실패(종료 60)했습니다.
`generate_case.dart`의 import 판별을 고쳤고(본문에 `Size(` / `Size.`가 있을 때만 import) 실행 24에서 다시 생성했지만,
analyze 도중 메모리 부족으로 끊겨서 **경고가 사라졌는지 아직 확인하지 못했습니다.**

## 4. 그 뒤 남은 일

1. `flutter analyze`, `flutter test test/generated_seasons_test.dart` 통과.
2. 전체 `flutter test` 한 번(새 시즌 = 릴리스 마일스톤).
3. 표지 구도: `season.plan.json`의 `art.cover.archiveLook / crop / push`가 아직 `[0, 0]`. 표지를 보고 맞출 것.
4. Case 04 `find_star_tube` 다시 만들기: 뚜껑 표시가 별이 아니라 꽃잎 다섯 장처럼 보임. 프롬프트 수정 → reject → 재생성 → 다시 오려내기.
5. 앱 화면에서 확인(아직 한 번도 못 봄): 오려낸 물건이 장면 위에 자연스럽게 얹히는지, Case 04 문 표지(우산/가방)가 폰 크기에서 구분되는지.
6. `asset_pipeline.dart --manifest <manifest> --doctor`, `asset_size_report.dart`, `flutter test test/asset_optimizer test/asset_bundle_decode_test.dart`.
7. `content_pipeline/asset_work/s6_tokyo/`를 `~/world_mystery_backups/`에 백업하고 sha256 비교.
8. 문서 갱신: PLAYBOOK 표에 `spot_difference` 행, GAMEPLAY_CATALOG의 "지원 안 함" 문구, CASE_CONTRACT의 `opening`이 픽셀 단위라는 점.
9. `planning/FACTORY_REPORT.md`(한국어)와 최종 보고.
10. 시즌 팩 업로드는 **사용자 승인 후에만**.

## 5. 알아 둘 것 / 함정

- **메모리**: 이 PC(31.7GB)에서 프로세스 합계는 7GB인데 여유가 0.5GB였습니다. 약 18GB가 프로세스 목록에 안 잡힙니다(커널/드라이버 쪽으로 추정, 원인 미확인).
  Hyper‑V VM을 꺼도 돌아오지 않았습니다. 재부팅 후 다른 무거운 프로그램을 띄우기 전에 팩토리를 돌리는 것이 안전합니다.
  Claude Code가 메모리 부족으로 백그라운드 작업을 끊으면, 사용자가 다시 하라고 할 때만 재시작합니다.
- **`content_pipeline/asset_work/s6_tokyo/`는 사용자 요청으로 `main`에 커밋돼 있습니다**(2026-11-27, 283개 파일 487MB).
  원본 PNG, 검토 시트, 격자 시트, 오려낸 PNG, `superseded/`, `pipeline_state.json`이 들어 있습니다.
  `asset_work/` 자체는 여전히 `.gitignore` 대상이라, 이 폴더에 **새로 생기는 파일은 자동으로 잡히지 않습니다**. 올리려면 `git add -f`가 필요합니다.
  다른 시즌의 작업 폴더는 Git에 없습니다.
- 오려낸 9장은 `pipeline_state.json`의 기록(sha, 크기, hasAlpha)을 손으로 맞췄습니다. 백업: `pipeline_state.before_cutouts.json`.
- `season_factory.dart reviewed` / `reject`는 `.claude/settings.local.json`에 허용 규칙이 있어야 실행됩니다(이 PC에는 추가됨, Git에는 없음).
- `test/puzzle_engine_collisions_test.dart`가 `mission_screen.dart`의 CRLF 때문에 1건 실패합니다. 이번 작업에서 건드리지 않은 파일이고, 이전부터 실패했는지는 확인하지 못했습니다.
- 이 PC에는 python이 없습니다. JSON 편집은 node 또는 dart로.
- `rig`(OpenRig) 명령이 이 PC에 설치돼 있지 않아 큐 등록과 dev-review 요청을 하지 못했습니다.

## 6. 사용자에게 알린 품질 메모(미결)

- 옛 도쿄 컵의 문: 기획·보드에서는 도리이, Case 05 컵 선택지 그림에서는 지붕 있는 절 문.
- 리쿠가 흰 머리띠를 하고 있음(머리띠는 Case 07에서 타이가의 단서).
- 그림 프롬프트 사전 검토는 건너뛰었고, 대신 97장을 전부 직접 보고 검토함.
- 남은 예산(약 $6.8)으로 증거 그림을 더 만들지는 사용자와 정할 것.

## 7. 지키는 규칙

한국어로 답하기 · `flutter build apk` 같은 긴 빌드 금지 · 임시 그림 금지 · `assets/` 파일 덮어쓰기·삭제 금지(거절한 그림은 `superseded/`로) ·
`approve.dart`로 기획을 대신 승인하지 않기 · 사용자가 말하기 전에는 커밋·푸시·업로드 금지.
