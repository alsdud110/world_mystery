# World Mystery — 출시·인앱결제 현황 (인수인계)

> 최종 갱신: 2026-12-20 · 기준 커밋: `8c3cb44` (main)
> 다른 PC나 새 세션은 이 파일부터 읽는다. 코드와 이 문서가 다르면 코드가 기준이다.
> 개인정보(주민번호, 계좌번호, 사업자등록번호, 연락처)는 이 문서에 적지 않는다.

---

## 1. 한눈에 보기

| 항목 | 상태 |
|---|---|
| Android 프로덕션 | **1.0.5+8 출시됨** (태그 `android/v1.0.5+8`) |
| iOS App Store | **1.0.5+8 출시됨** (태그 `ios/v1.0.5+8`) |
| 다음 빌드 | **1.0.6+9** = 시즌 9·10 + 인앱결제. Play **검토 중** (2026-12-18 업로드), iOS 아직 미제출 |
| 시즌 팩 (R2) | 시즌 9 베이징·시즌 10 리우 **업로드 완료**, 공개 주소에서 받아지는 것 확인 |
| Play 인앱 상품 | `season_09`·`season_10` **활성** |
| Apple 인앱 상품 | **미등록**. 유료 앱 계약이 아직 활성 아님 |
| `app_version.json` | `latestBuild: 8`. 양쪽 스토어에 build 9가 출시된 뒤 9로 올린다 |

---

## 2. 인앱결제 설계 (확정)

- 시즌 1~8은 무료다. **시즌 9부터 시즌마다 3,900원**, 각각 따로 사는 비소모성 상품이다.
- 상품 ID는 `season_%02d` 형식이다 (`season_09`, `season_10`, ...).
  - Play에서는 구매 옵션 ID가 `buy`다.
- **서버가 없다.** 구매는 앱 안에서만 확인한다 (대표 승인 사항).
  - 환불해도 앱에는 반영되지 않는다.
  - 팩은 R2 공개 버킷이라 URL만 알면 받을 수 있다. 이것도 감수하기로 했다.
- 코드 위치:
  - `lib/features/game/season_purchases.dart`
    - `firstPaidSeason = 9`
    - `SeasonPurchases`의 buy / restore
    - SharedPreferences 키 `season_purchases_v1`
  - `lib/features/season/season_pack_gate.dart`
    - `SeasonPackGate.ensure`: 시즌에 들어갈 때 구매 → 팩 다운로드 순서로 처리한다.
    - `SeasonPurchaseDialog`
  - 테스트: `test/season_purchase_test.dart` (2026-12-18 실행, 8개 통과)
- 패키지: `in_app_purchase` ^3.3.2 (Android Billing 9.1.0)
- 보호자 확인(Parent Gate)은 구매에 **연결하지 않는다.** 키즈 카테고리가 아니다 (대표 결정).

---

## 3. 시즌 팩 (R2)

| 시즌 | 팩 버전 | 파일 수 | 크기 |
|---|---|---|---|
| 9 베이징 (`season_09_beijing`) | `010e95d5d3a53b98` | 165개 (그림 164 + 매니페스트) | 약 152 MB |
| 10 리우 (`season_10_rio`) | `273bf68b74d7be62` | 183개 (그림 182 + 매니페스트) | 약 139 MB |

- 앱이 받는 버전은 `lib/core/assets/season_pack_manifests.g.dart`에 들어 있다. 1.0.6+9에 실린 버전과 R2에 올라간 버전이 같다.
- 업로드 명령은 `dart run tool/season_factory/season_factory.dart upload <seasonDir> --approved` (대표 승인 필요).
  - 미리 `wrangler login`이 되어 있어야 한다. 토큰이 만료되면 exit 70이 난다.
- 업로드 기록은 각 시즌의 `planning/factory.json` `deploy`에 남는다 (`status: deployed`).
- 주의: 릴리스 빌드(AAB)를 만들면 `build/season_packs/` 스테이징 폴더가 지워진다. 업로드 전에 `packs`를 다시 돌릴 것.

---

## 4. 스토어·법무 준비 상태

### 사업자
- 개인사업자 등록 완료 (2026-12-18).
  - 상호: 밍스튜디오
  - 업종: 722000 응용 소프트웨어 개발 및 공급업
  - 과세 유형: **일반과세**. 722000은 간이과세에서 제외되는 업종이다.
- 부가세는 1년에 두 번 신고한다. 앱스토어 수익은 영세율일 가능성이 높다. 세무사 확인을 권장한다.

