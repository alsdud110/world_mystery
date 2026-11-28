# 시즌 6 도쿄 — 팩토리 보고 (2026-11-28)

`season_factory.dart run content_pipeline/seasons/s6_tokyo`가 **종료 코드 0**으로 끝났습니다.
시즌은 게임에 들어가 있고(`lib/data/generated/s6_tokyo`), 시즌 팩은 준비만 되어 있습니다(업로드는 사용자 승인 후).

## 1. 그림

| 구분 | 수 |
|---|---|
| 게임이 보여 주는 그림 | 97장 (전부 `validated`, doctor 이상 없음) |
| 다시 만든 그림 | 4장: `skytree_deck`, `c02_find_prints`, `c04_scroll_today`, `tsukiji_stalls` (이전 판은 `asset_work/s6_tokyo/superseded/`) |
| 오려낸 찾기 물건 | 9장 (흰 배경으로 만들고 `tool/asset_cutout/cutout.dart`로 오려냄; 원본은 `superseded/by_hand/`) |
| 거절된 그림 | 4장 (위 다시 만든 4장의 첫 판: 랜드마크 구도 어긋남, 발자국 불명확, 두루마리 글자, 가게 배치) |

WebP 설정 (`pipeline_state.json`의 `optimized`, cwebp 1.6.0, policy v2):

| 종류 | 장수 | 설정 |
|---|---|---|
| scene(장소) | 16 + 3 | `-q 88 -sharp_yuv` / `-q 92 -sharp_yuv` |
| evidence(증거) | 18 + 12 + 1 | `-q 95` / `-q 92` / `-near_lossless 60` |
| puzzle(퍼즐·측정 장면) | 20 | lossless |
| puzzle(오려낸 물건, 알파) | 9 | `-q 90 -alpha_q 100` |
| character(초상) | 14 | `-q 94 -sharp_yuv` |
| document(문서) | 3 + 1 | `-near_lossless 60` / lossless |

크기: `assets/seasons/season_06_tokyo/` 69 MB (cases 44 MB, characters 9.4 MB, locations 8.9 MB, objects 5.4 MB, cover 1.1 MB).
앱 번들에는 표지 폴더만 들어가고(1.1 MB, 사이즈 리포트 "new area"), 나머지 95장은 시즌 팩으로 내려받습니다.
시즌 팩 `season_06_tokyo v8e2aeaa86d9a0f51`: 97장 72,240,714 bytes + 매니페스트, `build/season_packs/season_06_tokyo/8e2aeaa86d9a0f51/`에 스테이징. 버킷에는 아직 0장.

## 2. 비용

- 팩토리 지출 `spentUsd` **5.18 USD** / 예산 12 USD (`content_pipeline/image_budgets.json`, 2026-11-27 승인). 남은 예산 약 6.8 USD.
- 이번 세션(2026-11-27~28)에는 API 호출이 없었습니다(그림 생성 없음).

## 3. 측정

지도 랜드마크(`art.map.landmarks`, `measuredOn` 해시), 탐색(look round) 6장면, 수색·흔적·돋보기·기록·비교 장면 전부 만들어진 그림 위에서 측정. `status`가 "measured everything made".
이번 세션에서 바꾼 측정값: Case 12 M1 탐색의 `opening`을 `[0, 20, 1536, 1000]` → `[0, 400, 1536, 1000]` (320×568 폰의 Junior/Master에서 바구니가 첫 화면 밖으로 밀려서).

표지 구도(`art.cover`): `archiveLook [0, -0.2]`, `crop [0, 0]`, `push [0, -0.2]` — 탑과 스카이트리가 위쪽에 있어 위로 올려 잡음.

## 4. 테스트

| 검사 | 결과 |
|---|---|
| `flutter analyze` (팩토리 8단계) | 통과 |
| `flutter test test/generated_seasons_test.dart` | **257 통과, 0 실패** (도쿄 Rookie/Junior/Master 전체 플레이, 탐색 6장면 × 폰 4종) |
| `asset_pipeline.dart --doctor` | 97장 기록대로 |
| `asset_size_report.dart` | 경고 1(기존, 1200 KB 넘는 런던 파일들; 도쿄 아님) |
| `flutter test test/asset_optimizer test/asset_bundle_decode_test.dart` | 22 통과, 1 실패 — `assets/shared/symbols/mark_gear·mark_key·sun_token.webp`가 optimizer 기록에 없음. 커밋 d839edb(런던 보드 글리프)에서 온 파일이라 도쿄와 무관, 이번에 손대지 않음 |
| 전체 `flutter test` | §6 참고 |

이번 세션에서 고친 것 (팩토리 run 25→35회):

