# 이영주 — DB관리 · BE 개발가이드

> 기준: 2026-12-08, 세 레포 이슈 Assignee·develop 코드(Flyway V1~V9), 07 6·7장, CONTRIBUTING 5·8장. 공통 내용은 [03 환경](../03_공통_클론_개발환경.md)·[04 Claude](../04_Claude_스킬_에이전트_사용안내.md)·[05 협업](../05_공통_협업_개발절차.md)·[08 파일 소유](../08_구현_파일_소유_충돌방지.md)를 본다. 지금 단계는 [00](../00_현재_개발현황.md).
> 착수 때(2026-11-24)의 추천 담당·첫 개발 순서·P0 착수 체크리스트는 [착수 기록 요약](../../../records/STARTER_착수기록_요약.md)과 Git 이력에 있다.

## 1. 내 역할과 책임

| 구분 | 내용 |
|---|---|
| 운영 역할 (확정 D-14) | **DB관리**(이재성과 공동) — 07 ERD·Flyway 마이그레이션·시연 시드의 주인(docs CODEOWNERS `07`), 마이그레이션·시드 PR 승인, Entity ↔ 마이그레이션 일치 검토. 승인 권한은 두 사람 공동이고 기능 개발 배정과 섞지 않는다 |
| 개발한 영역 | BE `domain/customer`(검색·등록·상세·수정·마스킹·비활성화·삭제·보관 기간), `domain/item`(항목·기준표), `domain/maintenance`(방문 기록·외부·거절·점검·정비 기록 수정·이력), `screen/lifecycle`(F-CUS-10·11), Flyway V2~V4, 시연 시드, P2-B4 S6 정지 차단·P2-B5 동의 이력 |
| 함께 일하는 사람 | 이재성(DB 공동, FE Mock 값 검수), 최은정(S-05~S-08 FE·도메인), 김예린(reservation이 customer `api`를 씀), 김동윤(cycle·visit이 정비 기록을 씀) |

## 2. 내가 만든 것 (닫힌 이슈 기준)

| 레포 | 이슈 | 내용 |
|---|---|---|
| backend | #21·#43·#34·#154·#155 | 고객·차량 검색·등록, 고객 상세(07), 수정·마스킹, 비활성화·삭제, 보관 기간 경과 |
| backend | #22·#139 | 항목 목록(13)·항목 기준표 |
| backend | #23·#42·#32·#39 | 방문 기록 조회·저장(11·12), 외부·거절·점검 결과, 정비 기록 수정·이력 |
| backend | #31·#134·#153 | Flyway V2·V3·V4 |
| backend | #94·#164 | 시연 시드 |
| backend | #209·#210 | P2-B4 S6 정지 차단, P2-B5 동의 이력(66) |
| frontend | #199·#200 | P2-B4 S6·B5 화면 |

지금 나에게 Assignee로 열린 이슈는 없다. 리뷰를 기다리는 것: **chagok-backend#306**(조회 인덱스 V10·사업자등록번호 DB 보장 V11·겹친 인덱스 삭제 V12, L3, 짝 문서 chagok-docs#390) — DB관리 + PM 승인 전에는 머지하지 않는다.

## 3. 지금(M4 동결 전후) 할 일

1. **chagok-backend#306 리뷰**: 빈 DB 새 설치 + 같은 DB 재실행(Flyway validate → up to date), 인덱스·제약이 07(chagok-docs#390)과 글자까지 같은지, 기존 데이터에 V11 제약이 걸리는 행이 없는지(시드·로컬 데이터), 되돌리기 방법. 이재성과 공동 승인.
2. **시연 시드**: M5(2026-12-09 15:00 KST) 시연 DB 준비. 시드는 Flyway에 넣지 않고 따로 실행한다(DB관리 승인). 바뀐 마이그레이션이 있으면 시드 기대값(07 7.5)을 다시 대조.
3. **동결 뒤 새 마이그레이션**: 버그 수정에 꼭 필요할 때만, PM 확인 뒤. 번호는 열린 PR(V10~V12)과 겹치지 않게.

## 4. DB관리 업무 (상시)

