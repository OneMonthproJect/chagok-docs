# 07 ERD · DB 설계서

> 테이블·관계·제약조건·격리 규칙·시드 구성 — **테이블·컬럼·제약·격리 I-xx·시드표의 원본**

상태: 작성됨 (2026-11-22 · 최은정(eunjung01230)) — M1 설계 확정(2026-11-23, chagok-docs#46). 확정 후 바꾸려면 `결정` 이슈 → 이 문서 + 13 changelog → 새 Flyway 버전 파일. 2026-11-23 D-60~D-63 반영(chagok-docs#65): 약관 동의 기록 표는 **4.4로 확정(2026-11-30 DB 담당자 결정), V3에 포함(chagok-backend#134)**
근거: 00·04, 상세 기획안 v11 10장, 결정 D-04·D-05·D-07·D-11·D-17·D-21~D-27·D-36·D-38·D-42, **D-51~D-59(2026-11-23 회의 결정: 담당 정비사·진행중·지난 예약 정정·정비 기록 수정·삭제·보관·역할 개정·필수 입력·P1 미결 확정)**, M1 결정 A~D (13 changelog, chagok-docs#12), D-60~D-63 (계정·약관·세부 정책, chagok-docs#65)
DB: MySQL 8 (InnoDB, utf8mb4), Flyway. 💡 = 제안값(M1 설계 확정 chagok-docs#46에서 P0-핵심 15건 확정, 💡 해제)

---

## 1. 원칙

- 원안 8개 테이블 + 예약 목적 연결 표 1개 = **9개**(V1). P0-나머지(V2)에서 이력 표 2개(`maintenance_record_revision`·`reservation_revision`)가 더해진다. 차례가 오지 않은 단계의 테이블·컬럼은 미리 만들지 않는다(4장).
- `platform_admin`을 뺀 모든 테이블은 정비소에 속한다. 고객·차량·정비 기록·예약·예약 목적(V2의 이력 표 2개도)은 `shop_id`를 **직접** 가진다(D-05).
- PK는 `BIGINT AUTO_INCREMENT`. 전화번호·차량번호를 키로 쓰지 않는다.
- 상태(미확인/여유/임박/도래), "예약 있음", "처리 필요", "지난 방문 거절", "지난 점검 주의"는 **저장하지 않는다**. 조회 때 계산한다.
- enum은 `VARCHAR` + `CHECK`로 둔다(값 추가가 쉬움). 값 이름은 08 API와 글자까지 같다.
- 시각은 `DATETIME`(소수 초 없음 = 정밀도 0, Asia/Seoul 기준, M1 설계 확정 15번: 오프셋 없는 형식), 날짜는 `DATE`. 예약 시각만 초를 00으로 강제한다(3.8).
- 모든 테이블에 `created_at`. 수정되는 표에만 `updated_at`. 정비 기록(`maintenance_record`)도 F-MNT-04(D-55)로 수정되므로 `updated_at`·`version`을 가진다(P0-나머지, V2).
- **생성·수정 시각은 서버가 넣는다 (M1 설계 확정).** `created_at`은 최초 생성 시각, `updated_at`은 생성 때도 같은 값으로 넣고 실제로 수정될 때 갱신한다. 값은 JPA Auditing이 넣고, Auditing의 시간 공급자(`DateTimeProvider`)는 주입한 `Clock` 빈(Asia/Seoul)을 쓴다. 두 칼럼은 `NOT NULL`이고 **DB `DEFAULT`·`CURRENT_TIMESTAMP`·`ON UPDATE`를 쓰지 않는다**(DB 세션 시간대와 서버 `Clock`이 어긋나지 않게). 시드는 시각을 직접 적는다(7장). 예약 `version`은 시각과 별개로 `@Version`이 관리한다.
- **정비소 일치는 두 겹으로 지킨다 (M1 결정 A).** ① 서버가 저장 전 부모를 `getOwned(shopId, id)`로 찾는다(없거나 남의 것이면 404). ② DB는 핵심 부모·자식 관계를 **복합 FK** `(shop_id, 부모_id) → 부모(shop_id, id)`로 묶어, 서버 검증이 빠져도 다른 정비소 부모를 가리키는 행이 저장되지 않게 한다. 복합 FK의 부모 쪽에는 `UNIQUE(shop_id, id)`를 둔다(MySQL 8.4부터 FK는 UNIQUE·PK 키만 참조할 수 있다). 대상 관계와 이유는 5.1.
- 삭제는 이력(정비 기록·예약(취소·노쇼 포함)·연락 기록)이 없는 고객과 그 고객의 이력 없는 차량에 한해, 서버가 자식부터 지운다(05 POL-39, P1, D-56). 연락 기록 `contact_log`는 FK가 `RESTRICT`라 지우지 않으므로 있으면 삭제를 막는다(409 `HAS_HISTORY`, 08 8.5). 정비 기록은 삭제하지 않는다(수정은 F-MNT-04, POL-58). **FK의 삭제·수정 동작은 모두 기본값(`RESTRICT`)이고** `CASCADE`·`SET NULL`은 쓰지 않는다(`SET NULL`은 `shop_id NOT NULL`과 충돌).
- 고객 개인정보 파기(익명화, P1, D-56)는 고객 행을 지우지 않고 값을 바꾼다. `customer.phone`은 `NOT NULL`이라 익명화 값은 빈 문자열 `''`이고 이름은 "(삭제된 고객)"이다. 고객 행이 남으므로 `vehicle`의 복합 FK `(shop_id, customer_id)`는 그대로이고 차량 영구 보존이 구조적으로 성립한다.

## 2. ERD

```mermaid
erDiagram
  platform_admin ||--o{ shop : "만듦 (P1)"
  shop ||--o{ staff : ""
  shop ||--o{ customer : ""
  shop ||--o{ service_item : ""
  customer ||--o{ vehicle : ""
  vehicle ||--o{ maintenance_record : ""
  service_item ||--o{ maintenance_record : ""
  staff ||--o{ maintenance_record : "기록함"
  vehicle ||--o{ reservation : ""
  staff ||--o{ reservation : "등록함·담당"
  reservation ||--o{ reservation_item : "예약 목적"
  service_item ||--o{ reservation_item : ""
  maintenance_record ||--o{ maintenance_record_revision : "수정 이력 (V2)"
  reservation ||--o{ reservation_revision : "정정·재배정 이력 (V2)"
```

`customer → vehicle`, `vehicle → maintenance_record·reservation`, `service_item → maintenance_record·reservation_item`, `reservation → reservation_item` 6개 관계와 정비사를 담당으로 가리키는 `staff → reservation`·`staff → maintenance_record` 2개, 합쳐 **V1의 8개 관계**는 `shop_id`를 함께 묶은 복합 FK다(5.1). V2의 이력 표 2개가 복합 FK 2개를 더한다(10개). 예약과 정비 기록 사이에는 선이 없다(3.8). 이력 표는 `staff`(수정자)도 가리킨다(4.1·4.2, 그림 생략).

## 3. 테이블

### 3.1 `platform_admin` — 서비스 관리자 (D-07)

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| login_id | VARCHAR(50) | NOT NULL, UNIQUE | |
| password_hash | VARCHAR(100) | NOT NULL | BCrypt 💡 |
| name | VARCHAR(50) | NOT NULL | |
| created_at | DATETIME | NOT NULL | |

`shop_id`가 없다. 정비소 데이터로 가는 경로가 구조적으로 없다.

- **최초 서비스 관리자 (D-60 A01)**: 셀프 가입은 없다. 시연 DB는 시드의 `admin`(7.1). 시연이 아닌 환경의 첫 서비스 관리자 행은 DB 담당자가 환경별 안전한 초기화 절차로 넣는다(마이그레이션·시드·저장소에 비밀번호나 해시를 두지 않음). 절차 문서는 DB 담당자 후속 과제다.

### 3.2 `shop` — 정비소

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| name | VARCHAR(50) | NOT NULL | 문자 초안(P1)의 정비소명 |
| phone | VARCHAR(20) | NOT NULL | 문자 초안(P1)의 정비소 연락처 |
| status | VARCHAR(20) | NOT NULL, CHECK IN ('ACTIVE','SUSPENDED'), 기본 'ACTIVE' | 정지는 P1(F-ADM-02) |
| created_by_admin_id | BIGINT | NULL, FK → platform_admin.id | 시드 정비소는 NULL |
| created_at | DATETIME | NOT NULL | |

- **P0-나머지에 추가 (D-73, #122)**: `brn VARCHAR(20) NOT NULL DEFAULT ''`(사업자등록번호), `shop_address VARCHAR(200) NOT NULL DEFAULT ''`(정비소 주소). 서비스 관리자 화면(S-10)에서 정비소를 만들 때 입력받는다. V1에는 만들지 않고 `V2`로 더한다(6장). 두 값을 쓰는 화면·API(S-10, API 32, F-ADM-01)는 P1이지만 칼럼만 V2에 먼저 만든다(D-73, 00 2장 예외). 칼럼 이름·타입·기본값·UNIQUE 없음은 DB관리 제안(#122)이었고, DB관리 softy20이 chagok-docs#129 리뷰(Approve, 2026-11-26)에서 V2(chagok-backend#31 ⓐ 구역 4) 구현과 같음을 확인했으며, PM paaaraaaeaaa가 #128 댓글(2026-11-26)에서 같은 값에 동의했다. godgeul-glitch의 추가 확인은 #128에서 받는다(이 표기 정리 시점에는 없음). V2는 develop에 머지됐으므로(chagok-backend PR #92) 칼럼을 바꾸려면 V3이 필요하다.
  - V2 이전에 있던 정비소는 두 칼럼이 빈 문자열 `''`이고, 시드 정비소는 7.1의 시연용 가짜 값(`brn`은 숫자 10자리)이다. DB는 NULL만 막는다. 새 정비소(API 32)부터는 서버가 두 값을 필수로 받는다(08 8.1 32, chagok-docs#126). 기존 행은 그대로 두고, 칼럼·제약은 바꾸지 않는다.
  - `brn` 저장 형식: 입력은 하이픈을 허용하고, 저장은 하이픈을 뺀 숫자 10자리만 한다(chagok-docs#126 PM 채택안 2026-11-29, 2026-11-30 DB 담당자 softy20 결정 chagok-backend#134 댓글, 13 변경 이력). 칼럼·타입·제약은 바뀌지 않는다(`VARCHAR(20)`, UNIQUE 없음). 입력을 숫자로 바꾸는 서버 처리는 정비소 개설 API 32에서 한다(08 8.1 32, chagok-backend#151). V2 이전 정비소의 빈 문자열 `''`은 그대로다.
  - `brn`에는 DB UNIQUE를 두지 않는다(DB관리 제안 이유: 같은 사업자가 정비소를 여러 곳 낼 수 있음. #129 리뷰에서 확인). **(D-104, 2026-12-07 D-73 변경) 다른 정비소와 같은 번호는 서버가 막는다** — 관리자 32·54와 사장 68이 한 곳의 검사로 409 `CONFLICT`(08 0.3). 숫자로 비교하고, 빈 문자열 `''`(V2 이전 정비소)은 중복으로 보지 않으며, 자기 정비소의 지금 번호를 그대로 두는 저장은 허용한다. 종사업장·사업자단위과세 예외는 없다(서비스 관리자에게 문의). ~~**알려진 한계**: 앱 검사이고 다른 정비소 행을 잠그지 않아, 두 요청이 같은 번호를 동시에 저장하면 둘 다 통과할 수 있다.~~ → **(V11, chagok-backend#304, chagok-docs#388) DB가 보장한다**: 생성 칼럼 `brn_key VARCHAR(20) GENERATED ALWAYS AS (NULLIF(brn, '')) VIRTUAL` + `uk_shop_brn_key` UNIQUE(`brn_key`). 빈 문자열 `''`은 NULL이 되어 여러 정비소에 있어도 된다(UNIQUE는 NULL을 여럿 허용). `brn` 칼럼 자체는 그대로다(타입·기본값·UNIQUE 없음). `brn`은 숫자만 저장하므로(위 저장 형식, chagok-backend#185 이후) `brn_key` 비교가 서버의 숫자 비교(D-104)와 같다. 그 전에 들어갔거나 SQL로 직접 넣은 하이픈 값은 6장 V11 확인 쿼리로 찾는다. 서버 검사(D-104)는 그대로 먼저 돌고, 동시 저장으로 검사를 함께 통과한 두 번째 요청은 DB가 1062로 막아 같은 409 `CONFLICT`·`fieldErrors[brn]`로 바뀐다(`BrnDuplicateCheck.guard`). 측정: 같은 번호 동시 저장 30회 — 적용 전 30회 모두 둘 다 200(중복 저장), 적용 뒤 30회 모두 200 하나·409 하나. **V11 적용 전 운영·시연 DB에서 중복 번호 확인 쿼리가 0행이어야 한다**(6장 V11 행).
  - P0-나머지에서는 두 칼럼을 읽거나 쓰는 API·화면·Entity 매핑을 만들지 않는다(00 2장). 정비소 개설 API(08 32)와 화면(09 S-10)은 P1에서 만든다.
- **P2 확장 (V8)에 추가 (P2-E1, 4.6)**: `owner_name`·`owner_phone`·`profile_version`·`hours_version`·`hours_effective_from`·`profile_completed_at` 6칼럼. 사장이 채우는 사업장정보(08 67·68)와 운영시간(69·70)의 상태다. 칼럼 정의는 4.6. `brn` 칼럼 UNIQUE 없음은 그대로다(사업자등록번호 중복 금지는 D-104 서버 검사 — 32·54·68, 위 3.2. V11부터 생성 칼럼 `brn_key` UNIQUE가 DB에서도 막는다).

### 3.3 `staff` — 사장·정비사 계정

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | |
| login_id | VARCHAR(50) | NOT NULL, UNIQUE | 정비소를 넘어 전체에서 유일. P1 신규 계정(26·32)은 서버가 6~20자·`a-z0-9_`·소문자 시작으로 검증(D-60, 칼럼은 그대로) |
| password_hash | VARCHAR(100) | NOT NULL | |
| name | VARCHAR(50) | NOT NULL | |
| role | VARCHAR(20) | NOT NULL, CHECK IN ('OWNER','MECHANIC') | |
| password_change_required | BOOLEAN | NOT NULL, 기본 FALSE | 임시 비밀번호로 발급(26·32)·재발급(35·51)하면 TRUE, 첫 비밀번호 변경(24)에 FALSE (P1, D-60). 시드 시연 계정은 FALSE |
| created_at | DATETIME | NOT NULL | |

- UNIQUE(shop_id, id): 복합 FK 부모 키 (`reservation`의 담당·`maintenance_record`의 담당 정비사가 참조, 5.1). **V1**(D-51·D-57)
- **P1(V3)에 추가 (D-57)**: `active BOOLEAN NOT NULL DEFAULT TRUE` — 정비사 비활성화(F-STF-01). 삭제는 없다.
- 아침 알림 설정은 브라우저에 저장하므로(D-59) `staff`에 알림 시간 칼럼을 두지 않는다.

`login_id`는 `platform_admin`과 겹쳐도 된다(로그인 API가 다르다, 08). 다만 S-01 같은 카드 로그인(09 S-01)은 01을 먼저 부르므로, 겹친 아이디에 비밀번호까지 같으면 정비소 계정으로 로그인된다 — 겹침 방지는 후속(chagok-frontend#303). 신규 아이디 규칙은 `staff`에만 적용하고 `platform_admin`과의 중복 정책은 합치지 않는다(D-60). 시연 아이디(`owner_a`·`mech_a`·`owner_b`·`admin`)는 바꾸지 않는다.

- **계정 상태 확인 (P1, D-62)**: 보호된 정비소 요청마다 서버가 `staff`(V3 이후 `active` 포함)·`password_change_required`와 약관 동의 기록(4.4)을 읽는다(08 0.6). 토큰에는 이 상태를 넣지 않는다.

### 3.4 `customer` — 고객

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | |
| name | VARCHAR(50) | NOT NULL | |
| phone | VARCHAR(20) | NOT NULL | 숫자·하이픈. 중복 허용 |
| consent | BOOLEAN | NOT NULL, 기본 FALSE | 안내 수신 동의 (D-11). "연락 가능 여부" 칸은 두지 않음 (D-25) |
| created_at | DATETIME | NOT NULL | |
| updated_at | DATETIME | NOT NULL | |

- UNIQUE(shop_id, id): 복합 FK 부모 키 (vehicle이 참조, 5.1). 정비소별 최근 등록순 목록(05 API)에도 쓰인다.
- 인덱스: (shop_id, phone), (shop_id, name) 💡, (V10) (shop_id, created_at) `idx_customer_shop_id_created_at` — 고객 통계 기간별 신규 고객 수(정비소 고객 전부를 읽던 것을 기간만)
- **P1에 추가 (D-56, `V4__p1_d56_schema.sql`, 05 POL-46 시연 범위 검토 완료 뒤)**: `status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' CHECK IN ('ACTIVE','INACTIVE','ANONYMIZED')`(`ck_customer_status`), `anonymized_at DATETIME NULL`. 익명화하면 이름 "(삭제된 고객)", `phone` 빈 문자열 `''`, `consent` 해제, `anonymized_at` 기록(1장).
  - 둘을 묶는 CHECK `ck_customer_status_anonymized_at`: `(status = 'ANONYMIZED') = (anonymized_at IS NOT NULL)`. 익명화는 되돌릴 수 없고 익명화하면 시각을 기록하므로(04 F-CUS-11) 한쪽만 바뀐 행을 DB가 막는다. 익명화 서버 코드는 `status`와 `anonymized_at`을 한 번의 저장으로 바꾼다.
  - `status`에는 인덱스를 두지 않는다. 조회는 항상 `shop_id`로 먼저 좁히고(위 인덱스), `status` 걸러내기는 그 결과 안에서 하며 값이 거의 `ACTIVE`라 인덱스 효과가 작다. 느린 조회가 실제로 생기면 새 버전으로 더한다.

### 3.5 `vehicle` — 차량 (고객 1:N)

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | 고객의 `shop_id`와 같아야 함 (I-2) |
| customer_id | BIGINT | NOT NULL, FK (shop_id, customer_id) → customer(shop_id, id) | 복합 FK (5.1) |
| plate_number | VARCHAR(20) | NOT NULL | 공백 제거. **중복 허용** (UNIQUE 없음) |
| model | VARCHAR(50) | NULL | 차종. **서버 검증으로 필수**(D-58). DB는 NULL을 허용한다 |
| model_year | SMALLINT | NULL | 연식. 선택이지만 비어 있으면 정비 시작(방문 접수)·정비 기록 첫 저장 때 필수(D-58, 서버 검증). 범위(1980~현재 연도+1, D-63 B04)는 서버 검증만 (올해는 CHECK에 쓸 수 없음) |
| latest_mileage | INT | NULL, CHECK ≥ 0 | 최근 주행거리. 선택이지만 비어 있으면 정비 시작·정비 기록 첫 저장 때 필수(D-58). 등록 때 입력 또는 방문 기록으로 갱신. 상한 2,000,000은 서버 검증만(D-63 B03, DB CHECK는 ≥ 0 그대로) |
| created_at | DATETIME | NOT NULL | |
| updated_at | DATETIME | NOT NULL | |

- UNIQUE(shop_id, id): 복합 FK 부모 키 (maintenance_record·reservation이 참조)
- 익명화(F-CUS-11)되면 그 고객 차량의 `plate_number`를 `익명-{vehicleId}`로 바꾼다(D-82, 05 POL-43). 칼럼·제약은 그대로(VARCHAR(20) 안, UNIQUE 없음)
- 인덱스: (shop_id, plate_number), (shop_id, customer_id) — 뒤의 것은 복합 FK 인덱스이자 고객의 차량 목록 조회용 (이전 `(customer_id)` 대체)
- **P1에 추가 (D-56, `V4__p1_d56_schema.sql`, 05 POL-46 시연 범위 검토 완료 뒤)**: `active BOOLEAN NOT NULL DEFAULT TRUE` — 차량은 영구 보존이라 비활성화만 있다(이력 없는 차량은 이력 없는 고객 삭제 때 함께만 삭제). `active`에는 인덱스를 두지 않는다(3.4 `status`와 같은 이유).

### 3.6 `service_item` — 정비 항목·주기 (정비소별)

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | |
| code | VARCHAR(30) | NOT NULL | 기본 6개(아래 표). P1-보완부터 사장이 08 56으로 더한 항목은 `CUSTOM_n`(그 정비소의 가장 큰 n + 1, D-100 chagok-docs#316). UNIQUE(shop_id, code). 정비소당 12개 상한과 `CUSTOM_n` 번호는 서비스가 그 정비소 항목 행을 잠그고(08 8.8) 지키며 DB 제약은 없다 — UNIQUE는 마지막 보호 |
| name | VARCHAR(30) | NOT NULL | 화면 표시명 |
| cycle_months | SMALLINT | NOT NULL, CHECK > 0 | |
| cycle_km | INT | NOT NULL, CHECK > 0 | |
| active | BOOLEAN | NOT NULL, 기본 TRUE | 끄기·켜기는 P1(F-ITEM-01) |
| sort_order | SMALLINT | NOT NULL | 표시 순서. S-07 약식 도면 위치는 기본 6개의 `code`에만 있다(더한 항목은 도면에 찍지 않음). 56으로 더한 항목은 그 정비소의 가장 큰 값 + 1(맨 뒤) |
| created_at | DATETIME | NOT NULL | 1장 원칙 "모든 테이블에 `created_at`" 반영 (M1 설계 확정). 수정(P1 F-ITEM-01) 때의 `updated_at`은 P1 착수 때 더한다 |

- UNIQUE(shop_id, code), UNIQUE(shop_id, id): 뒤의 것은 복합 FK 부모 키 (maintenance_record·reservation_item이 참조)

기본 기준표 (D-01) — 정비소마다 이 6행을 가진다(P1-보완부터 사장이 08 56으로 항목을 더할 수 있고, 꺼진 항목을 포함해 정비소당 12행까지. 스키마 변경은 없다, D-100):

| code | name | cycle_months | cycle_km | sort_order |
|---|---|---|---|---|
| ENGINE_OIL | 엔진오일 | 6 | 10000 | 1 |
| AIR_CLEANER | 에어클리너 | 12 | 15000 | 2 |
| AC_FILTER | 에어컨필터 | 6 | 10000 | 3 |
| BRAKE_PAD | 브레이크패드 | 12 | 20000 | 4 |
| TIRE | 타이어 상태 점검 | 6 | 10000 | 5 |
| BATTERY | 배터리 | 36 | 60000 | 6 |

### 3.7 `maintenance_record` — 정비 기록 (항목마다 1행, D-04)

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | |
| vehicle_id | BIGINT | NOT NULL, FK (shop_id, vehicle_id) → vehicle(shop_id, id) | 복합 FK (5.1) |
| service_item_id | BIGINT | NOT NULL, FK (shop_id, service_item_id) → service_item(shop_id, id) | 복합 FK (5.1) |
| visit_key | CHAR(36) | NOT NULL | 한 번 저장한 방문의 묶음 번호(UUID). **서버가 저장 요청(API 12) 하나마다 새로 만든다.** 요청으로 받지 않고, 예약 번호와 잇지 않는다. 여러 행이 같은 값을 가지므로 UNIQUE 아님 |
| record_date | DATE | NOT NULL | 방문일. 외부는 고객이 말한 정비일 |
| mileage | INT | NULL, CHECK ≥ 0 | 방문 주행거리. 외부는 확인 가능할 때만 |
| record_type | VARCHAR(20) | NOT NULL, CHECK IN ('REPLACE','INSPECT','EXTERNAL','DECLINE') | 교체·점검·외부·거절 (D-06). CHECK 값 4개는 V1부터 있다. 입력은 P0-핵심 `REPLACE`·`INSPECT`, `EXTERNAL`·`DECLINE`은 P0-나머지부터(08 12, 13 2026-11-22). 시드(7.2)에는 4개가 모두 있어 P0-핵심 조회 응답에도 나온다 |
| source | VARCHAR(20) | NOT NULL, CHECK IN ('SHOP','CUSTOMER_STATEMENT') | EXTERNAL이면 CUSTOMER_STATEMENT, 나머지는 SHOP |
| staff_id | BIGINT | NOT NULL, FK (shop_id, staff_id) → staff(shop_id, id) | **담당 정비사**. P0-핵심은 저장한 계정(토큰), P0-나머지부터 요청의 `mechanicId`(기본: 예약의 담당 또는 로그인 계정, 05 POL-59). 요청 값이 될 수 있으므로 복합 FK (5.1, V1) |
| memo | VARCHAR(200) | NULL | |
| created_at | DATETIME | NOT NULL | 같은 날 기록끼리의 순서 (같으면 `id`가 큰 것이 나중) |

- CHECK: `(record_type = 'EXTERNAL') = (source = 'CUSTOMER_STATEMENT')`
- 인덱스: (shop_id, vehicle_id, service_item_id, record_date) — 주기 계산 조회이자 vehicle 복합 FK 인덱스 (이전 `(vehicle_id, service_item_id, record_date)` 앞에 `shop_id`를 붙임), (shop_id, service_item_id) — service_item 복합 FK 인덱스, (shop_id, staff_id) — staff 복합 FK 인덱스, (shop_id, visit_key)
- (V10) 인덱스 (shop_id, record_date, service_item_id, record_type) `idx_maintenance_record_shop_id_record_date` — 운영분석 월 정비 집계(기간으로 좁힌 뒤 항목·종류로 묶음, 표를 읽지 않는 커버링). 읽은 행 205,082 → 20,153, 서버 실행 163 → 4.7 ms(정비 기록 212만 행)
- 한 저장 요청의 행은 모두 같은 `visit_key`·`vehicle_id`·`staff_id`다. `record_date`는 외부면 고객이 말한 정비일, 나머지는 방문일. `mileage`는 외부면 확인된 주행거리(없으면 NULL), 나머지는 방문 주행거리. 같은 방문에 같은 항목 두 번 불가(05 POL-57)는 서버가 검증한다(요청 안의 중복이고 `visit_key`를 다시 쓰지 않으므로 DB 제약을 두지 않음).
- **수정은 F-MNT-04로 한다. 삭제는 없다**(잘못 넣은 기록의 무효 처리는 후속 P2). V1에는 `updated_at`·`version`이 없고, P0-나머지(V2)부터 `updated_at`·`version`이 있으며 수정 전 값은 `maintenance_record_revision`에 남는다(4.1).
- **P0-나머지에 추가 (D-36)**: `inspect_result VARCHAR(20) NULL, CHECK IN ('GOOD','CAUTION')`(`ck_maintenance_record_inspect_result`) + CHECK `inspect_result IS NULL OR record_type = 'INSPECT'`(`ck_maintenance_record_inspect_result_record_type`). V1에는 만들지 않고 `V2`로 더한다(6장).
- **P0-나머지에 추가 (D-55)**: `updated_at DATETIME NOT NULL`, `version INT NOT NULL DEFAULT 0`, `UNIQUE(shop_id, id)`(이력 표의 복합 FK 부모 키), 이력 표 `maintenance_record_revision`. 모두 `V2`.

### 3.8 `reservation` — 예약

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | |
| vehicle_id | BIGINT | NOT NULL, FK (shop_id, vehicle_id) → vehicle(shop_id, id) | 복합 FK (5.1) |
| reserved_at | DATETIME | NOT NULL | 30분 단위 (D-21). 서버 검증 + CHECK `MINUTE(reserved_at) IN (0,30) AND SECOND(reserved_at) = 0` (08 16 "분 00·30, 초 00"). 예약의 **시작** 시각 |
| status | VARCHAR(20) | NOT NULL, CHECK IN ('RESERVED','COMPLETED','CANCELED') | P0-나머지 V2에 **'IN_PROGRESS'**(진행중, D-52)·'NO_SHOW'(D-27) 추가. CHECK는 V2가 지우고 두 값과 함께 다시 만들 수 있게 이름을 붙인다(6장) |
| purpose_other | BOOLEAN | NOT NULL, 기본 FALSE | 예약 목적 "기타" (D-38) |
| purpose_memo | VARCHAR(200) | NULL | 예약 목적 메모 |
| assignee_staff_id | BIGINT | NOT NULL, FK (shop_id, assignee_staff_id) → staff(shop_id, id) | **담당 정비사**(D-51, 사장·정비사 모두 가능). P0-핵심은 서버가 예약 등록자(토큰의 계정)로 채운다(요청에 담당 필드 없음). P0-나머지부터 요청의 `assigneeId`로 고른다. 복합 FK (5.1, V1) |
| created_by_staff_id | BIGINT | NOT NULL, FK → staff.id | 토큰의 계정이라 단일 FK (5.1) |
| version | INT | NOT NULL, 기본 0 | 동시 수정 확인(JPA `@Version`). 바뀔 때마다 1 증가 (D-42). 변경(19)·방문 완료(18)·취소(20)·노쇼(21)·방문 접수(39)·정정(40) 모두 화면이 보낸 `version`을 이 값과 비교하고, 저장 때 `@Version`으로 다시 확인한다(M1 결정 B, 08 6장). 예약 목적 항목(`reservation_item`)만 바뀌어도 1 올린다. 실패한 요청은 이 값을 바꾸지 않는다 |
| created_at | DATETIME | NOT NULL | |
| updated_at | DATETIME | NOT NULL | |
| canceled_at | DATETIME | NULL, CHECK `canceled_at IS NULL OR status = 'CANCELED'`(`ck_reservation_canceled_at_status`) | (P1-보완, V5, chagok-docs#315 ㉑) 취소 처리 시각(서버 Clock, Asia/Seoul). 취소(20)와 정정으로 취소가 될 때(40) 넣고, 취소에서 다른 상태로 정정하면 비운다. V5 전에 취소된 행은 NULL 그대로(「기록 전 취소」, `updated_at`으로 추정해 채우지 않음). 08 58 `cancellations`가 쓴다. 인덱스는 없다(집계는 `(shop_id, reserved_at)`으로 먼저 좁힘) |
| cancel_reason | VARCHAR(20) | NULL, CHECK `cancel_reason IS NULL OR (status = 'CANCELED' AND cancel_reason IN ('CUSTOMER_SCHEDULE','DONE_ELSEWHERE','NOT_NEEDED','SHOP_SCHEDULE','OTHER'))`(`ck_reservation_cancel_reason`) | (P2-E2 3단계, V8) 취소 사유(08 20 `cancelReason`, 선택): 고객 일정·다른 곳에서 정비함·필요 없어짐·정비소 사정·기타. 고르지 않았거나 기능 전 취소는 NULL(「미입력」, 채우지 않음). 정정(40)으로 취소가 되면 NULL, 취소에서 벗어나면 비운다 |
| contact_log_id | BIGINT | NULL, FK (shop_id, contact_log_id) → contact_log(shop_id, id)(`fk_reservation_contact_log`), UNIQUE(`uk_reservation_contact_log_id`) | (P2-E2 3단계, V8) 이 예약을 정한 「예약함」 연락 기록(08 16 `contactLogId`). 연락 기록은 바꾸지 않는 이력이라 예약 쪽에 둔다. 연락 하나에 예약 하나(NULL은 여러 개). 정비소 관계라 복합 FK(5.1) — 다른 정비소 연락은 DB도 막는다. 같은 고객·결과 RESERVED는 서버가 확인한다(08 16) |
| slot_count | TINYINT | NOT NULL, 기본 1, CHECK `slot_count BETWEEN 1 AND 4`(`ck_reservation_slot_count`) | (P2, V9, chagok-backend#264, chagok-docs#315 D-21 개정) 예약이 차지하는 30분 칸 수(소요 시간). 1칸 = 30분, 최대 4칸 = 2시간. 기존 예약은 모두 1(기본값). 칸 수 검증·시간 겹침 확인·API 필드(08 15·16·17·19)는 08·04가 정한다. 시작 시각 `reserved_at`은 그대로 30분 단위 |

- UNIQUE(shop_id, id): 복합 FK 부모 키 (reservation_item이 참조, V2부터 reservation_revision도 참조)
- 인덱스: (shop_id, reserved_at), (shop_id, vehicle_id, status, reserved_at) — 유효 예약 확인이자 vehicle 복합 FK 인덱스 (이전 `(vehicle_id, status, reserved_at)` 앞에 `shop_id`를 붙임), (shop_id, assignee_staff_id, reserved_at) — 담당 중복 확인이자 staff 복합 FK 인덱스, (V8) (shop_id, contact_log_id) — contact_log 복합 FK 인덱스(`idx_reservation_shop_id_contact_log_id`), (V10) (shop_id, status, reserved_at) `idx_reservation_shop_id_status_reserved_at` — 상태로 먼저 좁히는 조회(홈·브리핑의 지난 `RESERVED`, 정비사 다음 예약, 운영분석 예약 상태). 정비소 1곳 16만 예약에서 홈 지난 예약 읽은 행 155,700 → 1, 서버 실행 160 → 0.02 ms
- "같은 차량 유효 예약 1건"(D-22)은 서버에서 확인한다. **유효 예약** = 상태 `RESERVED` + 예약 **날짜** ≥ 오늘, 또는 `IN_PROGRESS`(V2부터). 날짜 조건이 들어가 DB 유일 제약으로 막지 않는다. 동시 요청은 예약 등록·변경(16·19)에서 차량 행 → 직원 행(담당·요청자, id 오름차순) 잠금으로 막는다(19는 일시를 바꿀 때 차량 행, 재배정일 때 요청자 행, D-88, 11 3.6). 스키마 변경 없음.
- **담당 중복**(D-51, P0-나머지)은 서버에서 확인한다. 같은 `shop_id`·`assignee_staff_id`에 `RESERVED` 또는 `IN_PROGRESS` 예약이 자기 자신을 빼고 있고 **시간이 겹치면**(D-21 개정: `[reserved_at, reserved_at + slot_count × 30분)` 구간끼리 겹침, 한쪽 끝 = 다른 쪽 시작은 겹치지 않음) `MECHANIC_SLOT_CONFLICT`. V9 전에는 모든 예약이 1칸이라 「같은 시작 시각」과 같다. 같은 시각 다른 담당은 허용한다. 상태 조건이 있어 DB 유일 제약은 두지 않는다. 조회는 `(shop_id, assignee_staff_id, reserved_at)` 인덱스로 그날 범위(새 예약 시작 − 1시간 30분 ~ 끝)를 좁힌 뒤 겹침을 판정한다. 동시 요청은 위와 같은 잠금으로 막는다(D-88).
- 정비 기록과 잇는 컬럼은 없다(M1 결정 C). 방문 완료 → 정비 기록은 화면 이동이고, 저장 순서·실패 처리는 05 POL-95.

### 3.9 `reservation_item` — 예약 목적으로 고른 항목 (D-38)

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | |
| reservation_id | BIGINT | NOT NULL, FK (shop_id, reservation_id) → reservation(shop_id, id) | 복합 FK (5.1) |
| service_item_id | BIGINT | NOT NULL, FK (shop_id, service_item_id) → service_item(shop_id, id) | 복합 FK (5.1) |
| created_at | DATETIME | NOT NULL | 1장 원칙 반영 (M1 설계 확정) |

- UNIQUE(reservation_id, service_item_id)
- 인덱스: (shop_id, reservation_id), (shop_id, service_item_id) — 복합 FK 인덱스
- 예약을 변경하면(**P0-핵심**, F-RSV-06·D-42) 이 행들을 지우고 다시 넣는다 💡. JPA는 한 번의 flush에서 INSERT를 DELETE보다 먼저 보내므로, 같은 항목을 다시 넣으면 위 UNIQUE에 걸린다. 지우기를 먼저 실행(벌크 삭제 쿼리 또는 삭제 후 flush)한 뒤 넣는다.

## 4. 나중에 추가할 것 (지금 만들지 않음)

아래 표에서 마이그레이션 번호가 적힌 행(V2~V8)은 모두 만들어졌다(V2는 chagok-backend#31, PR #92, 2026-11-26). 아직 만들지 않은 것은 번호가 없는 「P2」 행뿐이다.

| 단계 (마이그레이션) | 추가 | 내용 |
|---|---|---|
| P0-나머지 (V2) | `maintenance_record.inspect_result` | 3.7 |
| P0-나머지 (V2) | `reservation.status`에 `IN_PROGRESS`·`NO_SHOW` | 3.8 (D-52·D-27) |
| P0-나머지 (V2) | `customer.version`, `vehicle.version` | 고객·차량 수정(F-CUS-06)을 만들 때 동시 수정 확인용 (POL-124) |
| P0-나머지 (V2) | `maintenance_record.updated_at`·`version`·`UNIQUE(shop_id, id)`, `maintenance_record_revision` | 정비 기록 수정 이력 (D-55), 4.1 |
| P0-나머지 (V2) | `reservation_revision` | 지난 예약 정정·담당 재배정 이력 (D-53), 4.2 |
| P0-나머지 (V2) | `shop.brn`·`shop.shop_address` | 서비스 관리자 화면(S-10)에서 정비소를 만들 때 입력하는 사업자등록번호·정비소 주소. 쓰는 화면·API는 P1, 칼럼만 V2에 먼저 (D-73, #122), 3.2 |
| P1 (V3) | `staff.active` | 정비사 비활성화 (D-57) |
| P1 (V4) | `customer.status`·`anonymized_at`, `vehicle.active` | 고객·차량 비활성화·익명화 (D-56). 머지된 버전은 고치지 않으므로 V3에 넣지 않고 V4로 더한다 |
| P1 (V3) | 연락 기록 표 💡 `contact_log` | 4.3. F-CON-02 착수 때 |
| P1 (V3) | 약관 동의 기록 표 `terms_agreement` | 4.4. V3에 포함하기로 확정(2026-11-30 DB 담당자 결정, F-AUTH-04, D-61) |
| P2 확장 (V8) | 재고 표 `part`·`stock_movement`·`maintenance_part_usage` | 4.5. P2-E4 내부 재고관리(D-101 ①, chagok-backend#235·#254). 금액 칼럼 없음(D-98·D-101 ②) |
| P2 (V6) | 문자 템플릿 표 `message_template` | 4.7. P2-A2(D-96, chagok-backend#207) |
| P2 (V7) | 동의 이력 표 `customer_consent_history` | 4.8. P2-B5(D-96, chagok-backend#210) |
| P2 | 방문 테이블 분리, 노쇼 관리, **정비 기록 무효 처리** 등 | 상세 기획안 13장 (동의 이력은 V7로 만듦, 4.8) |
| P2 확장 (V8) | `shop` 칼럼 6개, 사업장정보·운영시간 표 `shop_business_hours`·`shop_closure`·`shop_change_log` | 4.6. P2-E1 사업장정보·운영시간·임시 휴무(D-101 ③④⑤, chagok-backend#232·#254). `shop.brn` UNIQUE는 더하지 않음(중복 금지는 서버 검사, D-104·chagok-docs#349). V11에서 생성 칼럼 `brn_key` + UNIQUE로 DB 보장을 더함(3.2) |

### 4.1 `maintenance_record_revision` — 정비 기록 수정 이력 (P0-나머지, V2, D-55)

수정할 때마다 1행. 수정 후 값은 다음 이력의 `prev_*` 또는 현재 기록이다.

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | |
| record_id | BIGINT | NOT NULL, FK (shop_id, record_id) → maintenance_record(shop_id, id) | 복합 FK (5.1) |
| revision_no | INT | NOT NULL | 기록별 1부터 |
| changed_by_staff_id | BIGINT | NOT NULL, FK → staff.id | 수정자. 토큰의 계정이라 단일 FK |
| reason | VARCHAR(200) | NULL | 수정 사유(선택) |
| prev_record_date | DATE | NOT NULL | 수정 전 값 |
| prev_mileage | INT | NULL | 수정 전 값 |
| prev_record_type | VARCHAR(20) | NOT NULL | 수정 전 값 |
| prev_service_item_id | BIGINT | NOT NULL | 수정 전 값 |
| prev_inspect_result | VARCHAR(20) | NULL | 수정 전 값 |
| prev_memo | VARCHAR(200) | NULL | 수정 전 값 |
| prev_staff_id | BIGINT | NOT NULL | 수정 전 담당 정비사 |
| created_at | DATETIME | NOT NULL | 수정 시각 |

- UNIQUE(record_id, revision_no), 인덱스 (shop_id, record_id) — `record_id` 복합 FK 인덱스, (changed_by_staff_id) — 수정자 FK 인덱스. 이름을 붙여 명시한다(6.1, 6.4).
- 스냅샷 칼럼 `prev_service_item_id`·`prev_staff_id`에는 FK를 걸지 않는다. 이미 복합 FK가 걸린 원본 행(`maintenance_record`)에서 복사한 값이고, `service_item`·`staff`는 삭제하지 않는다(5.1 "불필요한 제약을 늘리지 않음").

### 4.2 `reservation_revision` — 예약 정정·재배정 이력 (P0-나머지, V2, D-53)

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | |
| reservation_id | BIGINT | NOT NULL, FK (shop_id, reservation_id) → reservation(shop_id, id) | 복합 FK (5.1) |
| kind | VARCHAR(20) | NOT NULL, CHECK IN ('STATUS','MEMO','ASSIGNEE') | 상태 정정·메모 정정·담당 재배정 |
| changed_by_staff_id | BIGINT | NOT NULL, FK → staff.id | 토큰의 계정이라 단일 FK |
| reason | VARCHAR(200) | NULL | 사유. 당일 재배정은 서버가 필수로 요구 |
| prev_status, new_status | VARCHAR(20) | NULL | `kind`가 해당하는 것만 채움 |
| prev_memo, new_memo | VARCHAR(200) | NULL | 〃 |
| prev_assignee_id, new_assignee_id | BIGINT | NULL | 〃 |
| created_at | DATETIME | NOT NULL | |

- 인덱스: (shop_id, reservation_id, created_at) — `reservation_id` 복합 FK 인덱스이자 API 41 이력 목록(시간순) 조회용, (changed_by_staff_id) — 수정자 FK 인덱스. 이름은 6.4.
- 번호 칼럼(`revision_no`)은 두지 않는다. 순서는 `created_at`, 같으면 `id`(API 41 응답에 번호 없음).
- CHECK: `kind` 값(`ck_reservation_revision_kind`), `kind = 'STATUS'`이면 `prev_status`·`new_status` NOT NULL, `kind = 'ASSIGNEE'`이면 `prev_assignee_id`·`new_assignee_id` NOT NULL(예약의 `status`·`assignee_staff_id`가 NOT NULL이라 이전·이후 값이 항상 있음). `kind = 'MEMO'`는 이전 메모가 NULL일 수 있어 CHECK로 막지 않고 서버가 검증한다. 다른 `kind`의 칼럼이 NULL인지도 서버가 검증한다.
- 스냅샷 칼럼 `prev_assignee_id`·`new_assignee_id`에는 FK를 걸지 않는다(4.1과 같은 이유. 새 담당은 예약 변경 때 `reservation`의 복합 FK로 이미 검사됨).

### 4.3 `contact_log` — 연락 기록 (P1, V3, D-59)

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | |
| customer_id | BIGINT | NOT NULL, FK (shop_id, customer_id) → customer(shop_id, id) | 복합 FK (5.1) |
| result | VARCHAR(20) | NOT NULL, `CHECK IN ('RESERVED','ABSENT','ALREADY_DONE','CONTACTED','WRONG_NUMBER','REFUSED')` | 예약함·부재·이미 정비함·연락함·번호 오류·연락 거부 |
| memo | VARCHAR(200) | NULL | |
| contacted_at | DATETIME | NOT NULL | 연락 결과를 기록한 시각(서버 `Clock`) |
| staff_id | BIGINT | NOT NULL, FK → staff.id | 기록한 계정. 토큰의 계정이라 단일 FK |
| created_at | DATETIME | NOT NULL | |

- 인덱스: (shop_id, customer_id, contacted_at) — 복합 FK 인덱스이자 "연락함(날짜)" 꼬리표 조회용, (staff_id). (V10) (shop_id, contacted_at) `idx_contact_log_shop_id_contacted_at` — 운영분석 기간별 연락 기록(정렬 없이 기간만 읽음).
- (V8) UNIQUE(shop_id, id)(`uk_contact_log_shop_id_id`): 예약 → 연락 복합 FK의 부모 키(3.8 `contact_log_id`, 5.1).
- 수정·삭제하지 않는다. `updated_at` 없음. 단 고객을 익명화할 때(08 49)는 그 고객의 `memo`만 비운다(PM 답, chagok-backend#155). "연락함" 꼬리표는 `contacted_at`이 30일 이내인 가장 최근 기록으로 계산한다(저장하지 않음).
- 연락 기록이 있는 고객은 이력이 있는 고객이라 삭제(08 45)할 수 없다. FK가 `RESTRICT`라 지우면 500이므로 서버가 먼저 409 `HAS_HISTORY`로 막는다(chagok-docs#282, 1장). 비활성 고객에게도 기록할 수 있고 익명화한 고객에게는 기록하지 않는다(08 8.3). 익명화 때 `memo`는 비우고 나머지 칼럼은 그대로 둔다(PM 답, chagok-backend#155, 2026-12-01). 정비 기록·예약의 메모는 보존한다.

### 4.4 `terms_agreement` — 서비스 이용약관 동의 기록 (P1, V3, D-61)

사장이 정비소를 대표해 서비스 이용약관에 동의한 기록(D-61 A08). 최소 기록만 둔다(전자서명·다중 동의·약관 본문 저장 없음). 표·칼럼 이름과 타입은 DB 담당자가 확정했다(2026-11-30, 아래 결정 표). 약관 버전 값의 형식은 약관 전문을 확정할 때 정한다(04 F-AUTH-04).

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | 동의한 정비소 (I-1) |
| staff_id | BIGINT | NOT NULL, FK → staff.id | 동의한 사장. 토큰의 계정이라 단일 FK (5.1 원칙, `created_by_staff_id`와 같음) |
| terms_version | VARCHAR(20) | NOT NULL | 동의한 약관 버전(서버 설정의 현재 버전, 08 52) |
| accepted_at | DATETIME | NOT NULL | 동의 시각 (서버 `Clock`) |
| created_at | DATETIME | NOT NULL | |

- UNIQUE(shop_id, terms_version): 같은 정비소·같은 버전은 1건. 52를 다시 보내면 새로 넣지 않는다. 이 인덱스가 `shop_id` FK 인덱스를 겸한다. `staff_id` FK 인덱스는 따로.
- 수정·삭제하지 않는다(`updated_at` 없음). 정비사 행은 없다(정비사에게는 필수 동의가 없음).
- 판정: 사장 요청 때 "그 정비소에 현재 버전 행이 있는가"(08 0.6 4번).

**DB 담당자 결정 (2026-11-30, 담당 softy20, 승인 godgeul-glitch, chagok-backend#134 이슈 댓글)**

| # | 검토한 것 | 결정 |
|---|---|---|
| 1 | 표·칼럼 이름, `terms_version` 길이 | 이름은 이 절 그대로. `terms_version`은 `VARCHAR(20) NOT NULL`. 다른 짧은 코드·번호 칼럼(`role`·`status`·`phone` 등)과 같은 길이다. 버전 형식은 약관 전문 확정 때(04 F-AUTH-04) |
| 2 | V3에 넣을지, 별도 버전으로 둘지 | **V3에 함께 넣는다.** 별도 버전으로 빼면 V4 추가와 마이그레이션 테스트 재수정이 생기고, P1 스키마를 한 파일로 준비한다는 V3의 목적과 맞지 않는다 |
| 3 | `staff_id`를 단일 FK로 둘지, 복합 FK로 둘지 | **단일 FK** `staff_id → staff.id`. 값이 모두 토큰에서 오므로 07 5.1 원칙을 따른다(복합 FK를 쓰면 I-2 대상이 됨) |
| 4 | 시연 시드에 시연 정비소(A·B)의 동의 행을 넣을지 | **넣지 않는다**(A안). P1 이후 시연 사장 계정은 첫 로그인에서 약관 동의 화면을 한 번 거친다. V3 PR은 시드를 바꾸지 않는다. **2026-12-07 변경(담당자 결정, chagok-backend#259): 고객 데이터가 있는 A·B는 동의 행을 시드에 넣어 약관 단계를 건너뛰고, 최초 로그인(비밀번호 변경 → 약관 동의 → 사업장 필수정보) 시험은 정비소 C(7.1)가 맡는다** |
| 5 | 검증 체크리스트 | V3 PR(chagok-backend#134)에서 6.3 형식으로: 빈 DB 새 설치(V1→V3)·같은 DB 재실행(Flyway validate), UNIQUE·FK·NOT NULL 위반 INSERT 실패 |

### 4.5 재고 — `part`·`stock_movement`·`maintenance_part_usage` (P2-E4, V8, D-101 ①)

P2 확장 E4의 정비소 **내부** 재고관리 표다(PM 승인 chagok-docs#315 issuecomment-7371973194·정정 7372049685, 계약 chagok-docs#335 issuecomment-7396500191·빈칸 확정 issuecomment-7397530498). 마이그레이션은 P2 확장 스키마 한 파일 `V8__p2_expansion_schema.sql`의 1)절(chagok-backend#254, 번호·스키마는 DB 담당 승인)이고, API는 08 8.13(75~84). 75~82는 `part`·`stock_movement`만 쓰고 `maintenance_part_usage`는 08 12의 `parts`·83·84(정비 사용 차감·보정)가 쓴다 — 표는 V8에 먼저 만들었다.

- **금액 칼럼은 없다**(매입 단가·재고 자산금액·금액 회전율, D-98 「부품 원가 Non-goal」·D-101 ② 제외). 외부 공급업체 주문·결제·자동 발주·자동 재고 조정도 없다(00 Non-goal). 수량은 사람이 남긴 입출고와 정비 사용으로만 바뀐다.
- 수량은 `DECIMAL(10,2)`, 0 ~ 99,999.99. 단위 `EA`(개)는 정수만, `L`(리터)는 소수 둘째 자리까지 — 단위별 검사는 서버가 한다(DB는 범위만). **단위가 다른 부품의 수량은 합산하지 않는다.**
- 재고 상태(품절 `OUT`·부족 `LOW`·정상 `OK`)는 **저장하지 않고** 조회 때 계산한다(1장, 08 0.4).
- `created_at`·`updated_at`은 1장 규칙대로 서버가 넣고 DB `DEFAULT`가 없다. `version`만 기본 0.

#### `part` — 부품 마스터·현재고

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | (I-1) |
| part_no | VARCHAR(40) | NOT NULL, UNIQUE(shop_id, part_no) | 품번. 앞뒤 공백을 지워 저장. 정비소 안에서 **대소문자 무시** 중복 금지 — UNIQUE도 utf8mb4 기본 콜레이션으로 비교한다(08 77·78 409 `CONFLICT`) |
| name | VARCHAR(50) | NOT NULL | 부품 이름 |
| category | VARCHAR(20) | NOT NULL, CHECK IN ('OIL','FILTER','BRAKE','ELECTRIC','IGNITION','TIRE','CONSUMABLE','ETC') | 분류 코드(정해진 목록, 자유 입력 아님. 08 0.4) |
| manufacturer | VARCHAR(50) | NULL | 제조사 |
| spec | VARCHAR(100) | NULL | 규격 |
| unit | VARCHAR(5) | NOT NULL, CHECK IN ('EA','L') | 단위. 만든 뒤 바꾸지 않는다(08 78) |
| current_quantity | DECIMAL(10,2) | NOT NULL, CHECK 0 ~ 99999.99 | 현재고. `stock_movement`를 남기는 변경으로만 바뀐다. `≥ 0`은 마지막 방어선이고 서버가 행을 잠근 뒤 먼저 409 `INSUFFICIENT_STOCK`으로 막는다 |
| safety_quantity | DECIMAL(10,2) | NOT NULL, CHECK 0 ~ 99999.99 | 안전재고. 0이면 「부족」 판정이 없다 |
| location | VARCHAR(50) | NULL | 보관 위치 |
| supplier_name | VARCHAR(50) | NULL | 공급업체 이름(글자만. 주문·연동 없음) |
| last_in_at | DATETIME | NULL | 마지막 입고 시각. 구매 입고·반품 입고 때만 바뀐다. 최초 재고가 0보다 크면 등록 시각, 0이면 NULL. 실사 조정·정비 보정으로 늘어도 바꾸지 않는다 |
| last_used_at | DATETIME | NULL | 마지막 정비 사용 시각. 08 12·84의 `STOCK` 사용으로 재고가 줄 때만 바뀐다(되돌림은 그대로). 정비 사용이 없으면 NULL |
| active | BOOLEAN | NOT NULL DEFAULT TRUE | 사용 안 함(08 79)·다시 쓰기(80). 삭제는 없다 |
| version | INT | NOT NULL DEFAULT 0 | `@Version`. **사람이 바꾸는 것(08 78~81)에만 오른다.** 08 12·84의 정비 차감·보정은 올리지 않고 행 잠금으로만 순서를 지킨다(계약 확정값 4) |
| created_at | DATETIME | NOT NULL | |
| updated_at | DATETIME | NOT NULL | |

- 제약 이름: `uk_part_shop_id_id`(UNIQUE(shop_id, id) — 복합 FK 부모 키이자 `shop_id` FK 인덱스 겸용), `uk_part_shop_id_part_no`, `ck_part_category`, `ck_part_unit`, `ck_part_current_quantity`, `ck_part_safety_quantity`, `fk_part_shop`.
- 인덱스: (shop_id, name) `idx_part_shop_id_name` — 08 75 목록(이름순).
- 동시에 같은 품번이 들어와 `uk_part_shop_id_part_no`에 걸리면 서버가 409 `CONFLICT`로 바꾼다(사용자가 고칠 수 있는 유일 제약, 08 0.3).

#### `stock_movement` — 재고 이동 이력 (추가만)

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | |
| part_id | BIGINT | NOT NULL, FK (shop_id, part_id) → part(shop_id, id) | 복합 FK (5.1) |
| type | VARCHAR(30) | NOT NULL, CHECK IN ('INITIAL','PURCHASE_IN','RETURN_IN','DISPOSE','SUPPLIER_RETURN','STOCKTAKE','MAINTENANCE_OUT','MAINTENANCE_CORRECTION') | 이동 유형(08 0.4). `MAINTENANCE_*`는 08 12·84가 남긴다 |
| delta | DECIMAL(10,2) | NOT NULL | 증감 = after − before. 줄면 음수, 현재고와 같은 실사 조정은 0 |
| before_quantity | DECIMAL(10,2) | NOT NULL, CHECK ≥ 0 | 바뀌기 전 현재고 |
| after_quantity | DECIMAL(10,2) | NOT NULL, CHECK ≥ 0, CHECK after = before + delta | 바뀐 뒤 현재고 |
| staff_id | BIGINT | NOT NULL, FK → staff.id | 기록한 계정. 토큰의 계정이라 단일 FK(5.1 원칙, `contact_log.staff_id`와 같음) |
| vehicle_id | BIGINT | NULL, FK (shop_id, vehicle_id) → vehicle(shop_id, id) | 정비 사용(`MAINTENANCE_*`, 08 12·84)일 때만 채운다. 조건 CHECK는 없고 서버가 지킨다 |
| visit_key | CHAR(36) | NULL | 〃 (`maintenance_record.visit_key`와 같은 값, FK 없음) |
| memo | VARCHAR(200) | NULL | |
| created_at | DATETIME | NOT NULL | 기록 시각. 08 82 기간(`from`·`to`)의 기준 |

- 제약 이름: `ck_stock_movement_type`, `ck_stock_movement_after`, `ck_stock_movement_quantity`(before·after ≥ 0), `fk_stock_movement_shop`, `fk_stock_movement_part`, `fk_stock_movement_vehicle`, `fk_stock_movement_staff`.
- 인덱스: (shop_id, part_id, created_at) `idx_stock_movement_shop_id_part_id_created_at` — `part` 복합 FK 인덱스이자 08 82 이력 조회용, (shop_id, vehicle_id) `idx_stock_movement_shop_id_vehicle_id` — `vehicle` 복합 FK 인덱스, (staff_id) `idx_stock_movement_staff_id`.
- **수정·삭제하지 않는다**(`updated_at` 없음). 모든 현재고 변경은 이 표에 한 줄을 남긴다. 부품 등록(08 77)은 최초 재고가 0이어도 `INITIAL` 한 줄(0 → 최초 재고)을 남긴다(이력의 시작).

#### `maintenance_part_usage` — 방문에 쓴 부품 (08 12·83·84가 씀)

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | |
| vehicle_id | BIGINT | NOT NULL, FK (shop_id, vehicle_id) → vehicle(shop_id, id) | 방문한 차량. 복합 FK (5.1) |
| visit_key | CHAR(36) | NOT NULL | 방문(`maintenance_record.visit_key`). FK 없음 |
| part_id | BIGINT | NOT NULL, FK (shop_id, part_id) → part(shop_id, id) | 복합 FK (5.1) |
| quantity | DECIMAL(10,2) | NOT NULL, CHECK 0 < quantity ≤ 99999.99 | 쓴 수량 |
| source | VARCHAR(20) | NOT NULL, CHECK IN ('STOCK','EXTERNAL','CUSTOMER') | 정비소 재고·외부 구매·고객 지참. **`STOCK`만 현재고를 줄인다** |
| created_at | DATETIME | NOT NULL | |
| updated_at | DATETIME | NOT NULL | |

- 제약 이름: `uk_maintenance_part_usage_shop_id_visit_key_part_id`(UNIQUE(shop_id, visit_key, part_id) — 같은 방문에 같은 부품은 한 줄, (shop_id, visit_key) 조회 인덱스 겸용), `ck_maintenance_part_usage_source`, `ck_maintenance_part_usage_quantity`, `fk_maintenance_part_usage_shop`, `fk_maintenance_part_usage_part`, `fk_maintenance_part_usage_vehicle`.
- 인덱스: (shop_id, part_id) `idx_maintenance_part_usage_shop_id_part_id`, (shop_id, vehicle_id) `idx_maintenance_part_usage_shop_id_vehicle_id` — 각 복합 FK 인덱스.
- 08 75~82는 이 표를 읽거나 쓰지 않는다. 12의 `parts`·83·84가 읽고 쓴다(08 8.13). `STOCK` 줄마다 `stock_movement`가 한 줄 남는다(`MAINTENANCE_OUT` 12, `MAINTENANCE_CORRECTION` 84).

### 4.6 사업장정보·운영시간 — `shop` 칼럼 6개·`shop_business_hours`·`shop_closure`·`shop_change_log` (P2-E1, V8, D-101 ③④⑤)

P2 확장 E1의 사장이 채우는 사업장정보·운영시간·임시 휴무 표다(PM 승인 chagok-docs#315 정정 issuecomment-7372049685 ③④⑤, 계약 chagok-docs#335 issuecomment-7382745373·제안 기본값 issuecomment-7396755488·❓ 정리 issuecomment-7399583991). 마이그레이션은 P2 확장 스키마 한 파일 `V8__p2_expansion_schema.sql`의 2)절(chagok-backend#254, 번호·스키마는 DB 담당 softy20 승인)이고, API는 08 8.14(67~73)·03 `shopProfileRequired`·0.6 5번·16·19.

- **두 version은 따로 센다**(`profile_version`·`hours_version`). 사업장정보 저장(08 68)과 운영시간 저장(70)이 서로를 409로 막지 않게 한다. 서버는 `shop` 행을 잠근 뒤(`SELECT … FOR UPDATE`) 비교·증가하므로 JPA `@Version`을 쓰지 않는다.
- **기존 정비소 값을 채우지 않는다.** 새 칼럼은 NULL이고 08 67 `missingFields`에 「누락」으로 보인다(값을 지어내지 않음, 계약 1장). V2 이전 정비소의 `brn`·`shop_address` 빈 문자열 `''`도 누락이다(3.2). 시연 시드의 완료 상태는 `db/seed`에서 DB 담당이 맞춘다.
- `shop.brn` UNIQUE는 더하지 않는다. 사업자등록번호 중복 금지는 D-104(chagok-docs#349)의 서버 검사(앱 검사)로 32·54·68이 같다(3.2). 동시 요청 한계는 V11의 `brn_key` UNIQUE가 막는다(3.2).
- `created_at`·`updated_at`은 1장 규칙대로 서버가 넣고 DB `DEFAULT`가 없다. version만 기본 0.

#### `shop` 추가 칼럼 (V8)

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| owner_name | VARCHAR(30) | NULL | 대표자 성명(08 68). V8 이전 정비소는 NULL — 누락 |
| owner_phone | VARCHAR(20) | NULL | 대표자 전화번호(08 68). 08 67에서 사장에게만 준다. 변경 이력에는 값 대신 「변경됨」만 남긴다(아래 `shop_change_log`) |
| profile_version | INT | NOT NULL DEFAULT 0 | 사업장정보 version. 08 68과 관리자 54(D-104, 53이 주는 값)가 비교하고 저장마다 1 올린다. 두 API가 같은 값을 쓴다 |
| hours_version | INT | NOT NULL DEFAULT 0 | 운영시간 version. 08 70이 비교하고 저장마다 1 올린다. 임시 휴무(71·72)는 올리지 않는다 |
| hours_effective_from | DATE | NULL | 운영시간을 처음 저장한 날(08 70, 서울 날짜). 한 번 채우면 바꾸지 않는다(과거 소급 없음). NULL이면 운영시간 미설정 |
| profile_completed_at | DATETIME | NULL | 필수정보(68의 6칸 + 7개 요일) 완료 시각. 68·70 저장 때 모두 찼으면 한 번 남기고 지우지 않는다(필수 칸은 비울 수 없다). NULL이면 08 0.6 5번·03 `shopProfileRequired = true`(사장) |

#### `shop_business_hours` — 요일별 운영시간

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | (I-1) |
| weekday | VARCHAR(10) | NOT NULL, CHECK IN ('MONDAY','TUESDAY','WEDNESDAY','THURSDAY','FRIDAY','SATURDAY','SUNDAY') | 요일(08 0.4) |
| closed | BOOLEAN | NOT NULL | 정기 휴무 |
| open_time, close_time | TIME | NULL | 여는·닫는 시각. 휴무면 둘 다 NULL, 아니면 둘 다 NOT NULL이고 `open_time < close_time`(자정 넘김 없음) |
| break_start, break_end | TIME | NULL | 휴게. 둘 다 있거나 둘 다 없고, 있으면 `open_time ≤ break_start < break_end ≤ close_time` |
| created_at | DATETIME | NOT NULL | |
| updated_at | DATETIME | NOT NULL | |

- 제약 이름: `uk_shop_business_hours_shop_id_weekday`(UNIQUE(shop_id, weekday) — 요일 하나에 한 행, `shop_id` FK 인덱스 겸용), `ck_shop_business_hours_weekday`, `ck_shop_business_hours_times`(위 휴무·시각 순서·휴게 규칙), `ck_shop_business_hours_half_hour`(분 0·30, 초 0), `ck_shop_business_hours_range`(네 시각 모두 00:00~23:30. `TIME`은 24:00:00·음수도 받으므로 하루 안으로 묶는다, softy20 리뷰), `fk_shop_business_hours_shop`.
- 정비소마다 **0행(운영시간 미설정) 또는 7행**이다. 08 70이 7행을 한 번에 저장하고(있으면 고침) 지우지 않는다. 24:00과 자정 넘김은 없다(마지막 값 23:30, 제안 기본값 1).
- CHECK는 마지막 방어선이고 서버가 먼저 400으로 막는다(08 70). 위반이 실제로 나면 0.3대로 500이다.

#### `shop_closure` — 임시 휴무일

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | (I-1) |
| closure_date | DATE | NOT NULL, UNIQUE(shop_id, closure_date) | 쉬는 날 |
| reason | VARCHAR(50) | NULL | 사유(선택). 앞뒤 공백을 지우고, 비면 NULL |
| created_at | DATETIME | NOT NULL | |

- 제약 이름: `uk_shop_closure_shop_id_closure_date`(`shop_id` FK 인덱스 겸용), `fk_shop_closure_shop`.
- **고치지 않는다**(`updated_at` 없음). 추가(08 71)와 오늘 이후 날짜의 삭제(72)만 있다. 지난 날짜 행은 지우지 않고 남기며, 69 목록과 16·19·70·71의 판정은 오늘 이후 행만 읽는다.
- 같은 날짜는 서버가 `shop` 행을 잠근 뒤 먼저 확인해 409 `CONFLICT`로 막는다(08 71). UNIQUE는 마지막 방어선이다.

#### `shop_change_log` — 사업장정보·운영시간 변경 이력 (추가만)

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | (I-1) |
| actor_type | VARCHAR(10) | NOT NULL, CHECK IN ('STAFF','ADMIN') | 바꾼 쪽: 직원·서비스 관리자 |
| actor_id | BIGINT | NOT NULL, **FK 없음** | `actor_type`이 `STAFF`면 `staff.id`, `ADMIN`이면 `platform_admin.id`(토큰의 계정) |
| field | VARCHAR(30) | NOT NULL | 바뀐 칸 이름(아래) |
| before_value | VARCHAR(200) | NULL | 바뀌기 전 값 |
| after_value | VARCHAR(200) | NULL | 바뀐 뒤 값 |
| created_at | DATETIME | NOT NULL | 바꾼 시각 |

- 제약 이름: `ck_shop_change_log_actor_type`, `fk_shop_change_log_shop`. 인덱스: (shop_id, created_at) `idx_shop_change_log_shop_id_created_at` — `shop_id` FK 인덱스이자 정비소별 시간순.
- **`actor_id`에 FK를 두지 않는다**: 직원·서비스 관리자 두 표를 가리키는 다형 칼럼이라 FK 하나로 걸 수 없고 `actor_type`으로 구분한다(V8 2)절 규칙, DB 담당 softy20 승인 chagok-backend#254). 값은 토큰의 계정에서만 온다(5.1).
- **수정·삭제하지 않는다**(`updated_at` 없음). 값이 같은 칸은 남기지 않는다. 저장과 같은 트랜잭션이라 저장이 실패하면 이력도 남지 않는다.
- 남기는 칸 (chagok-backend#249 구현):
  - 08 68: `name`·`phone`·`ownerName`·`shopAddress`는 값 그대로. **`ownerPhone`·`brn`은 `before_value` NULL·`after_value` 「변경됨」**(값을 저장하지 않음, 사용자 결정 2026-12-04, chagok-docs#335 issuecomment-7403963857). 사업자등록번호를 바꿨으면 `brnCheck`(before NULL, after `ACTIVE`·`UNCHECKED` — 상태 미확인도 남김, ❓2 결정 issuecomment-7399583991).
  - 08 70: 바뀐 요일마다 `businessHours.MONDAY` 등. 값은 「휴무」·「09:00-18:00」·「09:00-18:00 휴게 12:00-13:00」(처음 저장이면 before NULL). **08 58 `businessHours`가 이 값으로 지난 날짜의 그날 운영시간을 되살린다** — 형식을 바꾸면 58도 함께 고친다(읽지 못한 값은 「모름」, chagok-backend#233).
  - 08 71·72: `closure`. 값은 「2026-11-26 사유」(사유가 없으면 날짜만). 추가는 before NULL, 삭제는 after NULL.
  - 관리자 54(`actor_type = 'ADMIN'`, `actor_id` = 토큰의 `platform_admin.id`, D-104): 바뀐 칸마다 `name`·`phone`·`shopAddress`는 값 그대로, `brn`은 68과 같이 before NULL·after 「변경됨」. 54는 상태조회를 하지 않으므로 `brnCheck`는 남기지 않는다.
- **조회 API는 없다**(대표자 연락처가 들어 있어 열람 범위를 정할 때 따로, 계약 4장). 서버 로그에도 값을 남기지 않는다.

### 4.7 `message_template` — 문자 템플릿 (P2-A2, V6, D-96)

정비소가 유형별로 고쳐 쓰는 문자 본문이다(계약 chagok-docs#323, API 08 8.15 62~65). 마이그레이션은 `V6__p2_message_template.sql`(chagok-backend#207, PR #237). 행이 없으면 서버 코드의 기본 문장을 쓴다 — 기본 행을 넣지 않고 시연 시드에도 행이 없다.

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | (I-1) |
| type | VARCHAR(30) | NOT NULL, CHECK IN ('CYCLE') | 유형(08 0.4). 지금 `CYCLE` 하나. 유형이 늘면 새 버전 파일로 CHECK를 바꾼다 |
| body | VARCHAR(500) | NOT NULL | 본문. 1~500자·변수 규칙은 서버가 먼저 검증한다(08 63). DB 길이는 마지막 방어선 |
| version | INT | NOT NULL DEFAULT 0 | 동시 수정 확인용(08 63) |
| updated_by_staff_id | BIGINT | NOT NULL, FK → staff.id | 마지막으로 저장한 계정. 토큰의 계정이라 단일 FK |
| created_at | DATETIME | NOT NULL | |
| updated_at | DATETIME | NOT NULL | |

- 제약 이름: `uk_message_template_shop_id_type`(UNIQUE(shop_id, type) — 정비소·유형마다 한 행, `shop_id` FK 인덱스 겸용. 첫 저장 두 건이 겹치면 서버가 이 이름의 위반을 409로 바꾼다, 08 63), `ck_message_template_type`, `fk_message_template_shop`, `fk_message_template_staff`. 인덱스: (updated_by_staff_id) `idx_message_template_updated_by_staff_id`.
- 64(기본 문장으로 되돌리기)는 행을 지운다. 수신거부 안내 줄은 본문에 저장하지 않는다(서버가 붙임, D-81).
- `created_at`·`updated_at`은 1장 규칙대로 서버가 넣고 DB `DEFAULT`가 없다. `version`만 기본 0.

### 4.8 `customer_consent_history` — 안내 수신 동의·철회 이력 (P2-B5, V7, D-96)

고객 동의 값이 켜지거나 꺼질 때마다 1행이다(계약 chagok-docs#323, API 08 8.16 66). 마이그레이션은 `V7__p2_customer_consent_history.sql`(chagok-backend#210, PR #238).

| 컬럼 | 타입 | 제약 | 설명 |
|---|---|---|---|
| id | BIGINT | PK | |
| shop_id | BIGINT | NOT NULL, FK → shop.id | (I-1) |
| customer_id | BIGINT | NOT NULL, FK (shop_id, customer_id) → customer(shop_id, id) | 복합 FK (5.1) |
| consent | BOOLEAN | NOT NULL | 바뀐 **뒤**의 동의 값 |
| changed_at | DATETIME | NOT NULL | 바뀐 시각(서버 `Clock`, DB `DEFAULT` 없음) |
| changed_by_staff_id | BIGINT | NOT NULL, FK → staff.id | 바꾼 계정. 토큰의 계정이라 단일 FK |
| source | VARCHAR(20) | NOT NULL, CHECK IN ('REGISTER','UPDATE','ANONYMIZE') | 계기: 등록(08 06)·수정(22)·익명화(49) (08 0.4) |

- 제약 이름: `ck_customer_consent_history_source`, `fk_customer_consent_history_shop`, `fk_customer_consent_history_customer`, `fk_customer_consent_history_staff`. 인덱스: (shop_id, customer_id, changed_at) `idx_customer_consent_history_shop_id_customer_id_changed_at` — 복합 FK 인덱스이자 고객 한 명의 이력 최신순 조회용(08 66, `shop_id` FK 인덱스 겸용), (changed_by_staff_id) `idx_customer_consent_history_changed_by_staff_id`.
- 남기는 때: 06 등록 때 1행, 22에서 동의 값이 실제로 바뀔 때 1행, 49 익명화 때 동의가 켜져 있었으면 철회 1행. 고객 저장과 같은 트랜잭션이다.
- **수정·삭제하지 않는다.** `created_at`·`updated_at`이 없고 시각은 `changed_at` 하나다. V7 이전 고객의 이력은 채우지 않는다(기록 시작 전 변경은 알 수 없음). 시연 시드에도 행이 없다.

## 5. 격리 규칙 (I-xx)

| ID | 규칙 | 지키는 곳 |
|---|---|---|
| I-1 | 정비소 데이터 테이블은 모두 `shop_id NOT NULL` | 이 문서, 마이그레이션 |
| I-2 | 자식의 `shop_id`는 부모의 `shop_id`와 같다 (차량↔고객, 기록·예약↔차량, 기록·예약 목적↔정비 항목, 예약 목적↔예약, 예약 담당·기록 담당↔정비사, V2부터 이력↔기록·예약, V7부터 동의 이력↔고객, V8부터 재고 이동·사용 기록↔부품·차량) | ① 서버: 저장 전 `getOwned(shopId, id)`로 부모를 먼저 찾아서 그 `shop_id`를 씀 ② DB: 복합 FK (5.1, V1 검증 6.3) |
| I-3 | 정비소 데이터 조회는 모두 토큰의 `shop_id` 조건을 건다. 요청 값의 `shop_id`는 쓰지 않는다 | Repository `…AndShopId`, X7·X8 |
| I-4 | 없거나 남의 것이면 같은 404 | `getOwned`, X1~X6·X12·X14·X15·X17 |
| I-5 | `platform_admin`에는 `shop_id`가 없고, 서비스 관리자 토큰으로는 정비소 테이블을 조회할 경로가 없다. 반대로 정비소 토큰은 서비스 관리자 API를 쓸 수 없다 | SecurityConfig, X9·X16·X18 |

### 5.1 정비소 간 참조 분석 (M1 결정 A)

자식 행이 다른 정비소의 부모를 가리킬 수 있는지 관계마다 본 결과다. "요청 값"이면 화면이 보낸 id라 남의 id가 들어올 수 있고, "토큰"이면 서버가 로그인 정보에서 넣으므로 들어올 수 없다.

| 관계 (자식 → 부모) | 부모 id 출처 | 서버 검증 | DB 제약 | 남의 것을 가리킬 때 |
|---|---|---|---|---|
| staff → shop | 시드 / P1 개설 | — | FK `shop_id` | — |
| customer → shop | 토큰 | — | FK `shop_id` | — |
| service_item → shop | 시드 / P1 개설 | — | FK `shop_id`, UNIQUE(shop_id, code) | — |
| vehicle → customer | 요청 값 (경로 `customerId`, API 08) | `getOwned` | **복합 FK** (shop_id, customer_id) | 404 (I-4. DB 쪽은 V1-3, API 쪽은 08 X17, D-63 B11) |
| maintenance_record → vehicle | 요청 값 (경로, API 12) | `getOwned` | **복합 FK** (shop_id, vehicle_id) | 404 (X5) |
| maintenance_record → service_item | 요청 값 (`records[].itemId`) | 그 정비소의 쓰는 항목인지 | **복합 FK** (shop_id, service_item_id) | 400 `INVALID_INPUT` (X11) |
| reservation → vehicle | 요청 값 (`vehicleId`, API 16) | `getOwned` | **복합 FK** (shop_id, vehicle_id) | 404 (X4) |
| reservation_item → reservation | 서버 (저장한 예약) | 16·19 안에서 같은 트랜잭션 | **복합 FK** (shop_id, reservation_id) | — |
| reservation_item → service_item | 요청 값 (`purpose.itemIds`) | 그 정비소의 쓰는 항목인지 | **복합 FK** (shop_id, service_item_id) | 400 `INVALID_INPUT` (X11) |
| reservation → contact_log (V8, `contact_log_id`) | 요청 값 (`contactLogId`, API 16) | 그 정비소 기록·이 차량 고객·`RESERVED`·아직 연결 안 됨(08 16) | **복합 FK** (shop_id, contact_log_id) | 400 `INVALID_INPUT` `field: contactLogId` (08 16) |
| reservation → staff (**담당**, `assignee_staff_id`) | P0-핵심: 토큰(서버가 등록자로 채움) / P0-나머지부터 **요청 값** (`assigneeId`, API 16·19) | P0-나머지부터: 그 정비소의 사장·정비사인지(비활성 제외는 `staff.active`가 생기는 P1부터) | **복합 FK** (shop_id, assignee_staff_id) | P0-핵심 구조상 없음 / P0-나머지부터 400 `INVALID_INPUT` (X13) |
| maintenance_record → staff (**담당**, `staff_id`) | P0-핵심: 토큰(저장한 계정) / P0-나머지부터 **요청 값** (`mechanicId`, API 12·37) | P0-나머지부터: 같음 | **복합 FK** (shop_id, staff_id) | P0-핵심 구조상 없음 / P0-나머지부터 400 `INVALID_INPUT` (X13) |
| reservation → staff (`created_by_staff_id`) | 토큰 | — | 단일 FK | 구조상 없음 |
| maintenance_record_revision → maintenance_record (V2) | 서버 (수정한 기록) | 37 안에서 같은 트랜잭션 | **복합 FK** (shop_id, record_id) | — |
| reservation_revision → reservation (V2) | 서버 | 19·40 안에서 같은 트랜잭션 | **복합 FK** (shop_id, reservation_id) | — |
| 이력 표의 `changed_by_staff_id` → staff (V2) | 토큰 | — | 단일 FK | 구조상 없음 |
| message_template → shop (V6) | 토큰 (08 62~65에 정비소 id 없음) | — | FK `shop_id`, UNIQUE(shop_id, type) | 구조상 없음 |
| message_template `updated_by_staff_id` → staff (V6) | 토큰 | — | 단일 FK | 구조상 없음 |
| customer_consent_history → customer (V7) | 서버 (06·22·49가 저장한 고객) | 06·22·49 안에서 같은 트랜잭션(22·49는 `getOwned`로 먼저 찾음) | **복합 FK** (shop_id, customer_id) | — |
| customer_consent_history `changed_by_staff_id` → staff (V7) | 토큰 | — | 단일 FK | 구조상 없음 |
| part → shop (V8) | 토큰 | — | FK `shop_id`, UNIQUE(shop_id, part_no) | — |
| stock_movement → part (V8) | 요청 값 (경로 `partId`, API 81. 77은 서버가 저장한 부품) | `getOwned`(81은 같은 조건으로 행을 잠가 읽음) | **복합 FK** (shop_id, part_id) | 404 (X15) |
| stock_movement → vehicle (V8) | 08 12·84(정비 사용)에서 채움 (75~82는 NULL) | 08 8.13 | **복합 FK** (shop_id, vehicle_id) | 404 (08 X15) |
| stock_movement → staff (`staff_id`, V8) | 토큰 | — | 단일 FK | 구조상 없음 |
| maintenance_part_usage → part·vehicle (V8) | 08 12·84의 요청 값 | 08 8.13 | **복합 FK** (shop_id, part_id)·(shop_id, vehicle_id) | 08 8.13 |
| shop → platform_admin | P1 서비스 관리자 토큰 | — | FK (NULL 허용) | 정비소 범위 밖 |
| shop_business_hours·shop_closure·shop_change_log → shop (V8, P2-E1) | 토큰 (08 68~72는 토큰의 `shopId`만, 경로·본문에 정비소 id 없음) | — | FK `shop_id` | 구조상 없음 (X8) |
| shop_change_log `actor_id` → staff·platform_admin (V8) | 토큰 | — | **FK 없음**(다형, 4.6) | 구조상 없음 |

- 복합 FK는 **V1에서 8개**(위 표의 기존 6개 + 담당 2개: reservation→staff, maintenance_record→staff), **V2 이후 10개**(이력 표 2개 추가)다. `created_by_staff_id`·`changed_by_staff_id`는 값이 토큰에서만 오므로 복합 FK를 더하지 않고 단일 FK로 둔다(불필요한 제약을 늘리지 않음).
- 복합 FK의 부모 쪽 UNIQUE(shop_id, id)는 **V1에서 customer·vehicle·service_item·reservation·staff 5개** 테이블에 있고, V2에서 maintenance_record가 더해져 6개가 된다. `id`가 PK라 값이 겹칠 일은 없고, FK가 참조할 키를 만드는 용도다.
- V3(P1)에서 `contact_log`가 복합 FK 1개(customer)를 더해 **11개**가 된다.
- V8(P2 확장)에서 `reservation → contact_log`(`contact_log_id`)가 복합 FK로 더해지고, 부모 키로 `contact_log`에 UNIQUE(shop_id, id)를 둔다(chagok-backend#254, DB 담당 리뷰). 재고 표의 복합 FK는 아래 재고 줄(4.5)에 있다.
- V8(P2 확장)의 사업장정보·운영시간 표(4.6)는 복합 FK를 더하지 않는다. 세 표 모두 `shop` 하나만 가리키고 값이 토큰에서만 오기 때문이다. `shop_change_log.actor_id`는 FK가 없다(4.6).
- 각 테이블의 `shop_id → shop.id` 단일 FK도 그대로 둔다(I-1). 복합 FK 인덱스가 `shop_id`로 시작하므로 인덱스가 늘지 않는다.
- V8(P2 확장)의 재고 표(4.5)는 복합 FK 4개(`stock_movement → part·vehicle`, `maintenance_part_usage → part·vehicle`)를 더하고, 부모 키로 `part`에 UNIQUE(shop_id, id)를 둔다(`vehicle`은 V1부터 있음). `stock_movement.staff_id`는 토큰의 계정이라 단일 FK다(chagok-backend#254). 그래서 복합 FK는 V3의 11개에 V7 `customer_consent_history → customer` 1개, V8 `reservation → contact_log` 1개와 재고 4개를 더해 **V8 뒤 17개**다(chagok-backend `V1InitMigrationTest`의 기대 목록과 같음).
- 서버 검증이 먼저다. 복합 FK 위반(MySQL 1452)이 실제로 나면 서버 검증이 빠진 버그이므로 500 `INTERNAL_ERROR`로 처리하고(트랜잭션 롤백), 404·409로 바꿔 숨기지 않는다(08 0.3).

## 6. 마이그레이션 계획 (Flyway)

| 버전 💡 | 단계 | 내용 |
|---|---|---|
| `V1__init.sql` | P0-핵심 (`기반` 이슈 B-3) | 9개 테이블, 제약, 인덱스 (6.1~6.3). `staff` UNIQUE(shop_id, id), `reservation.assignee_staff_id NOT NULL` + 복합 FK + 인덱스, `maintenance_record.staff_id` 복합 FK 포함(D-51·D-57) |
| `V2__p0_remaining.sql` | P0-나머지 | `inspect_result`(+ CHECK 2개), `reservation.status` CHECK에 `IN_PROGRESS`·`NO_SHOW`(`ck_reservation_status`를 지우고 다시 만듦), `customer.version`·`vehicle.version`(`INT NOT NULL DEFAULT 0`), `maintenance_record.updated_at`·`version`·`UNIQUE(shop_id, id)`, `maintenance_record_revision`, `reservation_revision`, `shop.brn`·`shop.shop_address`(`NOT NULL DEFAULT ''`, D-73, #122). **한 파일로**, DB 담당자가 P0-나머지 착수 때(M2 통합 검증 통과 후) 기능 이슈(12 백로그 19·24)보다 먼저 만든다 |
| `V3__p1_schema.sql` | P1 | `staff.active`, 연락 기록 `contact_log`(4.3), 약관 동의 기록 `terms_agreement`(4.4). 약관 동의 표를 V3에 넣기로 확정(2026-11-30). V3 이슈는 시연 시드를 바꾸지 않는다 (chagok-backend#134). 연락 기록 시드 행은 7.6(chagok-backend#138) |
| `V4__p1_d56_schema.sql` | P1 | `customer.status`(+ `ck_customer_status`)·`anonymized_at`(+ `status`와 묶는 `ck_customer_status_anonymized_at`), `vehicle.active`. 기존 행은 기본값(`ACTIVE`·`NULL`·`TRUE`)으로 채운다. 05 POL-46 시연 범위 검토 완료(2026-11-29) 뒤에 연다. V3를 먼저 머지하므로 같은 버전에 넣지 않는다. 인덱스는 더하지 않는다. 시연 시드는 바꾸지 않는다 (chagok-backend#153) |
| `V5__p1_reservation_canceled_at.sql` | P1-보완 | `reservation.canceled_at`(DATETIME NULL) + `ck_reservation_canceled_at_status`(3.8). 기존 행은 NULL, 기본값·인덱스 없음, 시연 시드 변경 없음(chagok-backend#224, #315 ㉑). V6부터는 P2(번호는 DB 담당 승인 순서) |
| `V6__p2_message_template.sql` (chagok-backend#207, PR #237) | P2 (A2) | 문자 템플릿 표 `message_template`(4.7) — UNIQUE(shop_id, type)·`ck_message_template_type`(`CYCLE`)·FK 2개·수정자 인덱스. 기본 행·시드 없음, 기존 표 변경 없음 |
| `V7__p2_customer_consent_history.sql` (chagok-backend#210, PR #238) | P2 (B5) | 동의 이력 표 `customer_consent_history`(4.8) — 고객 복합 FK 1개(5.1)·`ck_customer_consent_history_source`·인덱스 2개. 기존 고객 이력은 채우지 않음, 시드 변경 없음 |
| `V8__p2_expansion_schema.sql` (P2 확장 한 파일, chagok-backend#254) | P2 확장 | 사용자 결정(2026-12-04)으로 기능별 버전 대신 한 파일: 재고(part·stock_movement·maintenance_part_usage, #235), 사업장정보·운영시간(shop 칼럼 6개·shop_business_hours·shop_closure·shop_change_log, #232), 취소 사유·연락 연결(`reservation.cancel_reason`·`contact_log_id` + 복합 FK, `contact_log` UNIQUE(shop_id, id), 3.8·4.3·5.1, #233). 운영시간 시각은 00:00~23:30만(`ck_shop_business_hours_range`). DB 선행 PR, 번호·스키마는 DB 담당 승인 — 표 정의는 재고 4.5(chagok-docs#352), 사업장정보·운영시간 4.6(chagok-docs#353) |
| `V9__p2_reservation_slot_count.sql` (chagok-backend#264) | P2 | `reservation.slot_count`(TINYINT NOT NULL 기본 1) + `ck_reservation_slot_count`(1~4). 기존 행은 1이라 시드는 바꾸지 않는다(3.8). D-21 개정 승인 chagok-docs#315, DB 담당 승인 |
| `V10__db_study_query_indexes.sql` (chagok-backend#304, PR #306) | 품질(DB 개선 스터디 2회차, chagok-docs#388) | 조회 인덱스 4개: `reservation(shop_id, status, reserved_at)`·`maintenance_record(shop_id, record_date, service_item_id, record_type)`·`contact_log(shop_id, contacted_at)`·`customer(shop_id, created_at)`. 표마다 ALTER 한 문장, `ALGORITHM=INPLACE, LOCK=NONE`(쓰기를 막는 방식이 필요하면 바꾸지 않고 실패). 예약 179만·정비 212만 행에서 11.2초, 그동안 쓰기 막힘 없음. 인덱스 크기 증가는 PR 본문 |
| `V11__db_study_shop_brn_unique.sql` (chagok-backend#304) | 품질(D-104 DB 보장) | `shop.brn_key`(생성 칼럼 `NULLIF(brn, '')`, VIRTUAL) + `uk_shop_brn_key`(3.2). **기존 데이터에 같은 번호가 있으면 1062로 실패**한다. 적용 전 `SELECT NULLIF(REPLACE(REPLACE(brn,'-',''),' ',''), '') k, COUNT(*), GROUP_CONCAT(id) FROM shop GROUP BY k HAVING k IS NOT NULL AND COUNT(*) > 1;`(서버처럼 하이픈·공백을 뺀 숫자로 비교)와 `SELECT id, brn FROM shop WHERE brn <> '' AND brn NOT REGEXP '^[0-9]{10}$';`(하이픈이 남은 옛 행 — 있으면 숫자만으로 고친다)가 모두 0행이어야 한다. 실패하면 V10은 성공으로 남고 V11만 `success = 0`으로 남아 **서버가 기동하지 않는다**(54로 고칠 수 없음). 복구: 서버를 멈춘 채 위 두 쿼리에 걸린 행을 SQL `UPDATE shop SET brn = …`로 고쳐 0행으로 만든다(어느 번호가 맞는지는 서비스 관리자가 정함) → `flyway repair`로 실패 행을 정리(레포에 명령이 없어 Flyway CLI나 Java API로) → 다시 기동하면 V11·V12가 적용된다(최종 통합검증 A2 1회차 실험 DB에서 재현). SQL로 고치면 앱(54)을 거치지 않으므로 `shop_change_log` 행이 남지 않고 `profile_version`도 오르지 않는다. 고친 번호를 변경 이력에 손으로 남길지는 ❓ DB 담당이 정한다(docs#410) |
| `V12__db_study_drop_redundant_staff_index.sql` (chagok-backend#304) | 품질 | 겹친 `idx_staff_shop_id` 삭제(6.1 「단일 FK 인덱스」 문단). 되돌리기는 `ALTER TABLE staff ADD INDEX idx_staff_shop_id (shop_id);` |

D-51·D-57·D-58의 V1 변경은 V1 파일 자체에 반영한 뒤 머지됐다(chagok-backend#4, PR #5, 2026-11-23). V2도 `develop`에 머지됐다(chagok-backend#31, PR #92, 2026-11-26). 이미 머지된 마이그레이션은 고치지 않고, 바꿀 것은 다음 버전 파일로 더한다. 버전 번호를 정하는 규칙은 CONTRIBUTING 7장(07 ERD 행)이 원본이다. V10~V12는 실패해도 앞 버전이 남도록 파일을 나눴다(MySQL DDL은 문장 하나만 원자적).

마이그레이션은 `chagok-backend/src/main/resources/db/migration/`에만 두고 DB 담당자가 작성한다. 시연 데이터는 마이그레이션이 아니다(7장). 운영용 기본 기준표는 정비소를 만들 때 서버가 넣는다(P1, F-ADM-01).

### 6.1 V1 생성 순서와 이름 규칙

부모가 먼저 있어야 FK를 만들 수 있다. 복합 FK가 참조하는 UNIQUE(shop_id, id)는 부모의 `CREATE TABLE` 안에 둔다.

| 순서 | 테이블 | 먼저 있어야 하는 것 |
|---|---|---|
| 1 | platform_admin | — |
| 2 | shop | platform_admin |
| 3 | staff | shop (UNIQUE(shop_id, id)) |
| 4 | customer | shop |
| 5 | service_item | shop |
| 6 | vehicle | shop, customer (UNIQUE(shop_id, id)) |
| 7 | maintenance_record | shop, vehicle·service_item·staff (UNIQUE(shop_id, id)) |
| 8 | reservation | shop, vehicle·staff (UNIQUE(shop_id, id)) |
| 9 | reservation_item | shop, reservation·service_item (UNIQUE(shop_id, id)) |

- `ENGINE=InnoDB DEFAULT CHARSET=utf8mb4` (콜레이션은 MySQL 8 기본 `utf8mb4_0900_ai_ci`).
- 제약에 이름을 붙인다: `uk_{테이블}_{칼럼}`, `fk_{자식}_{부모}`, `ck_{테이블}_{칼럼}`, `idx_{테이블}_{칼럼}`. MySQL은 FK·CHECK 이름이 스키마 안에서 유일해야 하고, V2가 `ck_reservation_status`를 `DROP CHECK` 후 다시 만들어야 하므로 이름이 필요하다.
  - 칼럼이 여럿이면 `_`로 잇는다. 예: 인덱스 `idx_reservation_revision_shop_id_reservation_id_created_at`, CHECK `ck_reservation_revision_kind_status`·`ck_customer_status_anonymized_at`. 이 이름들은 규칙대로이므로 예외가 아니다.
  - 예외 ①: 규칙대로 지은 이름이 MySQL 식별자 최대 길이 64자를 넘으면 마이그레이션이 실패하므로 칼럼 이름을 줄인다(`shop_id` → `shop` 등). 칼럼 구성·순서는 바꾸지 않는다.
  - 예외 ②: 한 테이블이 같은 부모를 FK 두 개로 가리키면 `fk_{자식}_{부모}`가 겹친다(스키마 안에서 유일해야 함). 먼저 있던 FK는 규칙대로 두고(기존 FK 변경 최소화), 나중 FK는 `fk_{자식}_{역할}_{부모}`로 역할을 붙여 구분한다.
  - 예외로 지은 이름은 아래 표에 적는다.

    | 테이블 | 칼럼 (3장 그대로) | 규칙대로의 이름 | 실제 이름 |
    |---|---|---|---|
    | maintenance_record | (shop_id, vehicle_id, service_item_id, record_date) | `idx_maintenance_record_shop_id_vehicle_id_service_item_id_record_date` (69자) | `idx_maintenance_record_shop_vehicle_item_date` (45자) |
    | reservation | (shop_id, assignee_staff_id) → staff(shop_id, id) — 담당 정비사 복합 FK (D-51) | `fk_reservation_staff` (등록자 FK `created_by_staff_id → staff.id`와 겹침) | `fk_reservation_assignee_staff`. 등록자 FK는 `fk_reservation_staff` 그대로 |
- FK 칼럼 순서는 부모 키와 같게 `(shop_id, 부모_id)`. 자식 쪽 인덱스는 같은 순서로 시작해야 한다(3장 표의 인덱스가 그 역할). 인덱스를 따로 적지 않으면 MySQL이 이름 없는 인덱스를 만들므로 3장대로 명시한다.
- `staff.shop_id`, `shop.created_by_admin_id`, `reservation.created_by_staff_id`의 단일 FK 인덱스도 명시한다. (V12) `staff.shop_id`의 `idx_staff_shop_id`는 `uk_staff_shop_id_id(shop_id, id)`와 앞 칼럼이 같아 겹치므로 지웠다. FK는 그 UNIQUE 인덱스를 쓴다. `maintenance_record.staff_id`는 복합 FK라 `(shop_id, staff_id)` 인덱스로, `reservation.assignee_staff_id`는 `(shop_id, assignee_staff_id, reserved_at)` 인덱스로 대신한다(3장).
- 시연 시드는 V1에 넣지 않는다(7장). 기본 기준표 6행도 시드가 정비소마다 넣는다.
- 타임스탬프 칼럼(`created_at`·`updated_at`)은 `DATETIME NOT NULL`로만 만들고 `DEFAULT`를 붙이지 않는다(1장, M1 설계 확정). `version`·`consent`·`status` 등 타임스탬프가 아닌 칼럼의 기본값(3장)은 그대로 둔다.

### 6.2 JPA 매핑 확인 (`ddl-auto: validate`)

`validate`는 테이블·칼럼·타입을 비교하고 FK·인덱스·CHECK는 보지 않는다. 그래서 **복합 FK는 Flyway에만 두고 Entity에 옮기지 않는다.**

| 대상 | 매핑 |
|---|---|
| `shop_id`, 다른 도메인 id (`vehicle_id`, `service_item_id`, `staff_id`, `assignee_staff_id` 등) | `Long` 기본 칼럼 (CONVENTIONS: 다른 도메인은 ID로만) |
| vehicle → customer (같은 도메인) | `Long customerId` 기본 칼럼. `@ManyToOne`을 쓰려면 `@JoinColumn(name = "customer_id", insertable = false, updatable = false)` 읽기 전용으로. `shop_id`가 두 매핑에 겹치므로 `@JoinColumns` 복합 매핑은 쓰지 않는다 |
| `SMALLINT` (model_year, cycle_months, sort_order) | `Short` (`Integer`면 validate가 타입 불일치로 실패). 예외: `vehicle.model_year`는 `Integer` + `@JdbcTypeCode(SqlTypes.SMALLINT)`로 매핑해 validate를 통과한다(`Vehicle.modelYear`, 동작 같음 — M4 최종 통합검증 DB-6) |
| `INT` (version, mileage, latest_mileage, cycle_km) | `Integer` |
| `CHAR(36)` visit_key | `String` + `@JdbcTypeCode(SqlTypes.CHAR)` 또는 `columnDefinition = "char(36)"` |
| enum (`VARCHAR` + CHECK) | `@Enumerated(EnumType.STRING)`. validate가 MySQL `enum` 타입을 기대해 실패하면 `@JdbcTypeCode(SqlTypes.VARCHAR)`를 붙인다 (첫 dbTest에서 확인) |
| `BOOLEAN` | `boolean`/`Boolean` (MySQL `TINYINT(1)`) |
| reservation.version | `@Version Integer version` |
| `created_at`·`updated_at` | `LocalDateTime` + `@CreatedDate`·`@LastModifiedDate` (`@EntityListeners(AuditingEntityListener.class)`), `@EnableJpaAuditing(dateTimeProviderRef = …)`로 `Clock` 기반 `DateTimeProvider` 지정. `created_at`은 `updatable = false`. `updated_at`이 없는 표(platform_admin·shop·staff·service_item·maintenance_record(V2부터 `updated_at` 있음)·reservation_item)는 `created_at`만 매핑. 예외: `PlatformAdmin`은 `created_at`도 매핑하지 않는다(앱이 관리자 행을 만들지 않음 — 시드로만, D-60). `shop.brn_key`(V11 생성 칼럼)도 매핑하지 않는다(DB 보장용) |

### 6.3 V1 검증 체크리스트 (DB 담당자, B-3 PR)

빈 MySQL 8에 Flyway를 적용한 뒤(`backend-ci` db-test) 확인한다. SQL 실행 결과를 PR 본문에 적고, 돌리지 못한 항목은 "미검증"으로 남긴다.

| ID | 확인 | 기대 |
|---|---|---|
| V1-1 | 빈 DB에 V1 적용, 앱 기동(`validate`) | 성공. 테이블 9개 |
| V1-2 | `information_schema`의 FK 목록, `staff`의 UNIQUE(shop_id, id) | 복합 FK 8개 + 단일 FK 9개(`shop_id` 7개, `created_by_staff_id` 1개, `platform_admin` 1개). 복합 FK의 부모 UNIQUE(shop_id, id)는 customer·vehicle·service_item·reservation·staff 5개 |
| V1-3 | A 정비소 고객 id로 B 정비소 `vehicle` INSERT (`shop_id` = B) | 실패 (1452) |
| V1-4 | B 정비소 차량·항목으로 A 정비소 `maintenance_record`·`reservation` INSERT. A 정비소 `reservation`의 `assignee_staff_id`·`maintenance_record`의 `staff_id`에 B 정비소 정비사 INSERT | 실패 (1452) |
| V1-5 | B 정비소 예약·항목을 가리키는 A 정비소 `reservation_item` INSERT | 실패 (1452) |
| V1-6 | `reserved_at` 10:15 / 10:30:15 INSERT | 실패 (CHECK) |
| V1-7 | `record_type = 'EXTERNAL'`, `source = 'SHOP'` INSERT | 실패 (CHECK) |
| V1-8 | `reservation.status = 'NO_SHOW'`·`'IN_PROGRESS'` INSERT | 실패 (V1에는 없음, V2에서 허용) |
| V1-9 | 같은 정비소 `service_item.code` 중복, 같은 예약에 같은 항목 두 번 | 실패 (UNIQUE) |
| V1-10 | 같은 정비소 같은 `plate_number` 차량 2대 | 성공 (중복 허용, POL-32) |
| V1-11 | 시연 시드(`run-demo-seed.sh`)를 V1 위에 적용 | 성공, 07 7.5 기대값 |
| V1-12 | V1에 P0-나머지·P1 칼럼·값·표(`inspect_result`, `IN_PROGRESS`, `NO_SHOW`, `customer.version`·`vehicle.version`, `maintenance_record.updated_at`·`version`, `maintenance_record_revision`·`reservation_revision`, `shop.brn`·`shop.shop_address`, `customer.status`·`vehicle.active`·`staff.active`, `contact_log`)이 없고, `reservation.assignee_staff_id`는 있음 | 없음 / 있음 |
| V1-13 | `created_at`(·`updated_at`)을 빼고 INSERT / `SHOW CREATE TABLE`의 타임스탬프 칼럼 | 실패(1364, 기본값 없음) / `DEFAULT`·`ON UPDATE` 없음 |

V1-3~V1-10·V1-13은 SQL로 직접 확인하거나 `@Tag("db")` 테스트로 남긴다(TEST 명세서 6.1).

### 6.4 V2 이름 (2026-11-25 DB 담당 확정, #114)

6.1 규칙을 그대로 따른다. 모두 64자 이하라 예외 이름은 없다. V2 파일은 기존 표 변경(ALTER)을 먼저, 이력 표 생성(CREATE)을 나중에 쓴다(이력 표의 복합 FK가 `maintenance_record`의 UNIQUE(shop_id, id)를 참조하므로).

| 표 | 대상 | 이름 |
|---|---|---|
| maintenance_record | `inspect_result IN ('GOOD','CAUTION')` | `ck_maintenance_record_inspect_result` |
| maintenance_record | `inspect_result IS NULL OR record_type = 'INSPECT'` | `ck_maintenance_record_inspect_result_record_type` |
| maintenance_record_revision | (changed_by_staff_id) — 수정자 FK 인덱스 | `idx_maintenance_record_revision_changed_by_staff_id` |
| reservation_revision | `kind IN ('STATUS','MEMO','ASSIGNEE')` | `ck_reservation_revision_kind` |
| reservation_revision | `kind <> 'STATUS' OR (prev_status IS NOT NULL AND new_status IS NOT NULL)` | `ck_reservation_revision_kind_status` |
| reservation_revision | `kind <> 'ASSIGNEE' OR (prev_assignee_id IS NOT NULL AND new_assignee_id IS NOT NULL)` | `ck_reservation_revision_kind_assignee` |
| reservation_revision | (shop_id, reservation_id, created_at) — 복합 FK·이력 목록 인덱스 | `idx_reservation_revision_shop_id_reservation_id_created_at` |
| reservation_revision | (changed_by_staff_id) — 수정자 FK 인덱스 | `idx_reservation_revision_changed_by_staff_id` |

나머지 UNIQUE·FK·인덱스 이름은 6.1 규칙으로 짓는다(예: `uk_maintenance_record_revision_record_id_revision_no`, `fk_reservation_revision_reservation`).

## 7. 시드 구성 (시연·테스트)

시연 데이터 정책 (D-43·D-44):

| 항목 | 규칙 |
|---|---|
| 위치 | `chagok-backend/db/seed/demo_seed.sql` (classpath 밖. 서버·Flyway가 읽지 않는다) |
| 넣는 곳 | 시연 전용 DB 💡 `chagok_demo`에만. 개발·운영 DB에는 넣지 않는다 |
| 실행 | `db/seed/run-demo-seed.sh`로만. DB 이름(`_demo`), Flyway 적용 여부, 빈 DB인지 확인하고 아니면 거부 |
| 다시 넣기 | 시드는 지우지 않는다(`DELETE`·`TRUNCATE`·`DROP`·`ALTER`·`CREATE`·`UPDATE` 금지). 시연 DB를 새로 만들고 Flyway 적용 → 시드 순서로 다시 한다 |
| 작성 | ERD 확정과 `V1__init.sql` 뒤 DB 담당자 |
| 날짜 | 모두 **오늘(D) 기준 상대값**. 경계에서 1주 이상 떨어뜨리고, 월말·윤년은 시드에 쓰지 않는다(T6·T7은 단위 테스트) |
| 오늘(D) | **서울 날짜**(앱의 오늘과 같음, 1장). MySQL 세션 시간대에 기대지 않도록 `CURDATE()` 대신 `DATE(CONVERT_TZ(UTC_TIMESTAMP(), '+00:00', '+09:00'))`로 구한다(숫자 오프셋이라 시간대 테이블 없이 동작). 데이터 값에 9시간을 더하지 않는다. 시드 테스트도 같은 식을 쓴다(#110) |
| 생성·수정 시각 | 모든 행에 `created_at`(있으면 `updated_at`)을 직접 적는다. DB 기본값이 없으므로 빠뜨리면 INSERT가 실패한다(V1-13). 값은 그 행의 날짜 칼럼과 어긋나지 않게 💡 |
| 로컬 전용 시드 | 데이터가 커서 GitHub에 올리지 않는 시드는 `chagok-backend/db/seed/local/`에 두고 `.gitignore`로 뺀다(chagok-backend#259). 예: 정비소 D(5년 운영 통계용, 고객 3000명, 파일 `demo_seed_d_stats.sql`). `demo_seed.sql` 뒤에 이어서 넣는 용도이고, CI·시드 시험·7.5 기대값의 대상이 아니다. 이 문서의 7.1~7.7은 `demo_seed.sql`만 설명한다 |

### 7.1 정비소·계정

| 정비소 | 이름 | 사업자등록번호 💡 | 주소 💡 | 계정 |
|---|---|---|---|---|
| A | 차곡카센터 (02-0000-0001) | 0000000001 | 서울특별시 시연구 차곡로 1 (시연용) | 사장 1, 활성 정비사 3, 퇴사(비활성) 정비사 1 |
| B | 바른카센터 (02-0000-0002) | 0000000002 | 서울특별시 시연구 바른로 2 (시연용) | 사장 1 |
| C | 을지대학교 산학협력단 (02-0000-0003) | 3058213347 | 경기도 성남시 수정구 산성대로 553 | 사장 1 (최초 로그인 시험용) |
| — | — | — | — | 서비스 관리자 1 (`platform_admin`) |

사업자등록번호·주소(`shop.brn`·`shop.shop_address`, V2)는 A·B는 **시연용 가짜 값**이다. 번호는 숫자 10자리, 하이픈 없이 저장한다. **정비소 C만 예외**로 담당자가 정한 실제 기관의 이름·사업자등록번호·주소를 쓴다(chagok-backend#259, 2026-12-07 담당자 결정). 최초 로그인 시험에서 사업자번호·주소 칸이 실제 값처럼 보이게 하려는 것이고, 저장 형식(숫자 10자리)은 같다. 전화번호는 가짜 값 `02-0000-0003`이다.

사업장 필수정보(P2-E1, V8)는 두 정비소 모두 **완료 상태**로 넣는다. 대표자(`shop.owner_name`)는 A 박사장·B 최사장(`owner_a`·`owner_b`와 같은 이름), 대표 연락처(`shop.owner_phone`)는 시연용 가짜 값 `010-0000-0001`(A)·`010-0000-0002`(B)이다. `hours_effective_from`은 정비소 개설일, `profile_completed_at`은 정비소 생성 시각이고 `profile_version`·`hours_version`은 0이다. `shop_business_hours`는 정비소마다 월~일 7행이고 모두 휴무 아님, 09:00~19:00, 휴게 없음이다. 시드 예약이 일요일·휴게 시간에 걸려 70의 「걸리는 예약」에 뜨지 않게 7일 모두 연다. 값은 모두 시연용 가짜 값이다.

**정비소 C는 필수정보를 일부만** 넣는다: 정비소 이름·전화번호·사업자등록번호·주소만 있고, 대표자(`owner_name`)·대표 연락처(`owner_phone`)·`hours_effective_from`·`profile_completed_at`은 비우고 `shop_business_hours` 행은 넣지 않는다(`profile_version`·`hours_version` 0). 그래서 사장 `owner_c`는 비밀번호 변경·약관 동의 뒤에도 업무 API에서 403 `SHOP_PROFILE_REQUIRED`가 되고 67 `missingFields`는 `ownerName`·`ownerPhone`·`businessHours` 3개다(08 0.6 5번). 기본 기준표(`service_item`)는 정비소마다 6행이라 C도 6행 넣는다(6.1). 고객·차량·예약·연락 기록·재고는 넣지 않는다.

| 시연 계정 💡 | 이름 💡 | 역할 | 비밀번호 |
|---|---|---|---|
| `owner_a` | 박사장 | A 정비소 사장 | `1234` |
| `mech_a` | 김정비 | A 정비소 정비사 | `1234` |
| `mech_a2` | 이정비 | A 정비소 정비사 (점검용 추가, 앞으로 예약 담당) | `1234` |
| `mech_a3` | 정정비 | A 정비소 정비사 (점검용 추가) | `1234` |
| `mech_old` | 이퇴사 | A 정비소 정비사, **비활성**(`active = false`, 퇴사 처리 후 상태) | `1234` |
| `owner_b` | 최사장 | B 정비소 사장 | `1234` |
| `owner_c` | 신사장 | C 정비소 사장 (**최초 로그인 시험용**, 시연 계정 아님) | 임시 비밀번호(강한 값). 시드에는 BCrypt 해시만 있고 **원문은 문서·저장소·PR에 쓰지 않는다**. `1234`로는 로그인되지 않는다 |
| `admin` | 운영관리자 | 서비스 관리자 (S-01 같은 로그인 카드에서 이 아이디로 로그인하면 S-10, 09 S-01) | `1234` |

A 정비소의 담당 정비사 후보(활성)는 사장(`owner_a`)과 정비사(`mech_a`·`mech_a2`·`mech_a3`) 4명이고, 퇴사 계정 `mech_old`는 비활성이라 후보에서 빠지며 로그인하면 403 `ACCOUNT_INACTIVE`다. 퇴사 계정은 과거 정비 기록·지난 예약의 담당으로만 남고 유효 예약은 없다(F-STF-01: 유효 예약이 있으면 비활성화할 수 없다). 정비사 계정 삭제는 없다(D-63 C09). B 정비소는 사장 1명이라 담당이 사장이다(D-51·D-57). 시연 DB에만 있다. 비밀번호는 BCrypt 해시로 넣고, `password_change_required = false`(첫 로그인 변경 강제 안 함). 운영 환경에는 만들지 않는다 (D-44, 05 POL-17). 시연 아이디는 P1 신규 아이디 규칙(D-60)과 관계없이 그대로 쓰고, 비밀번호 `1234`도 그대로 로그인한다(신규 비밀번호 규칙은 새 비밀번호·발급에만). **A·B 정비소는 사장의 약관 동의 행(`terms_agreement`)을 시드에 넣는다**(chagok-backend#259, 4.4 결정 4 변경): 정비소마다 1행, 동의한 계정은 각 사장(`owner_a`·`owner_b`), `terms_version`은 서버 설정의 현재 약관 버전(`chagok.terms.version`, 시드가 쓰는 값은 `2026-11-23`)이고 `accepted_at`·`created_at`은 정비소 개설(D-38개월) 한 달 뒤 10:00(D-37개월)이다. 약관 버전을 설정에서 바꾸면 시드 값도 같이 바꿔야 A·B가 다시 동의 화면을 거치지 않는다. 그래서 `owner_a`·`owner_b`는 비밀번호 변경·약관 동의 없이 업무 API가 바로 열린다. **정비소 C는 동의 행이 없고** `owner_c`는 `password_change_required = true`(임시 비밀번호)라서 03 → 24 → 52 → 67 순서(05 POL-144)로 막힌다. 위 "비밀번호 `1234`·`password_change_required = false`" 설명은 C에는 적용하지 않는다. 05 POL-17은 그대로이고 C는 시연 계정이 아니다.

### 7.2 A 정비소 고객·차량과 기대 상태

"교체 D-6M-7d"는 오늘에서 6개월 전보다 7일 더 이전. 항목을 적지 않은 나머지 항목은 미확인.

| 고객 (동의) | 차량 | 기록 | 기대 (개월 기준) | 대상 목록 | 단계별 확인 |
|---|---|---|---|---|---|
| 김민수 010-0000-0001 (Y) | 12가0001 | 엔진오일 교체 D-6M-7d (40,000km), 엔진오일 점검 D-2M | 엔진오일 도래 | ○ | T12 (점검은 기준이 아님) |
| 이영희 010-0000-0002 (Y) | 34나0002 | 엔진오일 교체 D-6M-10d | 엔진오일 도래 | ○ 예약 있음 (D+2일 10:00) | D-13 |
| 박철수 010-0000-0003 (Y) | 56다0003 | 브레이크패드 교체 D-12M+20d | 브레이크패드 임박 (다음 정비일 D+20일) | ○ | |
| 최지은 010-0000-0004 (Y) | 78라0004 | 엔진오일 교체 D-2M (45,000km) | 엔진오일 여유 | × | 시나리오 B: 주행거리 55,000 입력 → 도래 |
| 정우성 010-0000-0005 (Y) | 90마0005 | 없음 | 전부 미확인 | × | T1 |
| 한가람 010-0000-0006 (Y) | 11바0006 | 엔진오일 교체 D-8M, 엔진오일 거절 D-1M | 엔진오일 도래 | ○ | P0-나머지부터 "지난 방문 거절" |
| 서민준 010-0000-0007 (Y) | 22사0007 | 에어컨필터 교체 D-13M, 에어컨필터 외부 D-1M (고객 진술) | 에어컨필터 여유 | × | 외부로 재시작 |
| 윤하늘 010-0000-0008 (Y) | 33아0008 | 타이어 교체 D-6M+20d, 타이어 점검 D-2M | 타이어 임박 | ○ | P0-나머지부터 점검 결과 "주의" + 메모 "타이어 트레드 마모 진행, 다음 방문 때 교체 권장" (시드의 점검 기록에 `inspect_result` = `CAUTION`) |
| 장미래 010-0000-0009 (**N**) | 44자0009 | 엔진오일 교체 D-7M | 엔진오일 도래 | × (미동의) | |
| 오세훈 010-0000-0010 (Y) | 55차0010 | 배터리 교체 D-36M+20d, 엔진오일 교체 D-1M, 에어클리너 교체 D-3M, 에어컨필터 교체 D-3M | 배터리 임박 | ○ | 이력 많은 차량 (방문 3회 이상) |
| 〃 | 66카0011 | 없음 | 전부 미확인 | × | 한 고객 여러 차량 (D-6 노쇼 예약 1건 = 「노쇼 후 미예약」 시연, 7.3) |

**차종은 모든 차량에 값이 필요하다**(D-58). 차종·연식·최근 주행거리는 08 JSON 예시와 같게 아래처럼 넣는다. 임의의 가짜 값이며, 시드 작성 때 기록의 km·날짜와 어긋나면 숫자만 맞추고 이 표에 반영한다.

| 차량 | 차종 | 연식 | 최근 주행거리 | 비고 |
|---|---|---|---|---|
| 12가0001 | 아반떼 | 💡 2019 | 💡 40,000 | 엔진오일 기록의 km와 맞춤 |
| 34나0002 | 쏘나타 | 💡 2018 | 💡 60,000 | |
| 56다0003 | 그랜저 | 💡 2017 | 💡 80,000 | |
| 78라0004 | K5 | 2020 | 45,000 | 08 예시 |
| 90마0005 | 아반떼 | 2019 | **비움** | 주행거리 없음 → "정비 시작 때 입력" 확인용 |
| 11바0006 | 투싼 | 💡 2016 | 💡 70,000 | |
| 22사0007 | 쏘렌토 | 💡 2018 | 💡 55,000 | |
| 33아0008 | 스포티지 | 💡 2021 | 💡 30,000 | |
| 44자0009 | 아반떼 | 💡 2015 | 💡 90,000 | |
| 55차0010 | 쏘나타 | 2018 | 97,000 | 08 예시 |
| 66카0011 | K3 | **비움** | **비움** | 한 고객 여러 차량 + 연식·주행거리 없음 확인용 |

#### 점검용 추가 데이터 (P1, chagok-backend#191)

위 표(고객 10명·차량 11대)는 **공식 시연 시나리오 A·B의 기준이라 그대로 둔다.** 팀이 화면·API를 직접 눌러 점검할 수 있게 아래를 **뒤에 더한다**(기존 id는 바뀌지 않는다). 이름·전화번호·차량번호는 모두 가짜임이 드러나는 값이고(05 POL-40), 새 고객은 모든 항목이 여유이거나 동의 N이라 **재점검 대상·"오늘 연락할 고객"에 들어가지 않는다**(7.5 기대값 유지). 보관 기간 경계는 5년에서 ±2개월 이상 떨어뜨린다.

| 구분 | 고객 | 차량 | 모양 | 점검에서 보이는 것 |
|---|---|---|---|---|
| 일반 | 10 | 12 | 동의 Y 8명(송지훈·문서연·배도윤·신하린·권태오·류가온·홍지안·노은찬)·N 2명(임수아·조현우), 차량번호 `31가1001`~`42타1012`. 등록일은 최근 12일~14개월에 분산(홍지안은 등록만 하고 방문 없음, 신하린은 방문 1회), 나머지는 방문 여러 회. 문서연·권태오는 차량 2대. 동의 Y는 모든 항목이 여유·미확인뿐이다 | 고객 목록·이력·지표(S-05·S-06), 홈 신규·재방문 집계 |
| 이미 익명화됨 | 2 | 2 | 이름 "(삭제된 고객)", `phone` 빈 문자열, `consent` false, `status` `ANONYMIZED`, `anonymized_at` 값(D-17일·D-12일), 차량번호 `익명-{vehicleId}`, 차종·연식·주행거리·정비 이력(각 4행, 5년 전 방문)·지난 예약(취소 1·노쇼 1)은 보존, 연락 기록 `memo` 없음. 이전 시스템에서 옮겨 온 5년 지난 고객이라는 시연용 설정이라 등록일(D-71·D-69개월)이 정비소 개설일(D-38개월)보다 오래됐다 | 익명화 뒤 모습. 고객 목록·재점검 대상·검색에는 나오지 않는다(F-CUS-10) |
| 보관 경과 ① 방문 없음 | 1 | 1(기록 없음) | 고예시, 차량 `51거2001`, 등록일 D-63개월(5년 3개월), 동의 N | 48: `lastVisitDate` null, `baseDate` = 등록일. 49 성공 |
| 보관 경과 ② 마지막 방문 5년 초과 | 1 | 1 | 남예시, 차량 `52너2002`, 마지막 방문 D-62개월(5년 2개월), 정비 기록 5행(방문 2회), 동의 N | 48: `baseDate` = 마지막 방문일. 49 성공 |
| 보관 경과 ③ 유효 예약 있음 | 1 | 1 | 도예시, 차량 `53더2003`, 마지막 방문 D-64개월(5년 4개월), 오늘 이후 `RESERVED` 예약 1건(D+3일 15:00, `mech_a2`), 동의 N | 48에 나오지만 49는 409 `HAS_ACTIVE_RESERVATION` |
| 비활성 | 1 | 1 | 구휴면, 차량 `54러2004`, `status` `INACTIVE`, 이력 있음(마지막 방문 9개월 전), 동의 N | 목록 기본 제외(`includeInactive`로 포함). 최근 방문이 있어 **48에는 나오지 않는다**(비활성 고객도 보관 기간이 지나면 48에 나오는 규칙은 04 F-CUS-11 그대로이고, 시드에는 그 경우가 없다) |
| 5년 직전 | 1 | 1 | 엄직전, 차량 `55머2005`, 마지막 방문 D-58개월(4년 10개월), 동의 N | 48에 나오지 않음, 49는 409 `RETENTION_NOT_REACHED`(경계 확인) |

보관 경과 3명(고예시·남예시·도예시)의 등록일도 정비소 개설일(D-38개월)보다 앞선다. 이미 익명화된 고객 2명과 같이 이전 시스템에서 옮겨 온 5년 지난 고객이라는 시연용 설정이다.

합계: 고객 +17(A 정비소 10 → 27), 차량 +19(11 → 30). 정비 기록은 +100행(A 정비소 16행 → 116행)이고 새 고객의 이력과 퇴사 계정이 처리한 과거 방문(담당 `mech_old`)을 포함한다. 48 목록 순서는 기준일 오름차순이라 도예시 → 고예시 → 남예시다. B 정비소는 바꾸지 않는다.

### 7.3 A 정비소 예약

| 차량 | 일시 | 상태 | 예약 목적 | 담당 | 확인 |
|---|---|---|---|---|---|
| 78라0004 | 오늘 10:00 | 예약 | 엔진오일 | `mech_a` | 오늘 예약, 시나리오 B 시작점 |
| 22사0007 | 오늘 14:30 | 예약 | 기타 + 메모 "에어컨 냄새" | `owner_a` | 오늘 예약 |
| 90마0005 | 오늘 09:00 | **진행중** | 엔진오일 | `mech_a` | 오늘 예약 (V2 `IN_PROGRESS`). 기록 없는 차량이라 재점검 대상·"오늘 연락할 고객"에 영향 없음 |
| 34나0002 | D+2일 10:00 | 예약 | 엔진오일 | `mech_a` | "예약 있음" |
| 55차0010 | 어제 15:00 | 예약 | 배터리 | `owner_a` | **처리 필요** (D-23), "예약 있음"으로 세지 않음 |

**점검용 추가 예약 (P1, chagok-backend#191)**: 위 5건은 그대로 두고 **오늘이 아닌 날**에 31건(지난 4주 18·앞으로 3주 13)을 더해 캘린더를 채운다(오늘 예약은 3건 그대로라 7.5 "오늘 예약"은 바뀌지 않는다. 당일 예약은 시연·자동화에서 화면으로 직접 만든다). chagok-backend#259에서 지난 4주 노쇼 1건(66카0011, 아래 표)을 더해 총 32건(지난 4주 19)이 된다.

| 기간 | 상태 | 건수 | 담당 |
|---|---|---|---|
| 과거 4주 | `COMPLETED` | 13 | `mech_old` 5·`mech_a3` 3·`mech_a` 2·`mech_a2` 2·`owner_a` 1 (퇴사 계정 `mech_old`는 지난 예약의 담당 이름이 남는 것 확인) |
| 과거 4주 | `CANCELED` | 3 | `mech_a` 2·`mech_a2` 1 |
| 과거 4주 | `NO_SHOW` | 3 | `mech_a3` 1·`mech_old` 1(익명화된 고객의 차량)·`mech_a2` 1(**66카0011 D-6, 「노쇼 후 미예약」** — 57 `NO_SHOW_NOT_FOLLOWED` 시연용: 그 뒤 등록된 예약·방문이 없고 고객 오세훈의 연락 기록은 D-45뿐이다. 기존 노쇼 2건은 뒤에 예약·방문이 있거나 익명화라 이 목록에 나오지 않는다) |
| 앞으로 3주 | `RESERVED` | 13 | `mech_a2` 7·`mech_a3` 4·`mech_a` 1·`owner_a` 1. **`mech_a2`가 앞으로 예약을 가장 많이 담당**해 비활성화(API 50)가 409 `HAS_ACTIVE_RESERVATION`으로 막히는 것을 볼 수 있다. 보관 경과 ③ 고객의 D+3일 예약 1건 포함 |

같은 차량에 유효 예약은 1건뿐이고(POL-91), 같은 담당 + 같은 시작 시각의 유효 예약은 없다(POL-92). 위 5건의 시각(09:00·10:00·14:30·D+2일 10:00)과 겹치지 않게 시각을 고른다. 퇴사 계정에는 유효 예약을 두지 않는다.

`reservation.assignee_staff_id`(NOT NULL)를 위 담당 계정의 id로 채운다. 담당 충돌·정정은 시드에 넣지 않고 테스트(04 R15~R29)로 확인한다. 진행중 예약은 V2 이후 1건 넣었고(위 표 90마0005), 그에 따라 7.5 기대값(홈 "오늘 예약"·캘린더 건수)을 다시 계산했다.

### 7.4 B 정비소

| 고객 | 차량 | 기록 | 확인 |
|---|---|---|---|
| 강동원 010-0000-0101 (Y) | **12가0001** (A의 김민수와 같은 번호), 차종 아반떼 💡 | 엔진오일 교체 D-7M | A에서 검색해도 안 보임 (X7), A 토큰으로 id 조회 시 404 (X1·X2), A 토큰으로 이 고객에 차량 추가 시 404 (X17) |

B 정비소에는 **예약을 넣지 않는다**. 08 X3·X12·X14처럼 B 정비소 예약이 필요한 격리 테스트는 그 테스트가 자기 픽스처로 B 예약을 만든다(D-63 B12, 시연 시드 불변). 시연 시드의 7.5 기대값도 그대로다.

### 7.5 시드 기대값 (매일 마감 전 확인용)

| 항목 | 기대값 |
|---|---|
| 홈 "오늘 예약" | 3건 (진행중 1건 포함, 취소만 뺀다) |
| 홈 "오늘 연락할 고객" | 5명 (김민수·박철수·한가람·윤하늘·오세훈) |
| 재점검 대상 목록 | 6대 (위 5명의 차량 + 이영희 34나0002 "예약 있음") |
| A 정비소 고객 수 | 27명, 차량 30대 (점검용 추가분 포함, 7.2) |

점검용 추가 데이터(chagok-backend#191)는 고객·차량 수만 바꾸고, 오늘 예약 3건·오늘 연락할 고객 5명·재점검 대상 6대는 **바뀌지 않는다**(새 고객은 여유이거나 동의 N, 오늘 예약은 더하지 않음). D-51~D-59 반영(담당 열·차종 값)으로 이 기대값은 **바뀌지 않는다**. V2 시드 반영(진행중 예약 1건 추가)으로 "오늘 예약"만 2건에서 3건이 되었고, 나머지 값은 그대로다. 시드 확장(chagok-backend#259: A·B 약관 동의, 정비소 C, A 재고, 7.7)은 정비소·계정·약관·재고 행만 더하고 고객·차량·예약·연락 기록·정비 기록을 더하지 않으므로 이 표의 기대값은 **바뀌지 않는다**.

### 7.6 A 정비소 연락 기록 (P1, V3 이후, chagok-docs#263·#282)

`contact_log`(4.3)에 8행을 넣는다(공식 시나리오용 4행 + 점검용 추가 4행). 시드를 실행하는 DB는 V3까지 적용된 시연 DB다. 날짜는 모두 오늘(D) 기준 상대값이고 "연락함" 꼬리표의 30일 경계(D-30)에서 1주 이상 떨어뜨렸다.

| 고객 | 결과 | 연락일 | 기록 계정 | 메모 | 시연에서 보이는 것 |
|---|---|---|---|---|---|
| 김민수 | `CONTACTED` (연락함) | D-3일 | `mech_a` | 없음 | 「연락함(날짜)」 꼬리표 |
| 박철수 | `ABSENT` (부재) | D-10일 | `owner_a` | 없음 | 꼬리표 |
| 한가람 | `REFUSED` (연락 거부) | D-5일 | `owner_a` | 💡 「수신 거부 요청(시연용)」 | 꼬리표만 남는다. 동의는 Y 그대로(자동 해제 아님, 05 POL-112) |
| 오세훈 | `ALREADY_DONE` (이미 정비함) | D-45일 | `mech_a` | 없음 | 30일이 지나 꼬리표 없음 |
| 이영희·윤하늘 | 없음 | — | — | — | 시연 중 직접 기록 |
| 익명화된 고객 2명 | `CONTACTED`(D-66개월)·`ABSENT`(D-65개월) | 익명화 전 5년 넘은 과거 | `owner_a` | **없음(익명화 때 비움)** | 익명화 뒤에도 연락 기록 행이 남고 메모가 비어 있음(F-CUS-11) |
| 송지훈 | `CONTACTED` (연락함) | D-12일 | `mech_a2` | 없음 | 「연락함(날짜)」 꼬리표(점검용 추가분) |
| 문서연 | `RESERVED` (예약함) | D-20일 | `mech_a` | 없음 | 꼬리표(점검용 추가분) |

연락 기록은 대상 판정에 쓰지 않으므로 7.5 기대값(오늘 연락할 고객 5명, 재점검 대상 6대)은 **바뀌지 않는다**. `contacted_at`·`created_at`은 시드가 직접 적는다(위 시각 규칙). 연락 기록이 있는 위 표의 일반 고객(김민수·박철수·한가람·오세훈·송지훈·문서연)은 이력이 있는 고객이라 삭제(08 45)할 수 없다.

### 7.7 A 정비소 재고 (P2-E4, V8, chagok-backend#259·이슈 댓글 eunjung01230)

`part`·`stock_movement`·`maintenance_part_usage`(4.5)를 A 정비소에만 넣는다. 시드를 실행하는 DB는 V8까지 적용된 시연 DB다. 날짜는 모두 오늘(D) 기준 상대값이다. 정비소 B·C와 다른 정비소에는 재고 행이 없다. 상태(정상·부족·품절)는 저장하지 않고 조회 때 계산한다(4.5).

**부품 8개** (초기 입고는 모두 D-8개월 09:00, 사장 `owner_a`)

| id 순 | 품번 | 이름 | 분류 | 단위 | 현재고 / 안전재고 | 상태 | 이동 |
|---|---|---|---|---|---|---|---|
| 1 | `OIL-5W30` | 엔진오일 5W-30 | OIL | L | 52 / 20 | 정상 | INITIAL 60 → 정비 사용 −4(12가0001) → −4(55차0010) |
| 2 | `OIL-0W20` | 엔진오일 0W-20 | OIL | L | 8.5 / 10 | **부족** | INITIAL 8.5 (고객 지참 사용만 있음) |
| 3 | `FLT-OIL-01` | 오일필터 | FILTER | EA | 28 / 10 | 정상 | INITIAL 30 → −1 → −1 |
| 4 | `FLT-AIR-01` | 에어클리너 필터 | FILTER | EA | 5 / 5 | **부족**(현재고 = 안전재고) | INITIAL 6 → −1 |
| 5 | `FLT-CAB-01` | 에어컨필터 | FILTER | EA | 11 / 4 | 정상 | INITIAL 12 → −1 |
| 6 | `BRK-PAD-F` | 브레이크패드(앞) | BRAKE | EA | 0 / 4 | **품절** | INITIAL 0 (등록만 하고 입고 전) |
| 7 | `CNS-COOL-50` | 냉각수 50:50 | CONSUMABLE | L | 25.5 / 10 | 정상 | INITIAL 25.5 (소수 단위) |
| 8 | `CNS-WPR-600` | 와이퍼 블레이드 600mm | CONSUMABLE | EA | 6 / 2 | 정상 | INITIAL 6 (외부 구매 사용만 있음) |

**방문별 사용 부품** (기존 A 정비 기록의 방문 3개, 정비사 `mech_a`, 방문 시각 11:00)

| 방문(`visit_key` 끝자리) | 차량·방문 | STOCK (재고 차감) | EXTERNAL (외부 구매) | CUSTOMER (고객 지참) |
|---|---|---|---|---|
| ...0001 | 12가0001 엔진오일 교체 (D-6개월-7일) | 엔진오일 5W-30 4L · 오일필터 1개 | — | 엔진오일 0W-20 4L |
| ...0014 | 55차0010 에어클리너·에어컨필터 교체 (D-3개월) | 에어클리너 필터 1개 · 에어컨필터 1개 | — | — |
| ...0015 | 55차0010 엔진오일 교체 (D-1개월) | 엔진오일 5W-30 4L · 오일필터 1개 | 와이퍼 블레이드 1개 | — |

규칙(시험이 확인한다):
- 부품 상태는 정상·부족·품절이 각각 1개 이상이고 단위는 `EA`·`L`이 모두 있다. `EA`는 정수, 같은 정비소 안에서 품번(대소문자 무시)이 겹치지 않는다.
- 부품마다 `INITIAL` 1행이 있고 첫 `before_quantity`는 0이다. 모든 이동은 `after = before + delta`이고 0 이상이며, 부품별로 시각 순서대로 이어져 마지막 `after_quantity`가 `part.current_quantity`와 같다.
- `MAINTENANCE_OUT`은 `STOCK` 사용 줄마다 1행(6행)이고 `delta`는 음수, `vehicle_id`·`visit_key`는 그 방문과 같으며 시각은 그 방문 기록(11:00)과 같다. `STOCK` 줄의 수량은 `MAINTENANCE_OUT`의 −`delta`와 같다. `EXTERNAL`·`CUSTOMER` 줄은 재고를 움직이지 않는다.
- (정비소, `visit_key`, 부품)은 겹치지 않고, 사용 줄은 실제 방문(정비 기록)의 같은 차량에 붙는다.

**이 시드로 바뀌는 행 수** (7.1~7.6 위에 더한 것, 총계)

| 표 | 더한 행 | 설명 |
|---|---|---|
| `shop` | +1 (총 3) | 정비소 C |
| `staff` | +1 (총 7) | `owner_c` |
| `service_item` | +6 (총 18) | C 기본 기준표 |
| `terms_agreement` | 2 | A·B 사장의 약관 동의 |
| `part` | 8 | A 부품 |
| `stock_movement` | 14 | `INITIAL` 8 + `MAINTENANCE_OUT` 6 |
| `maintenance_part_usage` | 8 | 방문 3개에 `STOCK` 6 · `EXTERNAL` 1 · `CUSTOMER` 1 |
| `reservation` | +1 | A 66카0011의 `NO_SHOW`(D-6, 「노쇼 후 미예약」) |
| `reservation_item` | +1 | 위 예약의 엔진오일 |

시드는 `chagok-seed-data` 스킬로 만들고(`demo_seed.sql`), 기대값이 바뀌면 이 절과 08 JSON 예시를 같이 고친다.
