# 시즌 7 카이로 — 제작 보고 (2026-12-06)

"The Sun Queen's Scarab" (NO CURSE, ONLY CLUES). 기획 → 그림 → 측정 → 레벨 → 생성 → 테스트까지 한 세션에서 진행.

## 그림

| 항목 | 수 |
|---|---|
| 게임에 들어간 그림 | 142장 (장소 18, 장면 31, 물건·문서 74, 인물 17, 표지·지도·오프닝 3) |
| 대화용 인물 컷아웃 (`characters/talk/`) | 17장 (`tool/asset_cutout/talk_cutout.swift`) |
| 오려낸 찾기 물건 | 15장 (흰 배경 → `tool/asset_cutout/cutout.dart`, `-q 90 -alpha_q 100`; 원본은 `asset_work/.../superseded/by_hand/`) |
| 다시 만든 그림 | 13회 (아래) |
| API 호출 | 약 156회 |
| 비용 | factory 집계 $8.69 (usage 기준 $7.92), 예산 $15.20 (남은 $6.51) |

다시 만든 그림과 이유:
- `c01_tray_monday` ×2, `c01_tray_tuesday` ×2: 흠집이 가운데 다리 → 양쪽 앞다리 → 앞 왼쪽 다리 하나로.
- `c09_rex_ticket`: 윗부분 야자잎 장식이 게임이 쓰는 글자와 겹침 → 장식 없는 표.
- `c10_find_hat` ×2, `c10_find_sunglasses` ×2: 끈 사이 흰 삼각형, 양피지 배경 → 순백 배경 문구로.
- `ev_scarab_balance`: 가벼운 복제품 쪽이 내려감 → 무거운 진짜 쪽이 아래로.
- `ev_cat_note_red_dot`: 갈대(E)가 꼰 밧줄(H)로 그려짐.
- `ev_backstage_trail` ×2: 조명 스탠드, 스핑크스(참고 그림 영향) → 참고 그림 빼고 모래 위 흔적.

WebP 설정 (`pipeline_state.json` optimized): 장면 `-q 88~95 -sharp_yuv`, 문서 `-near_lossless 60`, 퍼즐 물건 lossless, 오려낸 물건 `-q 90 -alpha_q 100`.

## 앱 크기·팩

- 앱 번들에 늘어난 것: 표지 1장 (`season_07_cairo/cover/`, 1.1 MB).
- 시즌 팩 `season_07_cairo` v`ce17201e693799d8`: 159개 파일, 약 121 MB, `build/season_packs/`에 준비. **업로드 안 함** (대표 승인 필요).
- 다음 앱 업데이트에 `lib/data/generated/s7_cairo`, `lib/core/assets/season_pack_manifests.g.dart`가 들어가야 함.

## 측정

지도 랜드마크 10곳, 둘러보기 4, 수색 5, 흔적 3, 돋보기 4, 비교 2, 기록 1의 터치 위치를 격자 그림에서 읽어 기록 (`measuredOn` = 게임 파일 sha256). 12 무대 뒤 그림은 상자가 위 6·아래 9 + 1번이라 글을 "sixteen crates"로 맞춤. 헷갈릴 만한 곳 3곳(밴의 밀짚모자, 작업실 벽 거푸집, 가게 그림카드 진열대)에 안내 문구 추가.

## 코드 등록 (손으로)

`SeasonIds.cairo`, `SeasonPack.cairo`, `Season._words` 7 = 'SEVEN'. 시즌 목록을 적어 둔 테스트 11개에 카이로 추가, `operator_access_test`는 목록이 길어져 `ensureVisible` 추가.

## 테스트

- `flutter analyze`, `test/generated_seasons_test.dart`: 통과 (315개, factory).
- 전체 `flutter test`: 통과 4,437 / 건너뜀 7 / 실패 1. `flutter analyze`: 문제 없음.
- 남은 실패 1개는 카이로와 무관: `single_detective_test` (HttpClient, 커밋 6c732c5 업데이트 팝업).
- 학습 표현 12개(10개 미션)를 세 레벨 화면 문장에 실제로 있는 구절로 바꿈 (`difficulty_content_test` 36).

## 확인 안 한 것

실기기 플레이, 오려낸 물건이 장면 위에 얹힌 모습, 기차표 글자 배치(표 비율이 레이아웃보다 약 13% 넓음).

## 백업

`~/world_mystery_backups/s7_cairo_asset_work_2026-12-06/` (sha256 일치 확인).

## 레벨 검수 (2026-12-06, 추가)

Junior·Master를 도쿄 기준(Junior ≤15단어, Master ≤22단어, Rookie ≤10단어)으로 다시 검수.
- 기준 초과: Junior 28 → 0, Master 11 → 0, Rookie 그림 설명·엔딩 10 → 0 (따옴표로 묶인 두 문장을 하나로 센 경우 제외).
- 레벨에 안 맞는 단어 약 140곳 교체 (shall, whom, taciturn, scrutinise, "under cover of darkness" 등), 단어장은 실제 쓰는 단어만 남기고 약 50개 추가.
- 레벨 흐름: 새 사실 추가·지시 대상 불명·추론 단계 추가 4곳 수정.
- 재생성 후 시즌 테스트 315개, difficulty_content·icon_upgrade·onboarding_personal 통과.