### Google Play
- [x] 결제 프로필 있음, 수익 받을 은행 계좌 추가함
- [x] 은행 계좌 소액 입금 확인 완료 (2026-12-20)
- [x] 계정 그룹 생성
- [x] 15% 수수료 프로그램 등록 완료 (2026-12-20, 계정 그룹 질문 2개 "아니요" 후 약관 수락)
- [x] 1.0.6+9 업로드, 검토 중
- [x] 일회성 상품 `season_09`·`season_10` 생성·활성 (₩3,900, 174개 국가 자동 환산)

### Apple
- [x] 법인 정보 업데이트
- [x] 은행 계좌 추가 (처리 중)
- [x] W-8BEN 제출 (조약 14(1), 10%)
- [x] 대한민국 세금 양식 제출 (사업자등록증 PDF 첨부, 대기 중)
- [ ] **U.S. Certificate of Foreign Status of Beneficial Owner** 미제출 (Title "Owner" 입력됨, 선언 체크 후 제출)
- [ ] **주소 변경**: Apple에는 아직 옛 주소가 남아 있다. 2026-12-18 developer.apple.com/account/update-membership로 변경 요청했다. 반영되면 W-8BEN을 새 주소로 다시 제출한다.
- [ ] 유료 앱 계약 **활성화 대기** (현재 "사용자 정보 대기 중")
- [ ] ASC에 비소모성 상품 `season_09`·`season_10` 등록. 첫 인앱 상품은 **새 앱 버전(1.0.6)과 함께 제출**해야 한다.
- [ ] Sandbox 구매 테스트

---

## 5. 남은 일 (순서대로)

1. Play 1.0.6+9 승인을 기다린다.
   - 반려되면 사유를 확인한다. 아래 6번의 "심사관 접근" 위험이 가장 의심된다.
2. Play 승인 후 실기기 테스트: 시즌 9 구매 → 팩 다운로드 → 플레이 → 앱 재설치 후 복원.
   - 테스트 계정으로 한다 (라이선스 테스터).
3. Apple: Certificate 제출 → 주소 반영 → W-8BEN 다시 제출 → 계약 활성화 → ASC 상품 등록 → iOS 1.0.6+9 빌드·제출 → Sandbox 테스트.
4. 양쪽 스토어에서 build 9가 출시되면 `content_pipeline/app_version.json`의 `latestBuild`를 9로 바꾸고 R2에 올린다 (대표 승인 필요).
5. ~~Play 15% 약관 동의, 은행 소액 입금 확인~~ 완료 (2026-12-20).

---

## 6. 알려진 위험·미확인

- **심사관 접근**: 구매 화면은 시즌 8을 완료해야만 나온다. `SeasonPackGate.ensure`는 들어갈 수 없는 시즌이면 일찍 반환한다.
  - 그래서 심사관이 결제 화면에 도달하지 못할 수 있다.
  - 대표 결정 대기:
    - (a) 심사 메모로 안내한다.
    - (b) 시즌 8 조건 없이도 구매 화면을 보여준다.
  - 현재 권장은 "반려되면 그때 대응"이다.
- **Game Master `jumpToCase`** (`lib/features/game_master/playtest_tools.dart`)가 `openSeason`을 직접 불러 구매를 건너뛸 수 있다. 릴리스 빌드에서 Game Master에 들어갈 수 있는지는 **확인 못 했다.**
- 서버 검증이 없어서 환불·조작에 취약하다. 앞서 적은 대로 감수하기로 했다.
- 실기기에서는 아직 결제를 하나도 해 보지 않았다.

---

## 7. 작업 규칙 (대표 지시)

- 커밋, 푸시, 스토어 제출, 비밀키 변경은 **대표가 시킬 때만** 한다. 푸시는 `git push origin HEAD:main`.
- 테스트를 안 돌렸으면 통과했다고 말하지 않는다.
- 답변은 한국어로 한다. 보고 형식은 `## [world_mystery] 요약 — 완료/일부 완료/막힘`, 그다음 한 일 / 검증 / 대표 결정 필요.
- 스토어 콘솔 작업은 대표가 직접 하거나, Claude in Chrome으로 대신 입력한다. 활성화·제출·약관 동의는 대표 확인 후에만 한다.

---

## 8. 최근 이력

- `5697df9`: Android 릴리스 빌드가 실행 직후 멈추던 문제를 고쳤다. R8 full mode가 shared_preferences_android 2.5.0의 메서드를 지워서 생긴 문제라 2.5.5로 올렸다. 1.0.5+8.
- `93903f6`: `app_version.json` latestBuild를 8로 올렸다.
- `3c7a46c` / `e4818a2`: 시즌 9 베이징·시즌 10 리우를 기획·제작했다. 시즌 9부터 인앱결제.
- `2327da4`: 베이징·리우 팩을 R2에 업로드했다.
- `8c3cb44`: 1.0.6+9.
