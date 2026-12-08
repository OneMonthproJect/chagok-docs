# 11 기술 스택 · 아키텍처

> 기술 선택·이유·구조. **규칙 자체는 `CONVENTIONS.md`**에 있고, 이 문서는 "왜 그렇게 정했나"와 "언제 다시 정하나"를 적는다.

상태: 작성됨 (2026-11-22 · 최은정(eunjung01230)) — 💡는 M1 설계 확정(결정 20)에서 확정, 2026-11-27 구현 대조 반영(chagok-docs#195)
근거: 기획안 v12 「기술과 개발 방식」, 결정 2·3·16·17, D-60~D-62(계정 상태 확인, chagok-docs#65, 위치 확정 chagok-docs#207), `CONVENTIONS.md`, `CONTRIBUTING.md`

---

## 1. 기술 스택

| 구분 | 선택 | 결정 | 비고 |
|---|---|---|---|
| 프론트 | React + Vite, JavaScript 위주 + TypeScript 병행 | 결정 2 | API 타입(`features/*/types.ts`)은 08 JSON 예시와 같게 |
| 백엔드 | Java 21 + Spring Boot 4.1.2, Gradle, REST API | 결정 2, D-41 | 공통 응답·전역 예외 처리 |
| DB | MySQL 8 + JPA | 결정 2 | `ddl-auto: validate` |
| DB 구조 관리 | Flyway (변경마다 버전 파일) | 결정 17 | Boot 4는 `spring-boot-starter-flyway` + `flyway-mysql`. `schema.sql` 자동 실행 끔 |
| 인증 | JWT | 결정 3, D-68 | 서비스 관리자 토큰에는 `shop_id`가 없음. 라이브러리는 B-1(chagok-backend#11)에서 Spring Security OAuth2 Resource Server + Nimbus JOSE로 정했다(Jackson 3와 충돌 없음). 프론트 토큰은 `localStorage`, 배포는 같은 출처 기본·CORS 허용 목록 없음(개발은 Vite 프록시) |
| 예약 캘린더 | 라이브러리 없이 직접 구현 (월·주) | 결정 16 | P0-나머지. 주 보기 드래그 이동(P2-B2b)·소요 시간 칸(D-21 개정)도 라이브러리 없이 직접 구현 |
| 사장 알림 (P1) | 브라우저 Notification API, 프론트에서만 | 기획안 | 탭이 열려 있을 때만. 웹 푸시는 P2 |
| 프론트 서버 상태 캐시 (시범) | TanStack Query(`@tanstack/react-query`), 설정은 `shared/api/queryClient.ts` 한 곳 | D-105, chagok-docs#364 | 고객 검색 훅(`useCustomerSearch`, API 05)만 — S-05 목록과 차량 고르기(S-02 예약 등록·S-08). 30초 안 다시 열면 캐시, 쓰기 성공 때 무효화, 로그인·로그아웃·계정 전환 때 비움, 자동 재시도 없음(05 POL-125). 나머지 조회 훅은 D-91 |
| 글꼴 | Pretendard 가변 글꼴, npm 패키지(`pretendard`)로 함께 빌드 | D-105 | 외부 CDN 없음 — 정적 CSP가 같은 출처만 허용 |
| 프론트 관측 | `shared/lib/errorReporter`(화면 오류·web-vitals 지표), `web-vitals` | D-105 | 외부 서비스 없음. `VITE_REPORT_URL`이 없으면 브라우저 콘솔에만(받는 API는 08에 없음). 보내는 내용은 오류면 이름·메시지 앞 200자, 지표면 이름·값·등급, 그리고 경로(쿼리 제외)·시각뿐이고 개인정보·토큰·응답 본문·입력값은 넣지 않는다 |
| 프론트 시험 | Vitest(단위·화면), Playwright + axe(`@playwright/test`·`@axe-core/playwright`, E2E 7개, Mock 개발 서버), size-limit·`@size-limit/file`(번들 예산) | D-105 | `npm test`, `npm run e2e`, `npm run size`. E2E는 실서버·DB를 보지 않음(백엔드 dbTest가 맡음) |
| 백엔드 관측 | 요청 끝 로그 한 줄의 `sql=N`(Hibernate `StatementInspector`로 센 SQL 문장 수)·`SLOW` 경고 | D-106 | 외부 서비스 없음, 서버 로그만. 기준은 `CHAGOK_OBSERVABILITY_SLOW_REQUEST_MS`(기본 1000)·`CHAGOK_OBSERVABILITY_SLOW_SQL_COUNT`(기본 50). JdbcTemplate 등 Hibernate 밖 문장은 세지 않는다 |
| API 문서 (선택) | springdoc-openapi 3.2.1 (Swagger UI) | D-106 | 기본 꺼짐. `CHAGOK_API_DOCS_ENABLED=true`면 `/swagger-ui/index.html`·`/v3/api-docs`(`/api/**`만). `prod` 프로필은 항상 꺼짐. **08이 원본**, 문서는 참고용 |
| 백엔드 커버리지 | JaCoCo (`./gradlew test dbTest tzTest coverageReport`) | D-106 | 차단 기준 아님. `backend-ci` 작업 요약에 표로만 |
| 구조 검사 | ArchUnit(백엔드), ESLint 경계 규칙(프론트) | CONVENTIONS 8장 | 빌드에서 자동. 백엔드 ArchUnit은 도메인 `api`가 Entity·Repository를 쓰는 것도 막는다(D-106). 프론트 ESLint는 `dangerouslySetInnerHTML`·`innerHTML`·`eval`도 막는다(D-105) |
| CI | GitHub Actions: `pr-check`, `backend-ci`(MySQL 8 + Flyway, 커버리지 요약, 같은 PR 앞 실행 취소), `frontend-ci`(lint·test·build·번들 예산 + `e2e` 작업 + `dependency-audit`) | CONTRIBUTING 5장, D-97 S3, D-105, D-106 | 모든 PR |
| 리뷰 보조 | CodeRabbit (`review-me`·`release` 라벨 PR만) | CONTRIBUTING 6장 | 코드 레포만 |
| 개발 환경 | JDK 21, Node 22 LTS, MySQL 8 | GUIDE | 시간대 Asia/Seoul 💡. DB 접속 정보는 환경변수(`DB_URL`·`DB_USERNAME`·`DB_PASSWORD`) |
| 외부 공공데이터 (P1-보완 02-2 D·E) | 도로명주소 검색(행정안전부)·사업자 상태조회(국세청, 공공데이터포털) — **백엔드만 호출**(브라우저는 08 59·60만) | chagok-docs#317, #315 P1-보완 ② 승인(PM 2026-12-02 issuecomment-7339996019) | 키는 환경변수 `CHAGOK_JUSO_API_KEY`·`CHAGOK_NTS_SERVICE_KEY`(기본 빈 값 — 없어도 기동, 그때는 `UNAVAILABLE`). 커밋·번들·응답·로그에 넣지 않는다. 새 의존성 없이 Spring 기본 HTTP 클라이언트, 3xx 따라가지 않음·응답 1MB 상한. 시연용 예외 번호는 `demo` 프로필(`application-demo.yaml`)에만, `prod`에 있으면 기동 실패. 차종 추천(02-2 A)은 프론트 정적 자료라 키 없음 |
| 3.5가 아닌 4.1인 이유 | 3.5.x는 2026-06 OSS 지원 종료 | D-41 | 모듈화된 스타터(`webmvc`·`flyway`)와 Jackson 3에 맞춰 둠 |

## 2. 전체 구조

```mermaid
flowchart LR
  subgraph browser["브라우저 (PC·태블릿)"]
    fe["chagok-frontend<br/>React · app / shared / features / pages"]
  end
  subgraph server["chagok-backend · Spring Boot"]
    sec["SecurityConfig<br/>JWT 검증 · 기본 거부"]
    scr["screen<br/>target · visit · booking · stats<br/>lifecycle · admin · businesshours"]
    dom["domain<br/>shop · account · customer · item<br/>maintenance · reservation · cycle<br/>contact(P1) · part(P2-E4)"]
    glb["global<br/>오류 · 공통 응답 · Clock · 로그인 정보<br/>계정 상태 확인 · 감사 로그(P2-B4)"]
  end
  db[("MySQL 8<br/>Flyway V*.sql")]

  fe -- "REST JSON + Authorization: Bearer" --> sec
  sec --> scr
  sec --> dom
  scr --> dom
  dom --> db
  scr -. 사용 .-> glb
  dom -. 사용 .-> glb
```

- 프론트와 백엔드는 다른 레포(`chagok-frontend`, `chagok-backend`)이고, 계약은 `chagok-docs`의 08 API 명세 하나다.
- 백엔드 패키지는 세 층이다: `global`(기반) / `domain`(업무, 표를 가짐) / `screen`(여러 도메인을 읽어 화면 하나를 조립하고, 여러 도메인을 묶는 판정·쓰기도 맡음(D-74), 표 없음). 상세는 CONVENTIONS 2·3장. 패키지별 기능·API는 10 3장.
- P1-보완·승인된 P2(00 3.4·3.5)로 더해진 것: `domain/part`(재고, P2-E4), `domain/contact`의 문자 템플릿(P2-A2), `screen/businesshours`(운영시간 저장·휴무 추가 때 걸린 예약 안내, P2-E1), `global/audit`(감사 로그 — 서버 로그로만 남기고 조회 API 없음, 05 2.2). 새 외부 서비스·라이브러리는 없다(공공데이터는 1장 행).

## 3. 구조를 이렇게 정한 이유

### 3.1 도메인 + `api` 계약 + `screen` 조립

놀이방 프로젝트에서 도메인끼리 Service를 직접 주입해 하나를 고치면 여러 곳이 무너졌다(13개 도메인 중 9개가 얽힘). 그래서:

- 다른 도메인은 그 도메인의 `api`(interface·record·enum)로만 부른다. 안쪽을 바꿔도 밖이 무너지지 않는다.
- 의존 방향 = 외래키 방향. 아래쪽 도메인(customer, item, shop, cycle)은 위쪽을 모른다.
- 여러 도메인을 읽는 화면은 `screen`에서만 조립하고, 아무도 `screen`을 import하지 않는다. 재점검 대상(target), 방문 중 안내(visit), 예약 상세 패널(booking 💡)이 여기 있다. 다른 도메인 값으로 거절을 판정하거나 여러 도메인 표를 한 번에 만드는 쓰기도 `screen`이 각 `api`를 불러 처리한다(P1 `screen/admin`·`screen/lifecycle`, D-74).
- "방문 완료 → 정비 기록 등록"은 코드 호출이 아니라 프론트의 화면 이동이다. reservation이 maintenance를 부르지 않는다.

### 3.2 상태를 저장하지 않고 계산한다

미확인/여유/임박/도래, "지난 방문 거절", "지난 점검 주의"는 DB 칼럼이 아니다. 볼 때마다 `domain/cycle` 한 곳에서 계산한다.

- 주기 규칙(임박 기준, 도래 경계)을 바꿔도 데이터 이관이 필요 없다.
- 차량 상세·방문·정비 기록 미리보기·재점검 대상 목록·홈 요약·예약 상세 패널·문자 초안(P1)·차량 도면(P1)이 같은 결과를 쓴다. 화면마다 판정이 어긋날 수 없다.
- `cycle`은 다른 도메인·Spring·JPA를 모른다. 입력도 값, 출력도 값이라 DB 없이 단위 테스트(04의 T-xx)가 돈다.
- 현재 날짜는 `Clock` 빈 하나에서만 얻는다. 테스트에서 날짜를 고정할 수 있다.

### 3.3 정비소 격리는 토큰의 `shop_id` 하나로

- 사장·정비사 JWT에는 소속 정비소 `shop_id`가 들어 있다. 정비소 데이터 API는 요청 값이 아니라 토큰의 `shop_id`로만 조회한다.
- 고객·차량·정비 기록·예약(그리고 예약 목적 연결 표)이 `shop_id`를 직접 가진다(결정 5). 모든 조회에 조건 하나만 걸면 되고, 격리 테스트(08의 X-xx)도 단순해진다.
- 다른 정비소 데이터는 404로 답한다. 403이면 그 데이터가 있다는 사실이 드러난다.
- 서비스 관리자는 별도 테이블 `platform_admin`에 두고, 관리자 토큰에는 `shop_id`가 없다. 관리자 역할은 `/admin/**`만 허용한다. 정비소 데이터를 조회할 기준 자체가 없으므로 구조로 막힌다.
- `SecurityConfig`는 `anyRequest().denyAll()`로 끝난다. 새 API를 등록하지 않으면 닫혀 있고, `EndpointGuardTest`가 확인한다. 반대 방향(사장·정비사 토큰 → `/api/admin/**`)도 403이다(E4, 08 X18).

### 3.3.1 토큰을 받은 뒤 바뀐 계정 상태 (P1, D-60~D-62)

- 토큰은 그대로 **서명·만료(12시간)·클레임**만 담는다. 비활성·첫 비밀번호 변경·약관 동의 여부는 토큰에 넣지 않고, 보호된 정비소 요청마다 서버가 DB에서 확인한다(08 0.6). 그래서 비밀번호를 바꾸거나 약관에 동의하면 같은 토큰으로 바로 다음 단계가 되고, 정비사를 비활성화하면 그 전에 받은 토큰도 다음 요청부터 막힌다(D-62). 리프레시 토큰·무효화 목록·서버 세션은 두지 않는다.
- **위치**: 인증이 끝난 뒤, 역할 권한(`SecurityConfig` URL 규칙) **전에** 도는 `global/auth`의 요청 확인 한 곳(08 0.6·06 2.1과 같은 순서 — 비활성·임시 비밀번호 상태의 정비사가 사장 전용 API를 불러도 `FORBIDDEN`이 아니라 상태 코드가 나간다). 어떤 API를 제한 상태에서 허용하는지(08 0.6 표)도 그곳 한 곳에 둔다.
- **의존 방향** (확정, chagok-docs#207 (가)): `global`은 `domain`을 import할 수 없다(CONVENTIONS 3·5장, ArchitectureTest). 그래서 `global/auth`에 `AccountStatus` enum(`OK`·`NOT_FOUND`·`INACTIVE`·`PASSWORD_CHANGE_REQUIRED`·`TERMS_AGREEMENT_REQUIRED`)과 `AccountStatusReader` 인터페이스(`read(staffId)` 하나), 이 둘을 쓰는 요청 확인 필터를 두고, `account` 도메인 service가 `AccountStatusReader`를 구현한다(`account → global`은 CONVENTIONS 3장 "모두 ──▶ global"로 이미 허용된 방향).
  - **나누는 기준**: 업무 판정(비활성·임시 비밀번호·현재 약관 버전 동의, 사장만 약관 D-61)과 08 0.6 순서 1~4는 `account`가 한다. 구현은 `account/service`에 읽기 전용 트랜잭션으로 둔다. `global`에는 ① 결과 enum을 08 0.6 응답 코드로 바꾸기(`SecurityErrorResponder`와 같은 공통 응답) ② 상태별로 열어 둘 URL 표(03·24·52, `global/auth` 한 곳에 상수) ③ 건너뛸 요청 판단만 남는다. ②는 `SecurityConfig` URL 역할 규칙(CONVENTIONS 4장 「역할 확인」)과 같은 종류라 5장 global 행 「업무 규칙 없음」에 걸리지 않는다.
  - **필터 순서·등록**: `SecurityConfig`가 `new`로 만들어 `addFilterAfter(…, BearerTokenAuthenticationFilter.class)`로 넣는다. `AuthorizationFilter`보다 앞이라 08 0.6 순서(역할·경로 확인보다 먼저)와 맞고, 빈으로 등록하지 않으므로 서블릿 필터로 두 번 돌지 않는다.
  - **건너뛰는 요청**: `/api/admin/**` 경로(08 0.6, X18 — 계정 상태와 관계없이 역할 규칙이 403 `FORBIDDEN`), 인증이 없는 요청(로그인·`/actuator/health`), ADMIN 토큰은 DB를 읽지 않고 통과시킨다. 경로만 빼는 것으로는 부족하다(관리자 토큰으로 정비소 API를 부르는 경우와 로그인이 DB를 읽지 않아야 한다).
  - **CONVENTIONS에 적은 것**: 3장 규칙 표에 이 의존 역전 한 곳, 11장 3번에 그 예외. 이 인터페이스는 추상화가 목적이 아니라 의존 방향(global → domain 금지) 때문에 필요하다. 다른 도메인 값이 global에 필요해지면 다시 `결정` 이슈로 올린다.
  - 택하지 않은 안: account에 필터를 두고 `Filter` 빈으로 주입(도메인에 필터 계층이 생기고, `FilterRegistrationBean`을 빠뜨리면 이중 실행, global이 빈 이름에 숨은 의존), `HandlerInterceptor`·Controller 앞단(`AuthorizationFilter` 뒤라 08 0.6 순서가 깨짐).
- **비용**: 요청마다 `staff` 한 행(+ 사장이면 약관 동의 기록)을 읽는다. 1~5인 정비소 규모에서는 캐시 없이 시작하고, 느려지면 5장 표대로 다시 정한다.
- 정비소 정지(`shop.status`)는 1b로 이 확인에 넣는다(D-97 S6, 05 POL-15). `staff` 행의 `shop_id`로 정비소를 읽어 요청마다 조회가 1건 늘고 캐시는 두지 않는다(「즉시」가 목적, 1~5인 정비소 규모).
- 비밀번호를 바꾸거나(24) 초기화해도(51·35) 이미 받은 토큰은 만료(12시간)까지 유효하다(무효화 없음). 공개 운영 배포 전에는 `staff.token_version`과 토큰 `tv` 클레임 비교로 무효화를 넣는다(D-106 ⑦, 「운영 배포 전 필수 확장」 — 이번 범위 아님).

### 3.4 Flyway

로컬 DB 스키마 차이로 테스트가 계속 실패한 경험(놀이방: 420개 중 172개)이 있어, 팀원 누구의 DB든 같은 순서로 같은 구조가 되게 한다.

- 구조: `src/main/resources/db/migration/V{번호}__{설명}.sql`. 공유된 버전 파일은 고치지 않고 새 번호를 더한다(pr-check가 막음).
- 시연 시드: `chagok-backend/db/seed/demo_seed.sql`(classpath 밖). 시연 전용 DB에만, 안전 검사 실행기(`run-demo-seed.sh`)로만 넣는다. 서버 실행 때 자동으로 들어가지 않는다(D-43). 시연 전날 시연 DB를 새로 만들어 다시 넣는다.
- 테스트는 둘로 나눈다: DB 없이 도는 `test`(ArchitectureTest·단위 테스트, `./gradlew build`)와 MySQL이 필요한 `dbTest`(`@Tag("db")`). CI는 두 작업으로 따로 돌리고 결과를 요약·보관한다.
- CI는 빈 MySQL에 마이그레이션을 처음부터 적용하며 빌드한다.

### 3.5 레포 3개

- 백엔드·프론트를 나눴기 때문에(결정 3 메모), 둘이 함께 기준으로 삼는 기획 문서·협업 규칙·공용 AI 설정은 `chagok-docs` 한 곳에 둔다.
- 명세가 바뀌면 문서 PR(`chagok-docs`)이 먼저, 코드 PR에는 문서 PR 링크(pr-check 검사).
- 세 레포에 같은 릴리스 태그를 달아 한 시점의 문서·백엔드·프론트를 함께 받는다.

### 3.6 동시 수정은 덮어쓰지 않는다

예약은 JPA `@Version`(`reservation.version`)으로 낙관적 잠금을 건다. 화면은 읽은 `version`을 변경 요청에 보내고, 다른 직원이 먼저 바꿨으면 409 `CONCURRENT_MODIFICATION`을 받는다(D-42). 고객·차량 수정과 정비 기록 수정(P0-나머지)도 같은 방식으로 V2에서 `version`을 더했다(`customer`·`vehicle`·`maintenance_record`, chagok-docs#148·#155). 예약 등록·변경(16·19)의 R3(같은 차량 유효 예약 1건)·R15(같은 담당·시각 1건)는 행 잠금으로 지킨다 — 차량 행 → 직원 행(담당·요청자, id 오름차순), 19는 일시를 바꿀 때 차량 행, 재배정일 때 요청자 행도(D-88, 5장).

### 3.7 캘린더 직접 구현

월·주 보기(홈 캘린더)와 날짜별 목록이 같은 기간 조회 API를 쓴다. 보기는 화면 모양만 다르다. 드래그·반복 예약이 없으므로 라이브러리 없이 충분하다고 판단했다(결정 16). 날짜별 목록으로 순환을 먼저 완성하고 캘린더는 P0-나머지에 붙인다.

## 4. 요청 흐름 예시 — 예약 상세 패널

1. 프론트가 예약을 고르면 `features/reservation/api.ts`(💡)가 패널 API를 부른다(`shared/api/client.ts`를 거침).
2. JWT 필터가 토큰을 검증하고 `LoginStaff(staffId, shopId, role)`를 만든다.
3. `screen/booking`이 `reservation.api`로 예약을, `customer.api`로 고객·차량을, `maintenance.api`로 최근 기록을, `item.api`로 항목·주기를 읽고, `cycle`로 점검 주기 요약을 계산해 한 응답으로 조립한다. 모든 조회는 `shopId` 조건.
4. 남의 정비소 예약이면 `getOwned`에서 `NOT_FOUND`(404). 응답은 공통 응답으로 감싼다.
5. 프론트는 상태를 다시 계산하지 않고 `StatusBadge`로 표시만 한다.

## 5. 이 선택이 깨지는 상황 (다시 정할 때)

| 선택 | 깨지는 상황 | 그때 할 일 |
|---|---|---|
| 상태를 조회 때 계산 | 정비소당 고객·기록이 많아 대상 목록 응답이 느려짐 (예: 고객 1,000명 이상) | 대상 목록 페이징, 계산 결과 캐시 또는 일 단위 저장 검토. 코드에 `// LIMIT:` 주석 |
| `visit_key`로 방문 묶음 | 방문 단위 정보(방문 메모·사진·예약 연결)가 늘거나 정비 기록 무효 처리가 필요 | 방문 테이블 분리 + Flyway 이관 (P2) |
| JWT만 사용 (서버 세션 없음), 계정 상태는 요청마다 DB 확인(3.3.1) | 강제 로그아웃이 필요(정지 즉시 차단은 D-97 S6으로 요청마다 정비소 확인), 요청마다 하는 계정·정비소 확인이 느려짐, 공개 운영 배포(D-87) | 리프레시 토큰·토큰 무효화 목록 (P2), 계정·정비소 상태 캐시. **운영 배포 전 필수**: 비밀번호 변경(24)·초기화(51·35) 뒤 이전 토큰 무효화 — `staff.token_version` 비교, 추가 쿼리 없음 (D-106 ⑦, chagok-docs#385) |
| 예약 등록·변경(16·19)의 R3·R15만 행 잠금(D-88: 차량 행 → 직원 행(담당·요청자, id 오름차순) 순서 — 요청자 행은 등록자·이력 FK의 공유 잠금 때문에 함께 잠가 교착을 막음. 19는 일시를 바꿀 때 차량 행, 재배정일 때 요청자 행). 그 밖의 동시 요청 처리 없음 | 다른 규칙에서 동시 요청 위반이 실제로 생김 | 같은 방식의 잠금 또는 유일 제약 (`결정` 이슈) |
| 공개 운영 배포 안 함 — 로컬·팀원 PC 시연 환경만 (D-87) | 공개 운영 배포를 하기로 할 때 | 먼저 정할 것: ① HTTPS·인증서 갱신 담당 ② 같은 출처 방식(리버스 프록시 / 백엔드가 `dist` 서빙)과 화면 정적 파일의 보안 헤더·CSP(API 응답 헤더·본문 상한·HSTS 운영 프로필은 D-97로 앱에 있음, 08 0.1) ③ 시연 계정 `1234` 제거(D-44·POL-17)·운영 초기 관리자 절차(POL-140) ④ 로그인 시도 제한의 프록시 뒤 실제 IP(D-97)·요청 ID 응답(D-85) 재검토 ⑤ JWT 서명키 운영·앱/Flyway DB 계정 분리·Dependabot 알림 확인(D-86) ⑥ 개인정보 운영 전 결정(05 4.1, D-92 파기 절차) ⑦ `index.html` og:image 절대 URL ⑧ 비밀번호 변경·초기화 뒤 토큰 무효화(D-106 ⑦) |
| 로그인 시도 제한은 서버 메모리, 계정·접속 IP 기준 (D-97, D-83 변경) | 서버를 여러 대 두거나 재시작해도 기록이 남아야 함 / 리버스 프록시 뒤에 배포해 모든 요청이 같은 IP로 보임 / 프록시에서 TLS를 끝내 HSTS가 나가지 않음(`isSecure()`) / IPv6 주소를 돌려 써 표가 가득 차고 새 키마다 전체를 훑음 | 공유 저장소 검토 / 신뢰할 프록시 목록을 정해 실제 IP를 읽기 (`결정` 이슈, 05 POL-10) |
| 요청 ID는 서버 로그 전용 (D-85) | M3 검증 등에서 화면 오류와 서버 로그를 잇기 어려움 | 응답 헤더로만 내보내기(D-85 선택지 2) |
| 백엔드 관측은 서버 로그 한 줄(`sql=N`·`SLOW`)만, API 문서는 기본 꺼짐·참고용 (D-106) | 서버를 2대 이상 두거나 외부 로그 수집을 붙임 / API 문서를 원본으로 쓰자는 요청(08과 이중 관리) | 로그 형식·`SLOW` 기준을 다시 정함 / `결정` 이슈로 다시 정함 |
| 캘린더 직접 구현 | 반복 예약이 필요하거나, 직접 구현한 주 보기 드래그 이동(P2-B2b)이 터치·접근성 요구를 못 맞춤 | 라이브러리 도입 재검토 (P2) |
| 서버 상태 캐시는 고객 검색 훅(S-05 목록·차량 고르기)만, 30초 (D-105 시범) | 다른 직원이 바꾼 값이 늦게 보여 업무에 문제가 생김 / 다른 화면에도 「이전 값 먼저 보이기」가 필요 | chagok-docs#364에서 범위·시간을 정하고 CONVENTIONS 7장 D-91 ⑤를 고친다(넓히기 또는 `queryClient.ts`·`useCustomerSearch.ts` 되돌리기) |
| 브라우저 알림 (P1) | 탭을 닫아도 알림이 필요 | 서비스 워커·푸시 구독·서버 스케줄러 (P2) |
| 토큰 `localStorage`·같은 출처 배포 (D-68) | 한 PC를 여러 사람이 공유하는 정비소가 확인됨 / 프론트·백엔드를 다른 도메인에 배포 | `sessionStorage`·메모리 저장 재검토(D-97 S5 조건부) / CORS 허용 목록은 설정값으로 준비됨(D-97, 08 0.1) — 허용할 출처 값만 정함(L3) |

## 6. 확정 전 항목 (💡)

| 항목 | 제안값 | 정하는 곳 | 결과 |
|---|---|---|---|
| 패키지 구조·의존 방향 | CONVENTIONS 2·3장 | 결정 20 (M1 설계 확정) | 확정 (D-20, chagok-docs#46) |
| 예약 상세 패널 조립 패키지 | `screen/booking` | 결정 20 | 확정 (D-20, 구현 chagok-backend#30) |
| 서버·DB 시간대 | Asia/Seoul | `기반` 이슈 | 적용 (B-1 chagok-backend#11: `ClockConfig`·`jdbc.time_zone`·Jackson 일시 형식) |