1. 도쿄 그림이 어느 번들에도 등록돼 있지 않아 모든 장면이 안 뜸 → `season_factory.dart packs`로 `season_pack_manifests.g.dart` 생성, `SeasonPack.tokyo`·`SeasonIds.tokyo` 추가.
2. Case 09 기록 카드의 `note`가 레벨별로 달라 구조 검사 실패 → 서울 선례대로 세 레벨 같게.
3. 플레이스루 테스트(`test/sandbox/season_playthrough.dart`, `single_case.dart`)가 도쿄가 처음 쓰는 조합을 몰랐음 → `spot_difference`(compares), 대화 앞·뒤 talk, 최종이 아닌 `TalkScene` 미션, talk의 질문 단계(`case-talk-q-*`), 긴 대사의 `READ ALL`, Master에서 카드 아래로 내려간 봉인 편지 스크롤.
4. 320×568 폰 레이아웃 2건 → `_NoteCard` 스크롤, 탐색 액션 패널 위 여백 sm→xs (버튼 두 줄이 1.2px 넘침).
5. `generate_case.dart`의 `dart:ui` import 판별(이전 세션) → analyze 경고 사라짐 확인.

## 5. 백업

`content_pipeline/asset_work/s6_tokyo/` → `~/world_mystery_backups/s6_tokyo_asset_work_2026-11-27/`: 283 파일 486 MB, sha256 전부 일치.

## 6. 확인 못 한 것 / 남은 일

- **실기기 확인 없음**: 오려낸 물건이 장면 위에 자연스럽게 얹히는지, Case 04 문 표지(우산/가방)가 폰에서 구분되는지, 표지 구도.
- Case 04 `find_star_tube`: 뚜껑 표시가 별이 아니라 꽃잎 다섯 장처럼 보임. 프롬프트 수정 → `reject` → 재생성(유료, 예산 안) → 다시 오려내기 + `pipeline_state.json` 수기 보정이 필요해 사용자 결정 후 진행.
- 옛 도쿄 컵의 문: 기획·보드는 도리이, Case 05 선택지 그림은 지붕 있는 절 문. 리쿠의 흰 머리띠(Case 07 타이가 단서와 겹침).
- 전체 `flutter test` 결과는 세션 보고에 적음. `multi_season_test` 등 시즌 목록을 고정한 테스트가 도쿄를 모를 수 있음.
- 시즌 팩 업로드: `season_factory.dart upload content_pipeline/seasons/s6_tokyo --approved` (승인 후). 다음 앱 업데이트는 `lib/data/generated/s6_tokyo`와 `lib/core/assets/season_pack_manifests.g.dart`를 실어야 함.
- `--write-baseline`은 시즌이 받아들여진 뒤.
- 문서 갱신 완료: PLAYBOOK `spot_difference` 행, GAMEPLAY_CATALOG 지원 표시, CASE_CONTRACT `opening` 픽셀 단위.

## 7. 미션 장소 추가 (2026-11-28, 같은 날 두 번째 작업)

장소 하나로 M1–M3·최종을 모두 치르던 7개 케이스(C1, C3, C5, C7, C9, C10, C11)에 M2·M3 장소 그림 14장을 새로 넣음 (`locations/`, 모두 같은 장소의 기존 그림을 참조 그림으로 사용).

| 케이스 | M2 | M3 |
|---|---|---|
| C1 | `hoshiya_back_table` (위치 이름 THE BACK-DOOR TABLE, 이야기 첫 줄 "sit at the back-door table") | `hoshiya_counter` |
| C3 | `nabeya_front` | `nabeya_inside` (최종도) |
| C5 | `showroom_tasting` | `showroom_prize_wall` (THE PRIZE WALL) |
| C7 | `shibuya_green_phone` | `shibuya_taxi_stand` |
| C9 | `sumida_riverwalk` (THE RIVER PATH) | `pier_ticket_booth` |
| C10 | `kaneda_cork_board` | `kaneda_desk` |
| C11 | `skytree_glass_floor` | `skytree_window` (BY THE WINDOW) |

- API 호출 16번, 그중 거절 2장: `showroom_tasting`, `showroom_prize_wall` (저녁으로 그려짐, C5는 수요일 아침; 수상 벽 트로피가 너무 작음) → 프롬프트 고쳐 다시 만듦.
- 비용: `spentUsd` 5.18 → 6.05 USD (이번 작업 약 0.88). 남은 예산 약 5.95 USD.
- C1·C3·C9 M2 목격자 대화의 `dialogue.background`·`place`도 새 장소로 바꿈.
- `season_factory.dart packs`로 팩 매니페스트를 다시 만듦 (안 하면 새 그림이 안 떠서 시즌 테스트 15개 실패). 팩 `season_06_tokyo va7f28e8ba8650070`: 125장 84,304,460 bytes, 업로드 전.
- `flutter analyze` 통과, `generated_seasons_test.dart` 257 통과.