- 모든 마이그레이션·시드 PR의 리뷰어(L3, 작성자가 아닌 사람의 리뷰가 머지 전 필수). 머지된 V 파일 수정·`flyway repair`·`flyway_schema_history` 직접 수정 요청은 거절한다.
- 다른 BE의 Entity PR에서 마이그레이션과의 일치(컬럼·타입·제약·`shop_id`)를 확인한다. Entity validate가 CI `dbTest`에서 돈다.
- 07이 바뀌어야 하면 CONTRIBUTING 7장 순서(결정 → docs PR + 13 changelog → 코드 PR). 07 6장 마이그레이션 표에 V6·V7이 빠져 있는 것은 docs에서 보완 중이다(10 5장에는 V5~V9가 있다).
- 지금 develop의 마이그레이션: V1 init, V2~V4, `V5__p1_reservation_canceled_at`, `V6__p2_message_template`, `V7__p2_customer_consent_history`, `V8__p2_expansion_schema`, `V9__p2_reservation_slot_count`(D-21 개정).

## 5. 구현 정책·주의 (내 영역)

- DB 오류(제약 위반)는 500으로 떨어진다(08 0.3) → 서버 검증이 먼저 막아야 한다.
- 다른 도메인은 `api/`로만 부른다. `CustomerReader`·`ItemReader`·`MaintenanceReader`는 다른 사람이 쓰는 계약이므로 **메서드를 더하기만** 한다.
- 격리: 다른 정비소 id → 404, 목록에 섞이지 않음. shopId는 토큰에서만. 격리 조건이 있는 변경은 L3.
- 개인정보: 마스킹·익명화·보관 기간 규칙은 05·07 그대로. 로그에 연락처·이름을 남기지 않는다.
- 동의 이력(P2-B5): 승인 범위(00 3.5) 안에서만. 자동 연락 없음(「그대로 지키는 원칙」).

## 6. 테스트·검증

| 영역 | 테스트 |
|---|---|
| customer | X1·X2·X7·X8·X17, 주행거리·연식 경계, 차종 누락 400, 쪽 상한, `dueCount`·`soonCount`, 비활성화·삭제 |
| item·maintenance | X5·X7·X11, 미래 날짜·중복 항목 400, 트랜잭션 롤백, 수정 이력 |
| 마이그레이션·시드 | 빈 DB 새 설치 + 재실행(up to date), 시드 기대값(07 7.5), V(n) 정합성 테스트 |

명령: `./gradlew build` + **빈 테스트 DB** `dbTest`. 공용 DB는 없다. 개발·시연 DB에서 `dbTest`를 돌리지 않는다.

## 7. AI 사용

- **필수 DB 검증은 그대로(L3)**: 위 6장의 마이그레이션·시드 검증은 AI에게 생략시키지 않는다.
- **DB 테스트 결과 재사용 조건**: 같은 커밋이고 그사이 `db/migration`·`db/seed`·Entity·Repository가 바뀌지 않았을 때만 앞선 `dbTest`·CI 결과를 근거로 쓴다. 하나라도 바뀌면 그 영향 범위를 다시 돌린다.
- **DB 보호**: AI에게 DB 실행·변경을 맡기지 않는다. 개발·시연·공용 DB를 직접 바꾸지 않는다.
- 시드는 `chagok-seed-data` 스킬·`chagok-seed-builder` 에이전트(시드 파일만 씀). Context7·RTK는 선택 — Flyway·Spring Data 버전 차이가 불확실할 때만 Context7(레포 `build.gradle` 버전 우선), 테스트 실패 판정은 원래 출력으로.

```text
chagok-backend#306의 마이그레이션 V10~V12가 어떤 테이블·Entity·테스트에 닿는지 영향 범위만 조회하고, chagok-docs#390의 07 변경과 글자까지 대조해 줘. DB는 실행하지 마.
```
```text
chagok-seed-builder 에이전트로 시연 시드를 07 시드표와 대조해 줘. 바뀐 마이그레이션 V<번호> 기준으로만.
```

## 8. 체크리스트

- [ ] 개발 DB `chagok`, 빈 테스트 DB `chagok_test`, 시연 DB `chagok_demo` 분리
- [ ] chagok-backend#306 리뷰(새 설치·재실행·07 대조·되돌리기) — 이재성과 공동
- [ ] M5 시연 DB 시드 준비·기대값 확인
- [ ] 동결 뒤 마이그레이션 요청은 PM 확인 여부부터
