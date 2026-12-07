# 시즌 8 시드니 — 제작 보고 (2026-12-07)

"The Rainbow Heart" (EVERY TRICK HAS A SECRET). 기획 → 그림 → 측정 → 레벨 → 생성 → 테스트까지 한 세션에서 진행. 시즌 공통 규칙 7개(PLAYBOOK "Standing rules") 적용.

## 그림

| 항목 | 수 |
|---|---|
| 게임에 들어간 그림 | 148장 (장소 20, 장면·보기 그림, 물건·문서, 인물 20, 표지·지도·오프닝 3) |
| 증거 카드 그림 | 48장 모두 카드마다 전용 그림 (규칙 6) |
| 대화용 인물 컷아웃 (`characters/talk/`) | 20장 (`tool/asset_cutout/talk_cutout.swift`) |
| 오려낸 찾기 물건 | 9장 (`tool/asset_cutout/cutout.dart`, `-q 90 -alpha_q 100`; 원본은 `asset_work/s8_sydney/superseded/by_hand/`) |
| 다시 만든 그림 | 6회 (아래) |
| API 호출 | 154회 |
| 비용 | factory 집계 $8.17, 예산 $11.52 (남은 $3.35) |

예산은 대표 결정(2026-12-07)으로 "상한선, 묶음마다 확인" 방식: `season_factory.dart`가 시작 전에 전체 보수적 비용($19.48)이 아니라 다음 묶음의 보수적 비용만 확인하도록 바꿈.

다시 만든 그림과 이유:
- `c07_find_hat`: 양피지 배경 → 순백 배경 문구 강화.
- `c11_lockers_search` ×2: 한 줄 9칸(글은 10칸) → 비스듬한 시점(컷아웃이 안 맞음) → 정면 10칸×2줄. 글도 칸 수에 기대지 않게("Two rows of lockers. The numbers have worn off.") 고침.
- `c07_find_seeds` ×3: 양피지+투명 비닐(오려내기 불가) → 흰 깃털이 배경과 함께 지워짐 → 초록 배경 지시 무시 → 깃털에 진한 윤곽선을 넣어 해결.

## 측정

지도 랜드마크 9곳, 둘러보기 7, 흔적 2, 돋보기 5, 기록 2, 수색 3, 비교 1 (`measuredOn` = 게임 파일 sha256). 4번 사건 흔적 그림에 "새에게 먹이 주지 마세요" 표지판은 그려지지 않아 그 지점을 뺌(같은 말은 1번 미션 테스 대화에 있음).

## 코드 등록 (손으로)

`SeasonIds.sydney`, `SeasonPack.sydney`, `Season._words` 8 'EIGHT'. 시즌 목록 테스트 11개에 시드니 추가, `icon_upgrade_test` 386개(그림 235), `world_archive_test` 가짜 시즌을 s9로.

## 고친 것 (테스트에서 발견)

- 10·11번 사건 대화: 수첩 전체(약 40장)에서 고르던 증거를 카드 2~3장(`offered`)으로 — 아이가 긴 목록을 뒤지지 않게.
- 2번 사건 흔적 순서: 깃털을 먼저(가장 작은 폰에서 글 띠가 깃털을 가림).
- `test/mission_play.dart` `tapDeduction`: 화면 밖 흔적은 아이처럼 그림을 끌어 와서 누름.

## 확인 안 한 것

실기기 플레이, 오려낸 사물함이 장면 사물함 위에 정확히 얹힌 모습(`squash` 0.68~0.81), 320pt 폰에서 흔적 그림 영역이 좁은 점(엔진 공통).

## 백업

`~/world_mystery_backups/s8_sydney_asset_work_2026-12-07/` (360개 파일, sha256 일치).

## 레벨·테스트 (2026-12-07)

- Junior·Master 2,400여 줄 작성: Junior 문장 최대 15단어, Master 최대 22단어(스크립트로 전부 셈, 초과 0). 시즌 단어장 단어가 화면에 나오면 그 레벨 단어장에도 넣음(513개 추가).
- 학습 표현 19개 미션을 세 레벨 화면에 실제로 있는 구절로 교체(`difficulty_content_test` 36).
- 샌드박스 테스트 시즌 `s8_timeline`(ep id `s8_ep01/02`)이 시드니 id와 겹쳐 `s88_timeline`으로 옮김.
- `flutter analyze` 문제 없음. 시즌 테스트 409 통과. 전체 `flutter test` 통과 4,566 / 건너뜀 7 / 실패 0.
- 팩 `season_08_sydney` v`9e7ec7ee6c08f63b`: 168개(그림 148 + 대화 컷아웃 20), 약 137 MB, `build/season_packs/`에 준비, 업로드 안 함.

## 대표 플레이 피드백 반영 (2026-12-07)

- 돋보기 미션 5개(1-2, 3-1, 6-1, 9-2, 11-1) 정답 카드에 확대 그림(`labelPicture`): 1-2 날개 태그 "18" 새로 1장($0.06), 나머지 4개는 기존 증거 그림(유리 구슬, 순찰 일지, 새 인형, 사물함) 재사용.
- 입력 빈칸을 답 길이에 맞춤: EIGHTEEN 8칸, BUBBLES 7칸, IN 2칸. 시즌 8부터 `blank_length` 검사(ERROR).
- 팩 다시 준비: v`3d6bc59e47ef4023`, 169개, 약 138 MB, 업로드 안 함.
