# 10 요구사항·DB·API 연결표

> 기능 ID ↔ 요구사항 ↔ 테이블 ↔ API ↔ 화면 ↔ 테스트

상태: 작성됨 (2026-11-22 · 최은정(eunjung01230)), 2026-11-23 D-51~D-59 반영, 2026-11-23 D-60~D-63 반영(chagok-docs#65), 2026-11-27 구현 대조 반영(chagok-docs#195), 2026-12-08 P1-보완·승인된 P2·V5~V9 반영(chagok-docs#195, develop 코드 대조)
근거: 03(REQ), 04(F·T·R·H·K·L), 07(테이블·V1 검증), 08(API·X), 09(S·M), M1 결정 A~D(4장), 결정 D-51~D-63, 00 3.4·3.5(P1-보완·승인된 P2), chagok-backend develop의 마이그레이션 V5~V9·Controller 매핑
ID가 바뀌면 원본 문서를 먼저 고치고 이 표를 맞춘다. 이 표와 원본이 다르면 원본이 맞다.

---

## 1. 기능 기준 연결

| 기능 ID | 단계 | 요구사항 | 테이블 (읽기 / 쓰기) | API | 화면 | 테스트 |
|---|---|---|---|---|---|---|
| F-AUTH-01 | P0-핵심 | REQ-01 | staff, shop / — | 01, 03 | S-01 | X10, X18, E1~E5, L5 |
| F-AUTH-02 | P0-핵심 | REQ-40 | platform_admin / — | 02 | (S-01) | X9 |
| F-HOME-01 | P0-핵심 | REQ-02 | reservation, vehicle, customer, maintenance_record, service_item / — | 04 | S-02 | X7, 07 7.5 기대값 |
| F-CUS-01 | P0-핵심 | REQ-03 | customer, vehicle / — | 05 | S-05, M-01, M-02 | X7 |
| F-CUS-02 | P0-핵심 | REQ-04 | — / customer, vehicle | 06 | M-01 | |
| F-CUS-03 | P0-핵심 | REQ-05 | customer / vehicle | 08 | S-06 | X1, X17 |
| F-CUS-04 | P0-핵심 | REQ-06 | customer, vehicle, maintenance_record, service_item / — | 07 | S-06 | X1 |
| F-CUS-05 | P0-핵심 | REQ-07 | vehicle, customer, maintenance_record, service_item, staff / — | 09, 10, 11 | S-07 | X2 |
| F-MNT-01 | P0-핵심 | REQ-09 | vehicle, service_item, staff(담당 검증, P0-나머지) / maintenance_record, vehicle(연식·최근 주행거리) | 12, 13, 36 (36은 P0-나머지) | S-08 | X5, X7(13), X11, T12, X13 |
| F-VIS-01 | P0-핵심 | REQ-08 | vehicle, maintenance_record, service_item / — | 10 | S-08 | X6, T8~T11 |
| F-CYC-01 | P0-핵심 | REQ-07·08·10 | maintenance_record, service_item / — | 04, 10, 14, 17 | — | T1~T13 |
| F-TGT-01 | P0-핵심 | REQ-10·11 | customer, vehicle, maintenance_record, service_item, reservation / — | 14 | S-04 | X7 |
| F-RSV-01 | P0-핵심 | REQ-11·12 | vehicle, service_item, staff(담당 후보·검증, P0-나머지), reservation(유효 예약·담당 중복 확인) / reservation(`assignee_staff_id`), reservation_item | 16, 13, 36 (36은 P0-나머지) | M-02 | X4, X11, R1~R4, R15~R20 (P0-나머지), X13 |
| F-RSV-02 | P0-핵심 | REQ-13 | reservation, reservation_item, service_item, vehicle, customer, staff(담당 이름·색, P0-나머지) / — | 15 | S-02 | X7 |
| F-RSV-03 | P0-핵심 | REQ-14 | reservation, reservation_item, customer, vehicle, maintenance_record, service_item, staff / — | 17 | S-02 | X3 |
| F-RSV-04 | P0-핵심 | REQ-15 | reservation / reservation (version) | 18 | S-02 패널 | R5, R10, R12, R13, X12 |
| F-MNT-02 | P0-나머지 | REQ-16 | vehicle, service_item / maintenance_record | 12 | S-08 | T13, X11 |
| F-MNT-03 | P0-나머지 | REQ-17 | vehicle, service_item / maintenance_record(inspect_result, V2) | 12 | S-08 | T15 |
| F-MNT-04 | P0-나머지 | REQ-27 | maintenance_record, maintenance_record_revision, service_item, staff / maintenance_record (version, V2), maintenance_record_revision (V2), vehicle(최근 주행거리) | 37, 38, 36 | S-07, M-03 | H1~H11, X14 |
| F-CYC-02 | P0-나머지 | REQ-17 | maintenance_record / — | 10, 14, 17 | S-02, S-04, S-07, S-08 | T14, T15 |
| F-RSV-05 | P0-나머지 | REQ-18 | reservation, staff(담당 색) / — | 15, 42 | S-02 | |
| F-RSV-06 | P0-핵심 | REQ-19 | reservation, service_item, staff(재배정·담당 중복, P0-나머지) / reservation, reservation_item, reservation_revision(ASSIGNEE, V2) (version) | 19, 36, 41 (재배정·36·41은 P0-나머지) | M-02 | R7~R9, R11, R14, R18, R20, R24, X11~X13 |
| F-RSV-07 | P0-나머지 | REQ-19 | reservation / reservation (version) | 20 | S-02 패널 | R10, R12, R13, X12 |
| F-RSV-08 | P0-나머지 | REQ-19 | reservation / reservation(NO_SHOW, V2) | 21 | S-02 패널 | R6, R10, R12, R13, X12 |
| F-RSV-09 | P0-나머지 | REQ-28 | reservation, vehicle / reservation(IN_PROGRESS, V2) (version), vehicle(연식·최근 주행거리) | 39 | S-02 패널 | R21~R23, R10, R12, R13, X14 |
| F-RSV-10 | P0-나머지 | REQ-29 | reservation / reservation (version), reservation_revision(STATUS·MEMO, V2) | 40, 41 | S-02 패널 | R25~R29, X14 |
| F-CUS-06 | P0-나머지 | REQ-20 | customer, vehicle / customer, vehicle (version, V2) | 22, 23 | S-06, S-07 | X12 |
| F-CUS-07 | P0-나머지 | (NFR) | customer / — | 04, 05, 14, 15 | S-02, S-04, S-05 | |
| F-CYC-03 | P1 | REQ-21 | maintenance_record / — | 07, 10, 14, 17 | — | T16~T22 |
| F-CUS-08 | P1 | REQ-22 | (10의 응답) | 10 | S-07 | |
| F-CUS-09 | P1 | REQ-35 | customer, vehicle, maintenance_record, service_item, reservation / — | 05, 07 | S-05, S-06 | |
| F-CUS-10 | P1 | REQ-33 | customer, vehicle, reservation, maintenance_record, contact_log / customer(status, V4), vehicle(active, V4) | 43~47 (05 `includeInactive`) | S-06, S-07 | K1~K5, K8, K9, K11~K18, X15 |
| F-CUS-11 | P1 | REQ-34 | customer, vehicle, reservation, maintenance_record / customer(status·anonymized_at, V4) | 48, 49 | S-09 | K6~K9, K20, X15 |
| F-CON-01 | P1 | REQ-23 | customer, vehicle, maintenance_record, shop / — | 28 | S-04 | N1, N2, X15 |
| F-CON-02 | P1 | REQ-24 | customer / contact_log (P1 추가) | 29, 14(`contactedAt`) | S-04 | N3~N9, X15 |
| F-NTF-01 | P1 | REQ-32 | — (브라우저 저장) | — | S-09 | |
| F-ADM-01 | P1 | REQ-41 | staff(아이디 중복) / shop, staff, service_item | 31, 32 | S-10 | L1~L4, X18 |
| F-ADM-02 | P1 | REQ-42 | — / shop, staff | 33, 34, 35 | S-10 | L4, L15, X18 |
| F-AUTH-03 | P1 | REQ-26 | staff / staff(password_change_required) | 03, 24 | S-01 | L4~L8, L12, L16, X20 |
| F-AUTH-04 | P1 | REQ-37 | staff, terms_agreement(07 4.4, V3) / terms_agreement | 03, 52 | S-01 | L9~L12, X21 |
| F-STF-01 | P1 | REQ-30·36·38 | reservation, staff / staff(active V3, password_change_required) | 25, 26, 50, 51 | S-09 | K10, K19, L1~L4, L13, L14, X15, X16, X19 |
| F-ITEM-01 | P1 | REQ-31 | — / service_item | 13, 27 | S-09 | |
| F-STAT-01 | P1 | REQ-25 | customer, maintenance_record / — | 30 | S-02 | |

X16(서비스 관리자 토큰으로 36~52 → 403)은 36~52를 쓰는 모든 기능(F-RSV-01·06·09·10, F-MNT-01(36)·04, F-CUS-10·11, F-STF-01, F-AUTH-04)에 해당한다. F-AUTH-03의 API(03·24)는 X16 범위 밖이고 X9와 같은 공통 규칙(서비스 관리자 토큰 → 정비소 API 403)을 따른다. X18(사장·정비사 토큰으로 `/api/admin/**` → 403)은 F-AUTH-02·F-ADM-01·02에 해당한다. X19~X21(P1 계정 상태 확인, 08 0.6)은 모든 정비소 API의 공통 조건이다. R15~R20·X13은 P0-나머지부터 검증한다(P0-핵심은 등록자가 담당으로 자동 지정).

### 1.1 P1-보완 · 승인된 P2 연결

00 3.4·3.5의 항목이다. 상태(구현됨·미구현·만들지 않음)는 00 3.4·3.5가 원본이다. P2 기능 자체의 기능 ID·REQ 번호는 아직 없다(❓, 03 1.4) — 00의 식별자로 적는다. 화면 ID가 없는 항목은 09 화면이 정해지면 채운다.

| 식별자 (00) | 관련 기능 ID | 테이블 (읽기 / 쓰기) | API | 화면 | 테스트 |
|---|---|---|---|---|---|
| F-CUS-05 보완 (D-99) | F-CUS-05 | maintenance_record, service_item, staff / — | 11(`itemId`·`from`·`to`), 55 | S-07, S-11 | X14(55), X16 |
| F-ITEM-01 보완 (D-100) | F-ITEM-01 | service_item / service_item | 56 | S-09 | X16 |
| F-STAT-01 보완 (D-96) | F-STAT-01 | reservation, contact_log, maintenance_record, customer, vehicle, staff, service_item / — | 57, 58 | S-13, S-12 | X16 |
| F-ADM-01 보완 | F-ADM-01 | — (외부 공공데이터) / — | 59, 60 | S-10 | X18 |
| F-CUS-02·03·06 보완 | F-CUS-02·03·06 | vehicle / — | 61 | M-01, S-06, S-07 | X22, X16 |
| F-RSV-07·10 보완 | F-RSV-07·10 | reservation / reservation(`canceled_at`, V5) | 20, 40 | S-02 패널 | — |
| P2-A2 | F-CON-01 | shop, message_template / message_template (V6) | 62~65, 28(본문) | ❓ | 403(정비사·서비스 관리자) — 08 8.15 |
| P2-B2a | F-RSV-03·08, F-CUS-04 | reservation(NO_SHOW) / — | 07·17 `noShowCount` | S-02 패널, S-06 | — |
| P2-B2b | F-RSV-05·06 | (19와 같음) | 19 | S-02 주 보기 | (19의 R) |
| P2-B4 S6 | F-ADM-02 | shop / — | 0.6(모든 정비소 API) | — | L15 |
| P2-B4 S2 | — | — / (서버 감사 로그, 테이블 아님 — 05 2.2) | — | — | — |
| P2-B5 | F-CUS-02·06·11 | customer_consent_history / customer_consent_history (V7) | 66 (06·22·49에서 기록) | S-06 | — |
| P2-E1 | F-ADM-01, F-RSV-01·06 | shop, shop_business_hours, shop_closure, reservation / shop(V8 칼럼), shop_business_hours, shop_closure, shop_change_log (V8) | 67~73, 03 `shopProfileRequired`, 16·19 `OUTSIDE_BUSINESS_HOURS` | ❓ | X23, X16 |
| P2-E2 | F-STAT-01 | reservation(`cancel_reason`·`contact_log_id`, V8), contact_log / reservation | 57·58 확장, 16 `contactLogId`, 20 `cancelReason` | S-12, S-13 | X16 |
| P2-E3 | F-STAT-01 | maintenance_record, staff, vehicle / — | 58 확장 | S-12 | X16 |
| P2-E4 | F-MNT-01 | part, stock_movement, maintenance_part_usage / part, stock_movement, maintenance_part_usage (V8) | 75~82, 83·84, 12 `parts[]` | S-14 (09 미정의 ❓, 08 8.13 예고) | X16 |
| P2-E5 | F-CUS-01·10·11 | vehicle, customer / — | 74, 48 `q`·`sort` | S-05 | X16 |
| P2-E6 | F-STAT-01, F-RSV-05 | (30·15와 같음) | 30, 15 | S-02 | — |
| (D-21 개정) 예약 소요 시간 | F-RSV-01·06 | reservation, shop_business_hours / reservation(`slot_count`, V9) | 16·19 `slotCount` | M-02, S-02 | R33~R36 |
| P2-A1 | F-TGT-01 | — | — | — | 만들지 않음(00 3.5) |

테스트 칸의 「—」는 04·08에 그 항목의 시험 ID가 없다는 뜻이다. 구현 PR의 테스트 클래스와 M4 통합검증(chagok-docs#336)으로 확인한다.

## 2. 테이블 기준 (쓰는 곳)

| 테이블 | 쓰는 기능 | 쓰는 API |
|---|---|---|
| platform_admin | (시드), P1 없음 | — |
| shop | F-ADM-01·02 (P1), P2-E1 사업장정보(V8 칼럼) | 32~34, 54, 68 |
| staff | F-STF-01(`active`·재발급), F-AUTH-03, F-ADM-01·02 (P1) | 24, 26, 32, 35, 50, 51 |
| terms_agreement (P1, V3, 07 4.4) | F-AUTH-04 | 52 (03·계정 상태 확인에서 읽기) |
| customer | F-CUS-02·06, F-CUS-10·11 (P1: `status`·`anonymized_at`, 삭제) | 06, 22, 43~45, 49 |
| vehicle | F-CUS-02·03·06, F-MNT-01(연식·최근 주행거리), F-RSV-09(연식·최근 주행거리), F-CUS-10 (P1: `active`) | 06, 08, 12, 23, 39, 46, 47 |
| service_item | F-ITEM-01, F-ADM-01 (P1) | 27, 32 |
| maintenance_record | F-MNT-01·02·03·04 | 12, 37 |
| maintenance_record_revision | F-MNT-04 (V2) | 37 (읽기 38) |
| reservation | F-RSV-01·04·06·07·08·09·10, `canceled_at`(V5), `cancel_reason`·`contact_log_id`(V8, P2-E2), `slot_count`(V9) | 16, 18~21, 39, 40 |
| reservation_item | F-RSV-01·06 | 16, 19 |
| reservation_revision | F-RSV-06(재배정)·10 (V2) | 19, 40 (읽기 41) |
| contact_log | F-CON-02 (P1, V3) | 29 (읽기 14·57·58) |
| message_template | P2-A2 (V6) | 63, 64 (읽기 28·62·65) |
| customer_consent_history | P2-B5 (V7) | 06, 22, 49에서 동의 값이 바뀔 때 (읽기 66) |
| part | P2-E4 (V8) | 77~81, 12·84 (재고 차감) |
| stock_movement | P2-E4 (V8) | 77(`INITIAL`), 81, 12·84 (읽기 82) |
| maintenance_part_usage | P2-E4 2단계 (V8) | 12, 84 (읽기 83) |
| shop_business_hours | P2-E1 (V8) | 70 (읽기 67·69, 16·19 운영시간 확인) |
| shop_closure | P2-E1 (V8) | 71, 72 (읽기 69, 16·19) |
| shop_change_log | P2-E1 (V8) | 68, 70 (변경 기록) |

## 3. 백엔드 패키지 연결 💡 (CONVENTIONS 2장)

| 패키지 | 기능 | API |
|---|---|---|
| global | 인증 필터, 공통 응답, 오류 | 전부 |
| domain/account | F-AUTH-01·02·03·04, F-STF-01 (담당 후보 36 포함), 계정 상태 확인(08 0.6, 11 3.3) | 01, 02, 03, 24~26, 36, 50~52 |
| domain/shop | F-ADM-01·02, (P1-보완) 주소 검색·사업자 상태조회, (P2-E1) 사업장정보·운영시간 | 31, 33~35, 53, 54, 59, 60, 67~69, 72, 73 |
| domain/customer | F-CUS-01~04·06·07·10·11 | 05, 06, 08, 09, 22, 23, 43~49 (07 고객 상세는 `screen/visit`이 조립, #96. P1부터 05 목록도 `screen/visit`, #217) |
| domain/item | F-ITEM-01 | 13, 27, 56 |
| domain/maintenance | F-MNT-01~04, 이력 조회, (P1-보완) 방문 상세, (P2-E4) 방문 사용 부품 | 11, 12, 37, 38, 55, 83, 84 |
| domain/reservation | F-RSV-01·02·04~10 | 15, 16, 18~21, 39~42 |
| domain/cycle | F-CYC-01·02·03 | (다른 패키지가 호출) |
| screen/visit | F-VIS-01, F-CUS-05 항목 상태, F-CUS-04 고객 상세(차량별 `dueCount`·`soonCount`, D-63 B01·#96), (P1) F-CUS-09 고객 지표(#217) | 07, 10, 05(P1) |
| screen/target | F-TGT-01, F-HOME-01 | 04, 14 |
| screen/booking | F-RSV-03 | 17 |
| (P1) domain/contact | F-CON-02, (P2-A2) 문자 템플릿 | 29, 62~64 |
| (P1) screen/stats | F-STAT-01 | 30, 58 |
| screen/target (P1~P2 추가분) | F-CON-01 문자 초안, F-STAT-01 운영 브리핑, P2-A2 미리보기 | 28, 57, 65 |
| screen/visit (P1~P2 추가분) | P2-B5 동의 이력, P2-E5 차량 목록 | 66, 74 |
| screen/lifecycle | F-CUS-10·11, F-STF-01 비활성화 | 43~49, 50 |
| screen/admin | F-ADM-01 정비소 개설(정비소 + 사장 계정 + 항목 한 번에) | 32 |
| screen/businesshours | P2-E1 운영시간 저장·임시 휴무 추가(걸린 예약 안내) | 70, 71 |
| (P2-E4) domain/part | P2-E4 부품·재고 | 75~82 |
| global/audit | P2-B4 S2 감사 로그(`AuditLog`) | (account·shop·인증 필터가 호출) |

이 표의 P1~P2 추가 행은 2026-12-08 chagok-backend develop의 Controller 위치와 맞췄다. 위 `domain/customer` 행의 43~49와 `domain/shop`의 32는 실제로는 `screen/lifecycle`·`screen/admin` Controller가 받는다(도메인 서비스는 각 `api`로 호출).

## 4. M1 결정 연결

결정의 원문은 13 changelog의 2026-11-22 행(당시 이름 「관문 1 결정 A~D」, chagok-docs#12). 이 표는 결정이 어느 문서·테스트에 반영됐는지만 잇는다.

| 결정 | 05 정책 | 07 ERD | 08 API | 04·08 테스트 | 07 V1 검증 |
|---|---|---|---|---|---|
| A 정비소별 데이터 무결성 (9개 테이블 유지, 서비스 404 + 복합 FK) | POL-20·21·25 | 1장, 3.4~3.9, 5장 I-2, 5.1 | 0.1 요청 본문 안의 id, 0.3 DB 제약 위반 | X1~X8, X11, X12 | V1-2~V1-5 |
| B 예약 상태 변경 충돌 (18~21 화면 `version` 필수, 409 두 가지, 실패 시 유지, 성공 응답 `version`) | POL-102·104·124 | 3.8 `version` | 6장 18·19·20·21, 상태 변경 요약 | R5, R6, R8~R14 | — |
| C 예약 ↔ 방문 기록 (방문 테이블 없음, `visit_key`, 직접 FK 없음) | POL-50·95·97·101 | 3.7 `visit_key`, 3.8 | 11, 12, 18 | T12 (기록), 수동 확인(TEST 7장) | V1-12 |
| D P0-나머지 API 확정 범위 | POL-96·100·124 | 4장, 6장 V2 | 7.0 | R6, R10, R12, R13, X12 | V1-8, V1-12 |
| 승인 항목 (쪽 나누기 기본 20·최대 50, 생성·수정 시각 서버 `Clock`) | 11장 입력 검증 | 1장, 6.1·6.2, 6.3 V1-13, 7장 | 0.1 | — | V1-13 |

## 5. 마이그레이션 버전 연결

| 버전 | 단계 | 담는 것 (07 6장) | 쓰는 기능 |
|---|---|---|---|
| `V1__init.sql` | P0-핵심 (B-3) | 9개 테이블, 복합 FK 8개(+ `reservation`·`maintenance_record`의 담당 정비사 → `staff`), 부모 UNIQUE(shop_id, id) 5개(`staff` 추가), `reservation.assignee_staff_id`, CHECK·인덱스 | P0-핵심 전부 |
| `V2__p0_remaining.sql` (07 6.4) | P0-나머지 (12 백로그 V2) | `inspect_result`, `NO_SHOW`, `IN_PROGRESS`, `customer.version`, `vehicle.version`, `maintenance_record.updated_at`·`version`·UNIQUE, `maintenance_record_revision`, `reservation_revision`, `shop.brn`·`shop.shop_address`(D-73) | F-MNT-03·04, F-CYC-02, F-RSV-08·09·10, F-CUS-06, F-ADM-01(P1, 칼럼만 먼저) |
| `V3__p1_schema.sql` | P1 | `staff.active`, `contact_log`, `terms_agreement`(07 4.4, V3에 포함 확정 2026-11-30) | F-STF-01, F-CON-02, F-AUTH-04 |
| `V4__p1_d56_schema.sql` | P1 | `customer.status`·`anonymized_at`, `vehicle.active` — V3에 넣지 않는다(07 6장, 12 6장 D-56 착수 조건) | F-CUS-10·11 |
| `V5__p1_reservation_canceled_at.sql` | P1-보완 | `reservation.canceled_at` + CHECK(취소일 때만 값) | F-RSV-07·10 (#315 ㉑) |
| `V6__p2_message_template.sql` | P2-A2 | `message_template` | P2-A2 |
| `V7__p2_customer_consent_history.sql` | P2-B5 | `customer_consent_history` | P2-B5 |
| `V8__p2_expansion_schema.sql` | P2 확장 | `part`·`stock_movement`·`maintenance_part_usage`, `shop`의 `owner_name`·`owner_phone`·`profile_version`·`hours_version`·`hours_effective_from`·`profile_completed_at`, `shop_business_hours`·`shop_closure`·`shop_change_log`, `contact_log` UNIQUE(shop_id, id), `reservation.cancel_reason`·`contact_log_id`(복합 FK) | P2-E1, P2-E2, P2-E4 |
| `V9__p2_reservation_slot_count.sql` | P2 확장 | `reservation.slot_count`(1~4) | D-21 개정 예약 소요 시간(F-RSV-01·06, chagok-backend#264) |
| `V10__db_study_query_indexes.sql` | 품질 (D-107) | 조회 인덱스 4개(`reservation`·`maintenance_record`·`contact_log`·`customer`) | 운영 브리핑·분석(57·58)·고객 통계(30) 조회 |
| `V11__db_study_shop_brn_unique.sql` | 품질 (D-107, D-104 DB 보장) | `shop.brn_key` 생성 칼럼 + `uk_shop_brn_key` | F-ADM-01 32·54·68 사업자등록번호 중복 금지 |
| `V12__db_study_drop_redundant_staff_index.sql` | 품질 (D-107) | 겹친 `idx_staff_shop_id` 삭제 | — |

V5~V12 파일 이름은 chagok-backend develop(2026-12-08, V10~V12는 chagok-backend#306 머지 `bd2a2b5`)에서 옮겼다. 07 6장이 각 버전의 원본이다. 07 6장에는 아직 V6·V7 행이 없다 — 후속 이슈로 07에 더하고 이 표와 맞춘다.
