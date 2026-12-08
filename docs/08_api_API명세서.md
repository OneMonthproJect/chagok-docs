# 08 API 명세서

> 엔드포인트·요청·응답·에러 코드·격리 테스트 — **API 번호, 요청·응답, 에러 코드, X-xx, JSON 예시의 원본**

상태: 작성됨 (2026-11-22 · 최은정(eunjung01230)) — M1 설계 확정(2026-11-23, chagok-docs#46), 2026-11-23 D-60~D-63 반영(chagok-docs#65·#66), 2026-12-03 P1-보완 일괄 반영(55~61·11 필터·0.4 `CUSTOM_n`, chagok-docs#317·#314·#316·#315 ⑩). 확정 후 바꾸려면 `결정` 이슈 → 이 문서(표 + JSON 예시) + 13 changelog → 코드 PR
근거: 04 기능 명세, 07 ERD, 06 권한, M1 결정 A~D (13 changelog, chagok-docs#12), D-51~D-59 (13 changelog, 결정 이슈 `chagok-docs#20·#21·#22`), D-60~D-63 (계정·온보딩·약관·비활성 정비사 토큰·세부 정책, `chagok-docs#65`). 💡 = 제안값(M1 설계 확정 chagok-docs#46에서 P0-핵심 15건 확정, 💡 해제). ❓ = 결정 필요(문서 끝 목록)
계약 수준 (M1 결정 D): **P0-핵심(01~19)** 은 요청·응답·오류까지 구현 가능한 수준으로 확정. **P0-나머지(20~23, 36~42, 기존 API의 P0-나머지 확장)** 는 경로·메서드·책임·역할·격리·상태 전환·선행 DB 변경까지 확정하고 세부 JSON은 그 기능 착수 PR에서 확정(7장 첫 표). **P1(43~52 포함)** 은 8장 큰 모양만. **P1-보완(55~61, D-96)** 은 8.7~8.12에 요청·응답·오류·JSON까지. 단 계정·온보딩(03의 P1 필드, 24·26·32·35·51·52)과 계정 상태 확인(0.6)은 D-60~D-62로 요청·응답·오류·JSON까지 정했다(8.1).
담당 정비사(D-51) 단계 구분: **P0-핵심**은 DB 스키마(`reservation.assignee_staff_id`)만 있고 요청에 담당 필드가 없다. 서버가 토큰의 계정을 담당으로 채운다. **P0-나머지**부터 16·19 요청의 `assigneeId`, 12 요청의 `mechanicId`, API 36, 409 `MECHANIC_SLOT_CONFLICT`, X13이 생긴다. 응답의 `assignee`도 P0-나머지부터다(아래 예시 중 `assignee`가 있는 것은 P0-나머지 응답 기준). **P0-핵심 구현과 프론트 Mock은 15·17 예시에서 `assignee`를 뺀 모양을 쓴다**(`phone`은 0.5대로 P0-핵심 기준, 마스킹 전. 04 예시는 P0-나머지 모양이다). 이 문장은 P0-핵심 단계 기준이다. P0-나머지가 구현된 뒤(2026-11-27 develop)의 구현과 Mock은 `assignee`가 있고 목록 `phone`을 마스킹한 P0-나머지 모양이다(Mock 불일치는 chagok-frontend#106). 담당 정비사 입력(12·16·19·37)과 36의 "활성 사장·정비사" 중 **비활성 제외는 `staff.active`가 생기는 P1(V3)부터**다(07 4장·5.1, D-57). P0-나머지에서는 그 정비소의 사장·정비사이면 된다(X13).

---

## 0. 공통

### 0.1 기본

| 항목 | 규칙 |
|---|---|
| 주소 | 정비소 API `/api/**`, 서비스 관리자 API `/api/admin/**` |
| 형식 | JSON, UTF-8. 필드 이름은 camelCase |
| 인증 | `Authorization: Bearer {accessToken}`. 로그인 API(01·02)만 토큰 없이. **01·02는 요청에 붙은 `Authorization` 헤더를 읽지 않는다** — 만료·위조 토큰이 붙어 있어도 헤더는 결과에 영향을 주지 않는다(화면에 남은 만료 토큰 때문에 로그인이 401로 막히지 않게, D-72). P1부터 첫 비밀번호 변경 전·약관 동의 전·비활성 계정은 0.6의 계정 상태 확인을 거친다 |
| 로그인 아이디 (01·02, D-72) | `loginId`는 **대소문자를 구분하지 않고** 찾는다(`OWNER_A` = `owner_a`). 비교는 DB 콜레이션 `utf8mb4_0900_ai_ci`(07 6.1)를 따르고 `login_id` UNIQUE도 같은 기준이다(악센트·전각 차이도 같게 볼 수 있다). 서버는 받은 값을 바꾸지 않는다(**앞뒤 공백 자르기**·소문자 변환 없음, `" owner_a "`는 401 `LOGIN_FAILED`). 아이디 앞뒤 공백은 화면(S-01)이 보내기 전에 자른다. 비밀번호는 대소문자를 구분하고 자르지 않는다. 신규 아이디 규칙(P1, 05 11장)은 따로다 |
| 날짜 | `"2026-11-24"` (DATE) |
| 일시 | `"2026-11-24T10:00:00"` (Asia/Seoul, 시간대 표기 없음) |
| 목록 쪽 나누기 | `?page=0&size=20` (M1 설계 확정). 생략하면 page 0·size 20. size 최대 50 — 50을 넘으면 서버가 50으로 줄인다(`PageLimit`, 응답 `size`도 50). page 음수, size 0 이하, 숫자가 아닌 값은 400 `INVALID_INPUT`. 쪽 나누기를 쓰는 API는 05·11과 (P1) 48, (P2-E5) 74, (P2-E4) 75·82뿐 (14는 전부, 15는 기간, 13·25는 `data`가 배열, 36은 `data.items`) |
| 목록 검색·정렬·마지막 쪽 (P2-E5, D-101, chagok-docs#335 확정 issuecomment-7396178143) | 기존 쪽 나누기 계약을 넓히기만 한다(빠진 값은 지금과 같게 동작). ① **마지막 쪽 맞춤**: 05·11·48·(P2-E5) 74는 요청 `page`가 마지막 쪽보다 크면 마지막 쪽을 돌려주고 응답 `page`가 실제 쪽이다(결과가 없으면 0쪽·`items: []`. 예전에는 빈 목록). ② **`sort=필드,방향`**(05·48·74): 하나만 받는다. 방향은 `asc`·`desc`(대소문자 무시). `필드`만 주면 그 필드의 기본 방향, `sort`가 없거나 비면 API 기본 정렬, `필드,`처럼 방향 칸이 비면 400. 허용 필드는 각 API 절의 표. 허용하지 않는 필드·방향, 쉼표가 둘 이상이면 400 `INVALID_INPUT` + `fieldErrors[].field = "sort"`(「허용하지 않는 정렬입니다.」). 정렬 값이 없는(null) 행은 방향과 관계없이 맨 뒤, 같은 값은 id 내림차순(48만 예외로 고객 id 오름차순, 8.4). 쪽을 넘겨도 순서는 검색 결과 전체 기준이다. ③ **`totalAll`**(05·48·74 응답): 검색어 `q` 없이 센 그 목록의 전체 수(`includeInactive`는 요청 그대로). 화면이 「데이터 없음」과 「검색 결과 없음」을 가르는 데 쓴다. ④ 11은 ①만(`sort`·`totalAll` 없음). 표시 개수 선택지(10·20·50)는 화면(09) 일이고 서버 `size` 규칙은 위 행 그대로 |
| 정비소 | 요청에 `shopId`를 받지 않는다. 토큰의 `shop_id`만 쓴다 (I-3) |
| 공통 오류 | 정비소 API(03~23, 36~52, 그 밖의 P1 정비소 API, P2 정비소 API 62~66·67~73·74·75~84)는 모두 401 `AUTH_REQUIRED`(토큰 없음·만료)·403 `FORBIDDEN`(서비스 관리자 토큰)·500 `INTERNAL_ERROR`가 날 수 있다. P1부터 403 `PASSWORD_CHANGE_REQUIRED`·`TERMS_AGREEMENT_REQUIRED`·`ACCOUNT_INACTIVE`(0.6)도 날 수 있고, 정지된 정비소의 정비소 API는 03을 포함해 모두 403 `SHOP_SUSPENDED`(0.6 1b)가 날 수 있다. 서비스 관리자 API(31~35)는 사장·정비사 토큰이면 403 `FORBIDDEN`(X18). 각 API의 "에러" 줄에는 그 밖의 것만 적는다 |
| 요청 본문 안의 id | 경로 id와 본문 `vehicleId`(16)·`customerId`(29, P1)는 그 정비소 것이 아니면 404 `NOT_FOUND`. 본문의 정비 항목 id(`records[].itemId`, `purpose.itemIds`)는 없음·남의 것·쓰지 않는 항목 모두 400 `INVALID_INPUT` + `fieldErrors` (같은 응답이라 남의 것인지 드러나지 않음, X11). **담당 정비사 id(`assigneeId`, `mechanicId`, P0-나머지)도 없음·남의 것·비활성 모두 400 `INVALID_INPUT` + `fieldErrors`** (X13) (P2-E2 3단계) 16 `contactLogId`(연락 기록 id)는 그 정비소 것이 아니면 404가 아니라 400 field `contactLogId` 「연락 기록을 찾을 수 없습니다.」(예약을 만드는 요청의 선택 연결 값이라 칸 오류로 돌려준다, 있는지 드러내지 않음) |
| 공통 오류 — 사업장정보 (P2-E1) | 위 「공통 오류」는 P2-E1 정비소 API 67~73에도 그대로다. 그리고 사업장 필수정보를 채우지 않은 정비소의 **사장** 토큰은 0.6 5번의 허용 API 6개(03·67·68·69·70·73) 밖의 모든 정비소 API에서 403 `SHOP_PROFILE_REQUIRED`가 날 수 있다. 정비사·서비스 관리자에게는 없다. 각 API의 "에러" 줄에 다시 적지 않는다 |
| 입력 상한 (D-84) | 검색어 `q`(05·(P2-E5) 48)는 공백·하이픈을 빼기 전 50자 이하(넘으면 「50자 이하로 입력해 주세요.」), `records[]`(12)·`purpose.itemIds`(16·19)는 20개 이하. 넘으면 형식 검증 단계(소유 확인보다 먼저)에서 400 `INVALID_INPUT`, `fieldErrors[].field`는 `q`·`records`·`purpose.itemIds`. 새 에러 코드·응답 모양 없음 |
| 요청 ID (D-85) | 서버가 요청마다 만드는 요청 ID는 서버 로그 전용이다. 응답 본문·헤더에 넣지 않는다 |
| 로그인 시도 제한 (01·02, D-97) | 01과 02는 따로 센다. ① **계정 기준**: 같은 계정(있는 계정은 계정 id, 없는 아이디는 받은 `loginId`를 로그인 아이디 비교 콜레이션 `utf8mb4_0900_ai_ci`(07 6.1)의 비교 키(DB `WEIGHT_STRING`)로 바꾼 값 — DB가 같은 아이디로 찾는 값(대소문자·악센트·전각·제로폭 문자·`ß`=`ss` 등)은 같은 키다(아니면 `ówner_a`로 틀린 뒤 `owner_a`를 보내 응답 차이로 계정이 드러남) — **없는 아이디도 똑같이 센다**)에 `LOGIN_FAILED`가 **연속 5회**면 그 뒤 **5분** 동안 비밀번호를 확인하지 않고 429. 실패 기록은 마지막 실패 뒤 15분이 지나면 지운다. **5분 제한이 끝나면 그 계정 기록도 지우고 1회부터 다시 센다**(그래서 5분마다 최대 5회 시도). 로그인 성공(200)이면 그 계정 기록을 지운다. `SHOP_SUSPENDED`·`ACCOUNT_INACTIVE`(비밀번호는 맞음)는 세지도 지우지도 않는다. ② **IP 기준**: 같은 접속 IP(서버가 받은 연결 주소. `X-Forwarded-For` 같은 헤더는 믿지 않는다)에서 형식 검증을 통과한 01·02 요청이 **1분에 30회**를 넘으면 그 1분이 끝날 때까지 429(성공·실패 모두 셈). ③ 응답은 429 `LOGIN_TOO_MANY_ATTEMPTS` + `Retry-After` 헤더(남은 초, 올림). 문구는 계정이 있든 없든, 계정 기준이든 IP 기준이든 같다. 영구 잠금은 없다. ④ 기록은 서버 메모리에만 둔다. 종류(접속 IP·실제 계정·없는 아이디)마다 최대 10,000개이고, 실제 계정과 없는 아이디는 따로 둔다(없는 아이디를 무더기로 보내도 실제 계정 기록이 밀려나지 않게). 가득 차면 만료된 기록부터 지우고, 그래도 차 있으면 **제한 중이 아닌** 가장 오래된 기록을 지운다. 제한 중인 기록은 만료 전에 지우지 않으며, 모두 제한 중이면 새 아이디·IP는 기록하지 않는다(이 경우 없는 아이디 표만 가득 차면 새 없는 아이디는 세지 못한다 — 5분 안에 서로 다른 없는 아이디 5만 회 실패가 필요하고 IP 한도가 함께 막는다). 서버를 다시 켜면 모두 풀린다(시연 중 걸리면 5분 기다리거나 재시작). 위 값은 기본값이고 설정 `chagok.login-limit.*`(환경변수)로 바꾼다 |
| 요청 본문 상한 (D-97) | 요청 본문은 **1MB(1,048,576바이트) 이하**. 넘으면 본문을 끝까지 읽지 않고 400 `INVALID_INPUT`, `fieldErrors` 빈 배열(0.2 「본문을 읽을 수 없음」과 같은 처리, 새 코드 없음). 정상 요청 중 가장 큰 12(기록 20개·메모)도 수 KB다 |
| 응답 보안 헤더 (D-97) | 모든 API 응답에 Spring Security 기본 헤더(`X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Cache-Control: no-cache, no-store, max-age=0, must-revalidate`)와 `Content-Security-Policy: default-src 'none'; frame-ancestors 'none'`, `Referrer-Policy: no-referrer`, `Permissions-Policy: camera=(), microphone=(), geolocation=()`을 붙인다. `Strict-Transport-Security: max-age=31536000`은 운영 프로필(`prod`)에서 HTTPS 요청에만 보낸다(로컬·시연 HTTP에는 없음). 서버 이름·버전 헤더는 보내지 않는다. 요청이 앱 필터에 닿기 전에 Tomcat이 끊는 오류(431 요청 헤더 초과 등)에는 이 헤더가 붙지 않는다(chagok-backend#201 사후 리뷰, chagok-docs#322). 화면 정적 파일의 헤더·CSP는 배포 방식에 따른다(11 5장) |
| 조회 응답 캐시 (chagok-docs#361, 2026-12-07 결정, 30 추가 chagok-docs#375) | 재점검 대상(14)·신규·재방문 고객 집계(30)·오늘 운영 브리핑(57)·운영 분석(58)은 서버가 응답을 **정비소별로 최대 60초** 기억해 같은 조건의 다음 요청에 돌려줄 수 있다(30·58은 같은 `from`·`to`일 때, 서울 날짜가 바뀌면 새로 계산). 그래서 **응답이 최대 60초 늦을 수 있다.** 그 정비소에 쓰기 요청(POST·PUT·PATCH·DELETE)이 오면 그 정비소의 기억은 즉시 비워지고(서비스 관리자의 쓰기는 전체), 오류 응답은 기억하지 않는다. DB를 API 밖에서 직접 바꾸거나 시드를 다시 넣은 경우에는 최대 60초 뒤에 반영된다. 서버 한 대 가정이며(메모리에 둠, 재시작하면 비워짐) 문자 초안 28은 대상이 아니다. 위 `Cache-Control`은 브라우저·프록시 쪽 헤더라 이 서버 쪽 기억과 별개다. 요청·응답 모양과 권한(57·58 사장 전용, 30은 사장·정비사 공통이며 응답이 같아 캐시를 함께 쓴다)은 바뀌지 않는다 |
| 다른 출처 요청 (CORS, D-97) | 기본은 다른 출처의 브라우저 요청을 허용하지 않는다(화면은 같은 출처, 개발은 Vite 프록시 — D-68). 설정 `chagok.cors.allowed-origins`(환경변수, 기본 비어 있음)에 출처를 적었을 때만 그 출처에 `GET`·`POST`·`PUT`·`PATCH`·`DELETE`(`PUT`은 63·68·70 같은 저장 API)와 요청 헤더 `Authorization`·`Content-Type`을 허용하고, 쿠키 같은 자격 정보는 허용하지 않는다(`Bearer` 헤더 방식). 허용한 출처에는 429의 `Retry-After`(위 ③)를 화면이 읽을 수 있게 `Access-Control-Expose-Headers: Retry-After`를 보낸다. 설정에 모든 출처(`*`)·와일드카드(`https://*.example` 등)·`null` 출처가 있으면 설정 실수로 보고 서버를 띄우지 않는다(출처는 하나씩 적는다). 허용 목록을 설정했을 때 허용하지 않은 출처의 요청(사전 요청 포함)은 403이고 본문은 공통 JSON이 아니다(Spring CORS 처리). 목록이 비어 있으면 CORS 처리를 켜지 않는다 |
| 주행거리·연식 (D-63 B03·B04) | 주행거리(`mileage`·`latestMileage`·`externalMileage`, 10의 쿼리 `mileage` 포함)는 **정수 0~2,000,000**(km). 연식(`modelYear`)은 **1980 ~ 현재 연도 + 1**이고 현재 연도는 서버 `Clock`(Asia/Seoul)으로 계산한다. 범위 밖은 400 `INVALID_INPUT` + 그 필드의 `fieldErrors`. 정수가 아닌 값은 요청 본문이면 0.2(본문을 읽을 수 없음)대로 400 `INVALID_INPUT` + `fieldErrors` 빈 배열, 쿼리(10의 `mileage`)면 그 필드의 `fieldErrors`(지금 `GlobalExceptionHandler` 동작, chagok-docs#227). 둘 다 선택 입력이며 차량에 비어 있으면 정비 시작 때 필수(D-58)인 것은 그대로 |
| 기간 쿼리 날짜 (2차 통합 안정화 D5, chagok-docs#315) | 기간을 받는 조회의 `from`·`to`(15·30·42·(P1-보완) 58·(P2-E4) 82)는 **1000-01-01 ~ 9999-12-30**. 조회 끝을 `to + 1일 00:00`으로 쓰므로 9999-12-31이면 DB가 받지 못한다. 범위 밖은 기간 규칙(시작 > 끝, 최대 일수)보다 먼저 400 `INVALID_INPUT` + 그 필드(`from`·`to`)의 `fieldErrors`. 새 에러 코드·응답 모양 없음. 날짜를 DATE끼리만 비교하는 11의 `from`·`to`는 해당 없음 |
| 예시 값 | 07 시드 구성의 값. 오늘(D)은 예시에서 `2026-11-24`로 둔다. 담당 정비사 이름은 시드 계정 이름(사장 `owner_a` 박사장, 정비사 `mech_a` 김정비) |

### 0.2 공통 응답

성공:

```json
{
  "success": true,
  "data": { },
  "error": null
}
```

실패 (모든 에러 응답은 이 모양 하나):

```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "INVALID_INPUT",
    "message": "입력값을 확인해 주세요.",
    "fieldErrors": [
      { "field": "reservedAt", "reason": "30분 단위로 입력해 주세요." }
    ],
    "details": null
  }
}
```

`fieldErrors`는 `INVALID_INPUT`일 때만 채우고(예외: 사업자등록번호 중복 409 `CONFLICT`, 아래 D-104), 그 밖에는 빈 배열. 요청 본문을 읽을 수 없을 때(JSON 형식이 깨졌거나 값의 타입이 맞지 않음. 예: `reservedAt` 형식 오류, `version`이 숫자가 아님)는 400 `INVALID_INPUT`이고 어느 필드인지 알려 주지 않으므로 `fieldErrors`도 빈 배열이다. `details`는 화면이 다음 행동을 안내하는 데 필요한 값만 담는다(`RESERVATION_ACTIVE_EXISTS`·`MECHANIC_SLOT_CONFLICT`, P1 50의 `HAS_ACTIVE_RESERVATION`의 `{ "reservationId": 3 }`, (P2-E4) `INSUFFICIENT_STOCK`의 `{ "partId": 5, "available": 2 }`). 그 밖에는 `null`(43·46·49의 `HAS_ACTIVE_RESERVATION`도 `null`).

(D-104, P2-E1) **사업자등록번호 중복의 409 `CONFLICT`만 예외로 `fieldErrors`를 채운다** — 32·54·68에서 다른 정비소에 등록된 번호면 `fieldErrors: [{ "field": "brn", "reason": "다른 정비소에 등록된 사업자등록번호입니다." }]`. 응답에 그 번호를 가진 정비소의 id·이름은 싣지 않는다. 화면은 이 칸 오류로 사업자등록번호 칸에 문구를 붙인다(32의 사장 아이디 중복 `CONFLICT`는 지금처럼 `fieldErrors` 빈 배열이라 둘을 구분한다).

```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "CONFLICT",
    "message": "이미 사용 중인 값입니다.",
    "fieldErrors": [
      { "field": "brn", "reason": "다른 정비소에 등록된 사업자등록번호입니다." }
    ],
    "details": null
  }
}
```

(P2-E1) `OUTSIDE_BUSINESS_HOURS`(16·19)의 `details`는 `{ "reason": "CLOSURE" }`처럼 걸린 이유 하나다(0.4 운영시간 충돌 이유). `fieldErrors`는 빈 배열이다.

**오류 응답과 화면 처리 (05 POL-120~129)**

| 상황 | 응답 | 화면 |
|---|---|---|
| 입력 오류 | 400 `INVALID_INPUT` + `fieldErrors` | 필드 옆에 메시지, 입력값 유지 |
| 운영시간이 아닌 예약 일시 (P2-E1, 16·19) | 400 `OUTSIDE_BUSINESS_HOURS` + `details.reason` | 입력값 유지, 이유(영업시간 밖·정기 휴무·휴게·임시 휴무)를 보여 주고 다른 일시를 고르게 함. 자동으로 다시 보내지 않는다 |
| 같은 차량 유효 예약 | 409 `RESERVATION_ACTIVE_EXISTS` + `details.reservationId` | 기존 예약 상세 패널을 열어 확인·변경 안내 |
| 담당 중복 (P0-나머지) | 409 `MECHANIC_SLOT_CONFLICT` + `details.reservationId` | 겹친 예약을 보여 주고 다른 시각·다른 담당 선택 안내 |
| 다른 직원이 먼저 수정 | 409 `CONCURRENT_MODIFICATION` | 덮어쓰지 않음. 최신 내용을 다시 불러와 보여주고 다시 수정하게 함 |
| 재고 부족 (P2-E4) | 409 `INSUFFICIENT_STOCK` + `details.partId`·`details.available` | 입력값 유지, 그 부품의 현재고(`available`)를 보여 주고 사람이 수량을 고쳐 다시 저장. 자동으로 다시 보내지 않는다 |
| 인증 만료 | 401 `AUTH_REQUIRED` | 로그인 안내 → 로그인 화면 |
| 로그인 시도 제한 (01·02, D-97) | 429 `LOGIN_TOO_MANY_ATTEMPTS` + `Retry-After` | S-01이 서버 문구를 그대로 보이고 입력값 유지. 자동으로 다시 보내지 않는다 |
| 권한 없음 | 403 `FORBIDDEN` | 권한 안내 |
| 첫 비밀번호 변경·약관 동의 전 (P1, 0.6) | 403 `PASSWORD_CHANGE_REQUIRED`·`TERMS_AGREEMENT_REQUIRED` | 권한 안내가 아니라 03을 다시 불러 S-01의 해당 단계로 보냄 (09 S-01) |
| 사업장 필수정보 미완료 사장 (P2-E1, 0.6 5번) | 403 `SHOP_PROFILE_REQUIRED` | 권한 안내가 아니라 03을 다시 불러 `shopProfileRequired`로 사업장정보 입력 단계로 보냄(위 행과 같은 처리) |
| 비활성 계정 (P1, 0.6) | 403 `ACCOUNT_INACTIVE` | 토큰을 지우고 로그인 화면으로, 사용할 수 없는 계정 안내 |
| 정지된 정비소 (0.6 1b) | 403 `SHOP_SUSPENDED` | 토큰을 지우고 로그인 화면으로, 정지 안내(로그인 응답의 `SHOP_SUSPENDED`와 같은 안내). 권한 안내가 아님 |
| 없음·남의 데이터 | 404 `NOT_FOUND` | "찾을 수 없습니다" (있는지 여부를 드러내지 않음) |
| 서버 오류 | 500 `INTERNAL_ERROR` | 공통 오류 안내, 입력값 유지. 서버는 그 요청의 변경을 모두 되돌린다(트랜잭션) |
| 네트워크 오류·응답 없음 | (응답 없음). 요청 시작부터 응답 본문 읽기 완료까지 **10초**를 넘긴 시간 초과, 응답 본문을 읽지 못한 경우도 같다. 프론트는 `status 0`·`NETWORK_ERROR`로 처리한다(서버 `ErrorCode` 아님) | 입력값 유지. 저장됐는지 목록·이력에서 확인한 뒤 사람이 다시 저장. **자동으로 다시 보내지 않는다** |

목록 응답의 `data`:

```json
{
  "items": [ ],
  "page": 0,
  "size": 20,
  "totalElements": 10,
  "totalPages": 1
}
```

### 0.3 에러 코드 (`ErrorCode`와 1:1)

| 코드 | HTTP | 언제 | 단계 |
|---|---|---|---|
| `AUTH_REQUIRED` | 401 | 토큰 없음·만료·위조 | P0-핵심 |
| `LOGIN_FAILED` | 401 | 아이디 없음·비밀번호 틀림 (같은 응답) | P0-핵심 |
| `LOGIN_TOO_MANY_ATTEMPTS` | 429 | 01·02 로그인 시도 제한(계정 기준 연속 실패·IP 기준 요청 수, 0.1). `Retry-After` 헤더에 남은 초. 계정이 있는지와 관계없이 같은 응답 | D-97 |
| `FORBIDDEN` | 403 | 역할이 맞지 않음 (서비스 관리자 → 정비소 API, 사장·정비사 → 서비스 관리자 API(X18, D-63 B10), 정비사 → 사장 전용 API). `/api/**`의 `HEAD` 요청도 모두 거부한다 — 이 문서의 API에 HEAD 호출이 없고, Spring이 HEAD를 GET 처리에 연결해 GET에만 건 사장 전용 규칙을 지나가지 못하게(유효한 토큰이면 403, 토큰이 없거나 만료·위조면 401. HEAD 응답이라 본문(`code`)은 없고 상태 코드만 온다, chagok-backend#274) | P0-핵심 |
| `NOT_FOUND` | 404 | 없거나 다른 정비소 것 (D-12) | P0-핵심 |
| `INVALID_INPUT` | 400 | 검증 실패, 잘못된 JSON, 타입 불일치, 30분 단위 아님 | P0-핵심 |
| `RESERVATION_PAST_DATE` | 400 | 예약 날짜가 어제 이전 (D-23) | P0-핵심 |
| `OUTSIDE_BUSINESS_HOURS` | 400 | 운영시간을 설정한 정비소에서 예약이 **차지하는 칸 중 하나라도**(16, 19는 `reservedAt`이나 `slotCount`가 바뀔 때) 영업시간 밖·정기 휴무·휴게·임시 휴무에 걸림. `details`에 `{ "reason": "OUTSIDE_HOURS"·"CLOSED_DAY"·"BREAK"·"CLOSURE" }`(0.4). 메시지 「운영시간이 아닌 일시입니다. 영업시간·휴무일을 확인해 주세요.」. 운영시간 미설정이면 나지 않는다 (8.14) | P2-E1 |
| `RESERVATION_ACTIVE_EXISTS` | 409 | 같은 차량에 유효 예약(예약 + 예약 날짜 ≥ 오늘, 또는 진행중)이 있음 (D-22, D-52) | P0-핵심 |
| `INVALID_STATUS_TRANSITION` | 409 | 허용되지 않은 예약·고객·차량·정비사·정비소 상태 변경. P1: 이미 그 상태인데 같은 요청(43~47, 이미 익명화한 고객에 49, 이미 비활성인 정비사에 50, 이미 정지·이용 중인 정비소에 33·34 — chagok-docs#216), 익명화 고객에 43·44·45·29와 고객 정보 수정(22)·차량 정보 수정(23)·차량 추가(08)·그 고객 차량의 정비 기록 수정(37)·지난 예약 정정(40)(K22, chagok-docs#305), 비활성 고객 차량의 비활성화·활성화(46·47), 비활성 고객·차량에 새 예약·예약 변경·방문 접수·정비 기록·차량 추가(16·19·39·12·08) (D-56, chagok-docs#282). P2-E4: 이미 그 상태인 부품의 79·80, 사용 안 함 부품의 구매 입고·반품 입고(81) (8.13) | P0-핵심 |
| `CONFLICT` | 409 | 유일 제약 위반 (P1 계정 발급 26·32의 아이디 중복 등, P2-E4 77·78 품번 중복(대소문자 무시), D-104 32·54·68 사업자등록번호 중복(`fieldErrors` `brn`, 0.2)) | P0-핵심 |
| `CONCURRENT_MODIFICATION` | 409 | 읽은 뒤 다른 직원이 먼저 바꿈 (`version` 불일치, D-42) | P0-핵심 |
| `INTERNAL_ERROR` | 500 | 그 밖 | P0-핵심 |
| `MECHANIC_SLOT_CONFLICT` | 409 | 같은 담당에 **시간이 겹치는** 유효 예약이 있음 (D-51, D-21 개정, PM 승인 chagok-docs#315 issuecomment-7467969729: 시작~끝 구간이 겹침, 끝 = 다음 시작은 겹치지 않음. 모두 1칸이면 「같은 시작 시각」과 같다). `details`에 `{ "reservationId": n }` — 여럿이면 시작이 가장 이른 것 | P0-나머지 |
| `ASSIGNEE_CHANGE_CLOSED` | 409 | 담당 재배정 마감(예약 날짜 전날까지)이 지났거나 지난 날짜 예약 (D-53). 진행중 예약은 `INVALID_STATUS_TRANSITION` | P0-나머지 |
| `EDIT_PERIOD_EXPIRED` | 403 | 정비사의 수정·정정 기간(3일) 초과 (D-53·D-55) | P0-나머지 |
| `SHOP_SUSPENDED` | 403 | 정지된 정비소 계정 로그인, 그리고 이미 받은 토큰의 정비소 API 요청(0.6 1b, D-97 S6) | P1 (기존 토큰은 P2-B4) |
| `PASSWORD_CHANGE_REQUIRED` | 403 | 임시 비밀번호 상태(`password_change_required = true`, 사장·정비사)에서 0.6 허용 API 밖 호출 (D-60) | P1 |
| `TERMS_AGREEMENT_REQUIRED` | 403 | 현재 버전 서비스 이용약관에 동의하지 않은 정비소의 사장이 0.6 허용 API 밖 호출 (D-61) | P1 |
| `SHOP_PROFILE_REQUIRED` | 403 | 사업장 필수정보(68의 6칸 + 70의 7개 요일)를 아직 채우지 않은 정비소의 사장이 0.6 5번 허용 API(03·67·68·69·70·73) 밖 호출. 메시지 「사업장 기본 정보와 운영시간을 먼저 입력해 주세요.」 | P2-E1 |
| `HAS_ACTIVE_RESERVATION` | 409 | 유효 예약이 있어 비활성화·익명화·정비사 비활성화 불가 (D-56·D-57). 정비사 비활성화(50)만 `details`에 `{ "reservationId": n }`(그 정비사 담당 유효 예약 중 가장 이른 것, chagok-docs#216) | P1 |
| `HAS_HISTORY` | 409 | 이력(정비 기록·예약(취소·노쇼 포함)·연락 기록)이 있어 고객 삭제 불가 (D-56, chagok-docs#282) | P1 |
| `RETENTION_NOT_REACHED` | 409 | 보관 5년이 지나지 않음 (D-56) | P1 |
| `ACCOUNT_INACTIVE` | 403 | 비활성 정비사 계정 로그인(D-57), 비활성화 전에 받은 토큰으로 정비소 API 호출(D-62) | P1 |
| `INSUFFICIENT_STOCK` | 409 | 출고로 현재고가 0 아래가 됨(81의 폐기·공급업체 반품, 정비 사용 `STOCK` — 12·84에서는 `partId` 오름차순으로 처음 부족한 부품 하나만 알린다). `details`에 `{ "partId": n, "available": 현재고 }`. 메시지 「재고가 부족합니다. 현재고를 확인해 주세요.」. 음수 재고는 허용하지 않는다(8.13) | P2-E4 |

`message`는 화면에 그대로 보여 줄 수 있는 한국어 문장. 405·406·415 같은 표준 예외와 요청 본문 상한 초과(0.1, D-97)도 `INVALID_INPUT`으로 감싸고, HTTP 상태도 원래 상태(405·406·413·415)가 아니라 **400**으로 보낸다(`GlobalExceptionHandler`가 코드의 상태를 쓰는 지금 동작, PM 확인 2026-12-03, chagok-docs#320 사후 리뷰). 406은 요청의 `Accept`로 응답 형식을 맞출 수 없을 때이며, 오류 응답은 `Accept`와 관계없이 JSON 공통 응답으로 나간다. 코드가 던진 `ResponseStatusException`은 상태를 지켜 401·403·404는 각각 `AUTH_REQUIRED`·`FORBIDDEN`·`NOT_FOUND`, 그 밖 4xx는 `INVALID_INPUT`, 5xx는 `INTERNAL_ERROR`로 감싼다. 서블릿 컨테이너가 `/error`로 넘기는 오류(보안 방화벽이 거부한 잘못된 경로 400, 431 등)도 같은 규칙으로 감싸고 `fieldErrors`는 빈 배열이다(이슈 chagok-backend#17, 구현 chagok-backend#130).

DB 제약 위반의 처리 (M1 결정 A): `CONFLICT`는 사용자가 고칠 수 있는 유일 제약 위반(P1 아이디 중복 등)에만 쓴다. 복합 FK·CHECK 위반은 서버 검증이 먼저 막아야 하는 것이므로, 실제로 나면 서버 버그로 보고 500 `INTERNAL_ERROR`(트랜잭션 롤백, 내부 정보 미노출)로 응답한다. `DataIntegrityViolationException`을 모두 `CONFLICT`로 바꾸지 않는다. JPA `@Version` 충돌(`OptimisticLockException`)은 `CONCURRENT_MODIFICATION`이다.

P2-E1(8.14)이 기존 코드를 쓰는 곳: `CONFLICT` — 32·54·68의 다른 정비소와 같은 사업자등록번호(D-104 서버 검사 + D-107 DB UNIQUE `uk_shop_brn_key` — 동시 저장에서 진 요청도 같은 응답, `fieldErrors` `brn`)와 71의 같은 날짜 임시 휴무. `CONCURRENT_MODIFICATION` — 68·70·54(D-104)의 `version`이 다름(서버가 `shop` 행을 잠근 뒤 직접 비교, JPA `@Version` 아님), 68에서 상태조회와 잠금 사이에 사업자등록번호가 바뀜. 둘 다 메시지는 위 코드의 기본 문구 그대로다. 71의 `INVALID_INPUT` 칸 문구 「오늘 이후 날짜를 골라 주세요.」는 새 코드가 아니라 `fieldErrors`의 `reason`이다.

### 0.4 값 목록 (enum)

| 이름 | 값 |
|---|---|
| 역할 `role` | `OWNER` 사장 · `MECHANIC` 정비사 · `ADMIN` 서비스 관리자 |
| 점검 주기 상태 `status` | `UNKNOWN` 미확인 · `AHEAD` 여유 · `SOON` 임박 · `DUE` 도래 |
| 도래 근거 `dueReason` | `DATE` 날짜 · `KM` 주행거리 · `null` |
| 정비 구분 `type` | `REPLACE` 교체 · `INSPECT` 점검 · `EXTERNAL` 외부 · `DECLINE` 거절. 입력(12)은 P0-핵심 `REPLACE`·`INSPECT`, P0-나머지부터 `EXTERNAL`·`DECLINE`(13 2026-11-22). 조회 응답(10 `baseRecord.type`, 11·17 `records[].type`)에는 시드·기존 기록 때문에 P0-핵심에서도 4개가 모두 나올 수 있다(07 3.7·7.2) |
| 출처 `source` | `SHOP` 우리 정비소 · `CUSTOMER_STATEMENT` 고객 진술 |
| 점검 결과 `inspectResult` (P0-나머지) | `GOOD` 양호 · `CAUTION` 주의 |
| 예약 상태 `status` | `RESERVED` 예약 · `IN_PROGRESS` 진행중(P0-나머지, D-52) · `COMPLETED` 방문 완료 · `CANCELED` 취소 · `NO_SHOW` 노쇼(P0-나머지) |
| 예약 이력 종류 `kind` (P0-나머지, `reservation_revision`) | `STATUS` 상태 정정 · `MEMO` 메모 정정 · `ASSIGNEE` 담당 재배정 |
| 연락 결과 `result` (P1, `contact_log`, 29) | `RESERVED` 예약함 · `ABSENT` 부재 · `ALREADY_DONE` 이미 정비함 · `CONTACTED` 연락함 · `WRONG_NUMBER` 번호 오류 · `REFUSED` 연락 거부 (04 F-CON-02, D-59, 07 4.3 CHECK와 같음) |
| 항목 `code` | 기본 6개 `ENGINE_OIL` · `AIR_CLEANER` · `AC_FILTER` · `BRAKE_PAD` · `TIRE` · `BATTERY`(정비소마다 있음). P1-보완부터 사장이 56으로 더한 항목은 `CUSTOM_n`(n은 그 정비소의 가장 큰 n + 1, D-100 chagok-docs#316, 07 3.6). S-07 약식 도면 위치는 기본 6개에만 있다(새 항목은 도면에 찍지 않음) |
| 요일 `weekday` (P2-E1, 69·70, 07 4.6 `ck_shop_business_hours_weekday`와 같음) | `MONDAY` · `TUESDAY` · `WEDNESDAY` · `THURSDAY` · `FRIDAY` · `SATURDAY` · `SUNDAY`. 70 요청은 이 순서 그대로 7개 |
| 운영시간 충돌 이유 `reason` (P2-E1, 16·19 `details.reason`, 70·71 `conflicts[].reason`) | `CLOSURE` 임시 휴무 · `CLOSED_DAY` 정기 휴무 · `OUTSIDE_HOURS` 영업시간 밖(시작 시각 < 여는 시각 또는 ≥ 닫는 시각) · `BREAK` 휴게(휴게 시작 ≤ 시작 시각 < 휴게 종료). 한 일시가 여럿에 걸리면 이 순서로 앞의 하나만. (D-21 개정, PM 승인 chagok-docs#315 issuecomment-7467969729) 여러 칸 예약은 차지하는 칸의 시작 시각(`reservedAt`, +30분, …)마다 이 판정을 하고 **가장 이른 걸린 칸**의 이유 하나를 준다 — 그래서 끝 시각이 닫는 시각과 같으면 통과다(예: 닫는 시각 18:00이면 17:00 2칸 통과, 3칸 `OUTSIDE_HOURS`) |
| 오늘 휴무 종류 `closedType` (P2-E1, 67 `today`) | `REGULAR` 정기 휴무 · `CLOSURE` 임시 휴무 · `null`(영업일). 같은 날이면 임시 휴무가 먼저(사용자 결정 2026-12-04, chagok-docs#335 issuecomment-7403963857) |
| 사업자 확인 `brnCheck.status` (P2-E1, 68) | `ACTIVE` 계속사업자로 확인(60의 `ACTIVE`·`DEMO_EXCEPTION`) · `UNCHECKED` 조회 실패·키 없음으로 확인하지 못했지만 저장함(❓2 결정 issuecomment-7399583991) |
| 정비소 상태 `status` (P1, 31·33·34) | `ACTIVE` 이용 중 · `SUSPENDED` 정지 (07 3.2 CHECK와 같음) |
| 부품 분류 `category` (P2-E4, 75·77·78) | `OIL` 오일 · `FILTER` 필터 · `BRAKE` 브레이크 · `ELECTRIC` 전기 · `IGNITION` 점화 · `TIRE` 타이어 · `CONSUMABLE` 소모품 · `ETC` 기타 (정해진 목록, 07 4.5 `ck_part_category`와 같음). 요청 값은 대소문자 구분(`oil` → 400) |
| 동의 변경 계기 `source` (P2-B5, 66) | `REGISTER` 고객 등록(06) · `UPDATE` 고객 수정(22) · `ANONYMIZE` 익명화(49, 동의가 켜져 있었을 때만) |
| 문자 템플릿 유형 `type` (P2-A2, 62~65) | `CYCLE` 주기 도래·임박 안내(28이 쓰는 본문). 이 밖의 값은 400 `INVALID_INPUT` (8.15) |
| 부품 단위 `unit` (P2-E4) | `EA` 개(정수만) · `L` 리터(소수 둘째 자리까지). 만든 뒤 바꿀 수 없다. 요청 값은 대소문자 구분(`ea` → 400) |
| 재고 상태 `stockStatus` (P2-E4, 75 `stock`) | `OUT` 품절(현재고 0) · `LOW` 부족(0 < 현재고 ≤ 안전재고, 안전재고가 0이면 없음) · `OK` 정상(그 밖). 서버가 판정하고 저장하지 않는다. 75 `stock` 요청 값은 대소문자 구분(`low` → 400) |
| 재고 이동 유형 `type` (P2-E4, 81·82, 12·84) | `INITIAL` 최초 재고(77) · `PURCHASE_IN` 구매 입고 · `RETURN_IN` 반품 입고(쓰지 않은 부품을 되돌림) · `DISPOSE` 폐기 · `SUPPLIER_RETURN` 공급업체 반품 · `STOCKTAKE` 실사 조정 · `MAINTENANCE_OUT` 정비 사용 · `MAINTENANCE_CORRECTION` 정비 사용 보정 (07 4.5 `ck_stock_movement_type`과 같음). 81에서 보낼 수 있는 것은 `PURCHASE_IN`·`RETURN_IN`·`DISPOSE`·`SUPPLIER_RETURN`·`STOCKTAKE` 5개. `MAINTENANCE_OUT`은 12, `MAINTENANCE_CORRECTION`은 84가 남긴다(81로는 보내지 못함). 요청 값은 대소문자 구분(`dispose` → 400) |
| 사용 부품 출처 `source` (P2-E4, 12·83·84) | `STOCK` 정비소 재고(**현재고를 줄인다**) · `EXTERNAL` 외부 구매 · `CUSTOMER` 고객 지참 (07 4.5 `ck_maintenance_part_usage_source`와 같음). `EXTERNAL`·`CUSTOMER`는 사용 기록만 남기고 재고·이동을 건드리지 않는다. 요청 값은 대소문자 구분(`stock` → 400 `parts[i].source` 「출처를 골라 주세요.」) |

### 0.5 연락처 표시

목록 응답(04·05·14·15)의 `phone`은 P0-나머지부터 서버가 마스킹한 값(`010-****-0001`, F-CUS-07). 상세 응답(07·09·17)과 문자 초안(28)의 `phone`은 전체 번호(D-40). 아래 목록 예시 중 05·14·15는 P0-핵심 기준(마스킹 전)이고, 04 예시는 P0-나머지 모양(마스킹 후)이다.

마스킹 규칙 (D-63 B07, 서버 한 곳): 저장된 값에서 숫자만 센다(하이픈 무시). 숫자를 n자리라 하면

| n | 표시 | 예 |
|---|---|---|
| 9 이상 | 앞 머리(`02`로 시작하면 2자리, 아니면 3자리) + `-` + 가운데 숫자 수만큼 `*` + `-` + 뒤 4자리 | `010-0000-0001` → `010-****-0001`, `02-123-4567` → `02-***-4567`, `0311234567` → `031-***-4567` |
| 5~8 | 앞 숫자 수만큼 `*` + `-` + 뒤 4자리 | `1588-1234` → `****-1234` |
| 4 이하 | 숫자 수만큼 `*` | — |

- 가운데 자리는 항상 가린다. 원래 하이픈 위치는 따르지 않는다(입력 형식이 달라도 같은 번호면 같은 표시).
- 빈 값(익명화 고객 등, P1)은 빈 값 그대로.

### 0.6 계정 상태 확인 (P1, D-60~D-62)

보호된 정비소 API(`/api/**` 중 `/api/admin/**`를 뺀 것) 요청마다 서버가 토큰의 `staffId`로 `staff`를 읽어 아래 순서로 확인한다. 이 확인은 **역할·경로 확인(사장 전용 경로 등)보다 먼저** 한다. 그래서 비활성·임시 비밀번호 상태의 정비사가 사장 전용 API를 불러도 `FORBIDDEN`이 아니라 아래 상태 코드가 나간다(06 2.1, 11 3.3.1). 토큰에 상태를 넣지 않으므로 비밀번호를 바꾸거나 약관에 동의한 뒤 **같은 토큰**으로 바로 다음 단계로 간다(재로그인 불필요, 새로 고침해도 서버 상태 기준).

| 순서 | 조건 | 응답 | 허용 API |
|---|---|---|---|
| 1 | 토큰의 `staffId`에 해당하는 `staff` 행이 없음 (서명·만료가 유효해도) | 401 `AUTH_REQUIRED` | — |
| 1b | 그 `staff` 행의 `shop_id` 정비소가 정지(`shop.status = 'SUSPENDED'`, D-97 S6, 토큰의 `shopId`가 아님. 정비소 행이 없으면 1번과 같은 401) | 403 `SHOP_SUSPENDED` | 없음 (03도 막는다. 화면은 토큰을 지우고 로그인으로). 정비소가 정지이면 비활성 정비사도 이 응답이다(01 로그인과 같은 순서) |
| 2 | `staff.active = false` (정비사, V3부터) | 403 `ACCOUNT_INACTIVE` | 없음 (화면은 토큰을 지우고 로그인으로) |
| 3 | `password_change_required = true` (사장·정비사) | 403 `PASSWORD_CHANGE_REQUIRED` | 03 `GET /api/me`, 24 `POST /api/me/password` |
| 4 | 역할 사장이고 그 정비소에 현재 약관 버전 동의 기록이 없음 | 403 `TERMS_AGREEMENT_REQUIRED` | 03, 24, 52 `POST /api/me/terms-agreement` |
| 5 (P2-E1) | 역할 사장이고 그 정비소의 사업장 필수정보가 미완료(`shop.profile_completed_at`이 NULL, 07 4.6) | 403 `SHOP_PROFILE_REQUIRED` | 03 `GET /api/me`, 67 `GET /api/shop/profile`, 68 `PUT /api/shop/profile`, 69 `GET /api/shop/business-hours`, 70 `PUT /api/shop/business-hours`, 73 `GET /api/shop/address-search` |
| — | 모두 통과 | 정상 처리 | 역할·경로 규칙대로 |

- 정비사에게는 4번(약관)을 적용하지 않는다(D-61).
- **5번 (P2-E1, 계약 chagok-docs#335 issuecomment-7382745373 3장, 구현 chagok-backend#250)**: 사장만이다. 정비사는 사장이 미완료여도 업무를 계속하고, 서비스 관리자는 대상이 아니다. 순서는 1 → 1b → 2 → 3 → 4 → 5라 비밀번호 변경·약관 동의가 먼저다.
  - 허용은 위 6개의 **메서드 + 경로가 정확히 일치**할 때만이다(경로 끝 `/`·대소문자·인코딩된 글자 같은 변형, 다른 메서드는 허용하지 않음). 임시 휴무 71·72와 24·52는 허용이 아니다 — 그래서 4번을 지나 5번에 있는 사장이 52를 다시 보내면 403 `SHOP_PROFILE_REQUIRED`다(8.1 52).
  - 완료 = 68로 필수 6칸(`name`·`phone`·`ownerName`·`ownerPhone`·`brn`·`shopAddress`)이 차 있고 70으로 7개 요일이 정해짐. 마지막 저장(68 또는 70) 때 서버가 완료 시각을 남기고, **같은 토큰**으로 다음 요청부터 정상이다. 완료 시각은 지우지 않는다.
  - 마이그레이션(V8) 뒤 기존 정비소의 사장은 다음 요청부터 5번이다(값을 채우지 않음, 07 4.6). 시연 시드 정비소는 완료 상태로 둔다(DB 담당).
  - 화면은 03 `shopProfileRequired`로 같은 단계를 보여 줄 뿐이고, 새로 고침·직접 주소·다른 API로 건너뛰어도 서버가 막는다(X19~X21과 같은 방식, X23, `AccountStatusFilterTest`가 확인, 9장).
  - 이 403은 정상 온보딩 흐름이라 보안 감사 로그를 남기지 않는다(3·4번과 같음).
- `/api/admin/**`는 이 확인 대상이 아니다. 서비스 관리자 토큰은 `platform_admin` 계정이라 `staff` 상태가 없고, 사장·정비사 토큰으로 `/api/admin/**`를 부르면 계정 상태와 관계없이 403 `FORBIDDEN`이다(X18).
- 정비소 정지(`SHOP_SUSPENDED`)는 로그인과 이미 발급된 토큰 모두 막는다(1b, D-97 S6). 재개(34)하면 같은 토큰으로 다시 쓸 수 있다. 정지 정비소의 비활성 정비사는 로그인도 기존 토큰도 `SHOP_SUSPENDED`다(1b가 2번보다 먼저). 요청마다 정비소 1건을 더 읽는다(11 3.3.1).
- 1~3·4의 판정은 서버가 하고 화면 라우팅은 03 응답으로 같은 단계를 보여 줄 뿐이다. 화면에서 단계를 건너뛰어도 서버가 막는다(X19~X21).
- P0(시드 시연 계정)은 `password_change_required = false`라 3번에 걸리지 않는다. 4번은 A·B 정비소의 약관 동의 행을 시연 시드가 넣으므로(2026-12-07 변경, chagok-backend#259, 07 4.4·7.1) `owner_a`·`owner_b`는 약관 동의 없이 업무 API가 열린다. 최초 로그인 흐름(3 → 4 → 5번)은 정비소 C의 사장 `owner_c`(임시 비밀번호, 동의 행 없음, 필수정보 일부 비움)로 확인한다(07 7.1).

## 1. API 목록

| 번호 | 메서드 | 경로 | 기능 | 단계 | 권한 |
|---|---|---|---|---|---|
| 01 | POST | `/api/auth/login` | F-AUTH-01 | P0-핵심 | 없음 |
| 02 | POST | `/api/admin/auth/login` | F-AUTH-02 | P0-핵심 | 없음 |
| 03 | GET | `/api/me` | F-AUTH-01 | P0-핵심 | 사장·정비사 |
| 04 | GET | `/api/home` | F-HOME-01 | P0-핵심 (`assignee`는 P0-나머지부터) | 사장·정비사 |
| 05 | GET | `/api/customers` | F-CUS-01 | P0-핵심 | 사장·정비사 |
| 06 | POST | `/api/customers` | F-CUS-02 | P0-핵심 | 사장·정비사 |
| 07 | GET | `/api/customers/{customerId}` | F-CUS-04 | P0-핵심 | 사장·정비사 |
| 08 | POST | `/api/customers/{customerId}/vehicles` | F-CUS-03 | P0-핵심 | 사장·정비사 |
| 09 | GET | `/api/vehicles/{vehicleId}` | F-CUS-05 | P0-핵심 | 사장·정비사 |
| 10 | GET | `/api/vehicles/{vehicleId}/item-status` | F-CYC-01, F-VIS-01 | P0-핵심 | 사장·정비사 |
| 11 | GET | `/api/vehicles/{vehicleId}/visits` | F-CUS-05 | P0-핵심 | 사장·정비사 |
| 12 | POST | `/api/vehicles/{vehicleId}/visits` | F-MNT-01·02·03 | P0-핵심 (`mechanicId`는 P0-나머지부터) | 사장·정비사 |
| 13 | GET | `/api/items` | F-MNT-01, F-RSV-01 | P0-핵심 | 사장·정비사 |
| 14 | GET | `/api/targets` | F-TGT-01 | P0-핵심 | 사장·정비사 |
| 15 | GET | `/api/reservations` | F-RSV-02·05 | P0-핵심 (`assignee`·`assigneeId` 쿼리는 P0-나머지부터) | 사장·정비사 |
| 16 | POST | `/api/reservations` | F-RSV-01 | P0-핵심 (`assigneeId`는 P0-나머지부터, 선택 `contactLogId`는 P2-E2 3단계) | 사장·정비사 |
| 17 | GET | `/api/reservations/{reservationId}/panel` | F-RSV-03 | P0-핵심 (`assignee`는 P0-나머지부터) | 사장·정비사 |
| 18 | POST | `/api/reservations/{reservationId}/complete` | F-RSV-04 | P0-핵심 (진행중에서 완료는 P0-나머지) | 사장·정비사 |
| 19 | PATCH | `/api/reservations/{reservationId}` | F-RSV-06 | P0-핵심 (`assigneeId` 재배정은 P0-나머지부터) | 사장·정비사 |
| 20 | POST | `/api/reservations/{reservationId}/cancel` | F-RSV-07 | P0-나머지 (선택 `cancelReason`은 P2-E2 3단계) | 사장·정비사 |
| 21 | POST | `/api/reservations/{reservationId}/no-show` | F-RSV-08 | P0-나머지 | 사장·정비사 |
| 22 | PATCH | `/api/customers/{customerId}` | F-CUS-06 | P0-나머지 | 사장·정비사 |
| 23 | PATCH | `/api/vehicles/{vehicleId}` | F-CUS-06 | P0-나머지 | 사장·정비사 |
| 24 | POST | `/api/me/password` | F-AUTH-03 | P1 | 사장·정비사 |
| 25 | GET | `/api/staff` | F-STF-01 | P1 | 사장 |
| 26 | POST | `/api/staff` | F-STF-01 | P1 | 사장 |
| 27 | PATCH | `/api/items/{itemId}` | F-ITEM-01 | P1 | 사장 |
| 28 | GET | `/api/targets/{customerId}/message-draft` | F-CON-01 | P1 | 사장·정비사 |
| 29 | POST | `/api/contacts` | F-CON-02 | P1 | 사장·정비사 |
| 30 | GET | `/api/stats/customers` | F-STAT-01 | P1 | 사장·정비사 |
| 31 | GET | `/api/admin/shops` | F-ADM-01 | P1 | 서비스 관리자 |
| 32 | POST | `/api/admin/shops` | F-ADM-01 | P1 | 서비스 관리자 |
| 33 | POST | `/api/admin/shops/{shopId}/suspend` | F-ADM-02 | P1 | 서비스 관리자 |
| 34 | POST | `/api/admin/shops/{shopId}/resume` | F-ADM-02 | P1 | 서비스 관리자 |
| 35 | POST | `/api/admin/shops/{shopId}/owner-password-reset` | F-ADM-02 | P1 | 서비스 관리자 |
| 36 | GET | `/api/staff/assignees` | F-RSV-01·06, F-MNT-01·04 (담당 후보: id·이름·역할·`colorIndex`, 활성만) | P0-나머지 | 사장·정비사 |
| 37 | PATCH | `/api/records/{recordId}` | F-MNT-04 | P0-나머지 | 사장·정비사(조건) |
| 38 | GET | `/api/records/{recordId}/revisions` | F-MNT-04 | P0-나머지 | 사장·정비사 |
| 39 | POST | `/api/reservations/{reservationId}/start` | F-RSV-09 | P0-나머지 | 사장·정비사 |
| 40 | POST | `/api/reservations/{reservationId}/correct` | F-RSV-10 | P0-나머지 | 사장·정비사(조건) |
| 41 | GET | `/api/reservations/{reservationId}/revisions` | F-RSV-06·10 | P0-나머지 | 사장·정비사 |
| 42 | GET | `/api/reservations/summary?from=&to=` | F-RSV-05 (월 보기 날짜별 건수·상태별 건수) | P0-나머지 | 사장·정비사 |
| 43 | POST | `/api/customers/{customerId}/deactivate` | F-CUS-10 | P1 | 사장 |
| 44 | POST | `/api/customers/{customerId}/activate` | F-CUS-10 | P1 | 사장 |
| 45 | DELETE | `/api/customers/{customerId}` | F-CUS-10 (이력 없을 때만) | P1 | 사장 |
| 46 | POST | `/api/vehicles/{vehicleId}/deactivate` | F-CUS-10 | P1 | 사장 |
| 47 | POST | `/api/vehicles/{vehicleId}/activate` | F-CUS-10 | P1 | 사장 |
| 48 | GET | `/api/customers/retention-due` | F-CUS-11 | P1 | 사장 |
| 49 | POST | `/api/customers/{customerId}/anonymize` | F-CUS-11 | P1 | 사장 |
| 50 | POST | `/api/staff/{staffId}/deactivate` | F-STF-01 | P1 | 사장 |
| 51 | POST | `/api/staff/{staffId}/password-reset` | F-STF-01 (정비사 임시 비밀번호 재발급, D-60 A09) | P1 | 사장 |
| 52 | POST | `/api/me/terms-agreement` | F-AUTH-04 (서비스 이용약관 동의, D-61) | P1 | 사장 |
| 53 | GET | `/api/admin/shops/{shopId}` | F-ADM-01 (정비소 정보 조회) | P1 | 서비스 관리자 |
| 54 | PATCH | `/api/admin/shops/{shopId}` | F-ADM-01 (정비소 정보 수정, D-70 예외 chagok-docs#296) | P1 | 서비스 관리자 |
| 55 | GET | `/api/vehicles/{vehicleId}/visits/{visitKey}` | F-CUS-05 (방문 상세 S-11, D-99 chagok-docs#314) | P1-보완 | 사장·정비사 |
| 56 | POST | `/api/items` | F-ITEM-01 (새 항목 추가, D-100 chagok-docs#316) | P1-보완 | 사장 |
| 57 | GET | `/api/insights/briefing` | F-STAT-01 (운영 브리핑 S-13) | P1-보완 | 사장 |
| 58 | GET | `/api/insights/report?from=&to=` | F-STAT-01 (운영 분석 S-12, P2-E2·E3로 확장 — 8.10) | P1-보완·P2 | 사장 |
| 59 | GET | `/api/admin/address-search?keyword=&page=` | F-ADM-01 (정비소 주소 검색, 공공데이터) | P1-보완 | 서비스 관리자 |
| 60 | POST | `/api/admin/business-status` | F-ADM-01 (사업자 상태조회, 공공데이터) | P1-보완 | 서비스 관리자 |
| 61 | GET | `/api/vehicle-models` | F-CUS-02·03·06 (차종 칸 추천: 우리 정비소 등록 차종) | P1-보완 | 사장·정비사 |
| 62 | GET | `/api/message-templates` | F-CON-01 확장 (문자 템플릿 목록·쓸 수 있는 변수, P2-A2 — 상세 8.15) | P2-A·B(A2, D-96, 계약 chagok-docs#323) | 사장 |
| 63 | PUT | `/api/message-templates/{type}` | F-CON-01 확장 (템플릿 저장) | P2-A·B(A2) | 사장 |
| 64 | DELETE | `/api/message-templates/{type}` | F-CON-01 확장 (기본 문장으로 되돌리기) | P2-A·B(A2) | 사장 |
| 65 | POST | `/api/message-templates/preview` | F-CON-01 확장 (저장하지 않은 본문 미리보기) | P2-A·B(A2) | 사장 |
| 66 | GET | `/api/customers/{customerId}/consent-history` | 동의 이력 (P2-B5, 04 기능 ID 없음 — 상세 8.16) | P2-A·B(B5, D-96, 계약 chagok-docs#323) | 사장·정비사 |
| 67 | GET | `/api/shop/profile` | P2-E1 (사업장정보 조회 + 오늘 운영시간, 04 기능 ID 없음 — 상세 8.14) | P2 확장(E1, D-101 ③④⑤, PM 승인 chagok-docs#315 issuecomment-7372049685, 번호 chagok-docs#335 issuecomment-7382745373 확정) | 사장·정비사 |
| 68 | PUT | `/api/shop/profile` | P2-E1 (사업장정보 저장) | P2 확장(E1) | 사장 |
| 69 | GET | `/api/shop/business-hours` | P2-E1 (운영시간·임시 휴무 조회) | P2 확장(E1) | 사장·정비사 |
| 70 | PUT | `/api/shop/business-hours` | P2-E1 (운영시간 저장 + 걸린 예약 안내) | P2 확장(E1) | 사장 |
| 71 | POST | `/api/shop/closures` | P2-E1 (임시 휴무 추가 + 걸린 예약 안내) | P2 확장(E1) | 사장 |
| 72 | DELETE | `/api/shop/closures/{date}` | P2-E1 (임시 휴무 삭제) | P2 확장(E1) | 사장 |
| 73 | GET | `/api/shop/address-search?keyword=&page=` | P2-E1 (사장용 주소 검색, 59와 같은 서비스) | P2 확장(E1) | 사장 |
| 74 | GET | `/api/vehicles` | F-CUS-01·10 확장 (S-05 「차량」 보기, 04 기능 ID 없음 — P2-E5, 상세 4장 74) | P2 확장(E5, D-101, PM 승인 chagok-docs#315 issuecomment-7371973194, 번호 chagok-docs#335 확정) | 사장·정비사 |
| 75 | GET | `/api/parts` | P2-E4 (부품 목록·검색·분류·재고 상태 필터, 04 기능 ID 없음 — 상세 8.13) | P2 확장(E4, D-101 ①, PM 승인 chagok-docs#315 issuecomment-7371973194, 번호 chagok-docs#335 예약) | 사장·정비사 |
| 76 | GET | `/api/parts/{partId}` | P2-E4 (부품 상세) | P2 확장(E4) | 사장·정비사 |
| 77 | POST | `/api/parts` | P2-E4 (부품 등록 + 최초 재고) | P2 확장(E4) | 사장 |
| 78 | PATCH | `/api/parts/{partId}` | P2-E4 (부품 정보 수정) | P2 확장(E4) | 사장 |
| 79 | POST | `/api/parts/{partId}/deactivate` | P2-E4 (사용 안 함) | P2 확장(E4) | 사장 |
| 80 | POST | `/api/parts/{partId}/activate` | P2-E4 (다시 쓰기) | P2 확장(E4) | 사장 |
| 81 | POST | `/api/parts/{partId}/movements` | P2-E4 (입출고·실사 조정) | P2 확장(E4) | 사장 |
| 82 | GET | `/api/parts/{partId}/movements` | P2-E4 (재고 이동 이력) | P2 확장(E4) | 사장·정비사 |
| 83 | GET | `/api/vehicles/{vehicleId}/visits/{visitKey}/parts` | P2-E4 (방문 사용 부품 조회) | P2 확장(E4 정비 사용) | 사장·정비사 |
| 84 | PUT | `/api/vehicles/{vehicleId}/visits/{visitKey}/parts` | P2-E4 (방문 사용 부품 교체, 재고 차감·보정) | P2 확장(E4 정비 사용) | 사장·정비사(정비사는 37과 같은 조건) |

F-NTF-01(아침 알림)은 알림 시간·허용 여부를 브라우저에 저장하므로(04 F-NTF-01, D-59) API가 없다. 36~42는 P0-나머지, 43~52는 P1이다. **55~61은 P1-보완**(D-96, chagok-docs#315 ⑩)이고 요청·응답·오류·JSON은 8.7~8.12에 정했다(계약 원본 chagok-docs#317·#314·#316 댓글을 구현된 동작과 대조해 옮김). 62부터는 P2 A·B가 chagok-docs#323 계약 댓글에서 정한다. **75~84는 P2 확장 E4(재고)** 가 쓴다(chagok-docs#335 계약 issuecomment-7396500191에서 예약). 75~82와 정비 사용(12의 `parts`·83·84)은 8.13에 요청·응답·오류·JSON까지 정했다(정비 사용은 계약 chagok-docs#335 issuecomment-7396500191과 구현 chagok-backend#255를 대조해 옮김). **43~49(D-56)는 05 POL-46(법적 근거 확인, 담당 PM) 확인 후 구현 착수**(문서는 확정, 구현 이슈는 확인 뒤에 연다).

**67~73은 P2 확장 E1(사업장정보·운영시간)** 이 쓴다(chagok-docs#335 계약 issuecomment-7382745373에서 예약). 요청·응답·오류·JSON은 8.14에 정했고, 같은 기능의 03 `shopProfileRequired`·0.6 5번·16·19 `OUTSIDE_BUSINESS_HOURS`도 각 절에 적었다.

---

## 2. 인증

### 01 POST `/api/auth/login` — 사장·정비사 로그인

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| loginId | string | ○ | 1~50자 |
| password | string | ○ | 1~100자 |

로그인은 이미 있는 계정을 받으므로 신규 아이디 규칙(6~20자)·비밀번호 조합 규칙(8~20자, 05 11장)을 적용하지 않는다. 시연 계정 `1234`도 그대로 로그인한다(D-44, D-60). 임시 비밀번호 계정·약관 동의 전 사장도 로그인은 성공하고(200), 응답 `staff`의 상태 필드(03, P1)로 남은 단계를 안다.

```json
{ "loginId": "owner_a", "password": "********" }
```

| 응답 data | 타입 | 설명 |
|---|---|---|
| accessToken | string | JWT |
| tokenType | string | `"Bearer"` |
| expiresIn | number | 초. 43200 (12시간) |
| staff | object | 03 응답과 같은 모양 |

```json
{
  "success": true,
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiJ9.example.signature",
    "tokenType": "Bearer",
    "expiresIn": 43200,
    "staff": { "staffId": 1, "name": "박사장", "role": "OWNER", "shopId": 1, "shopName": "차곡카센터" }
  },
  "error": null
}
```

에러: `LOGIN_FAILED`, `INVALID_INPUT`, (P1) `SHOP_SUSPENDED`·`ACCOUNT_INACTIVE`, (D-97) `LOGIN_TOO_MANY_ATTEMPTS`

서버가 확인하는 순서: 요청 형식(400) → (D-97) IP 기준 제한(429) → (D-97) 계정 기준 제한(429, 제한 중이면 비밀번호를 확인하지 않음) → 아이디·비밀번호(없는 아이디와 틀린 비밀번호는 같은 `LOGIN_FAILED`, 실패 기록) → (P1) 정비소 정지 `SHOP_SUSPENDED` → (P1) 정비사 비활성 `ACCOUNT_INACTIVE`. 비밀번호가 맞은 뒤에만 계정 상태를 알려 주므로, 비밀번호를 모르는 사람은 계정이 있는지·정지·비활성인지 알 수 없다.

P1부터 응답 `staff`에 03과 같은 계정 상태 필드(`passwordChangeRequired`·`termsAgreementRequired`·`termsVersion`)가 붙고, (P2-E1)부터 `shopProfileRequired`(03과 같은 판정 — 사업장 필수정보가 미완료인 사장이면 true, 0.6 5번)도 붙는다. 예(임시 비밀번호로 처음 로그인하는 정비사):

```json
"staff": { "staffId": 2, "name": "김정비", "role": "MECHANIC", "shopId": 1, "shopName": "차곡카센터", "passwordChangeRequired": true, "termsAgreementRequired": false, "termsVersion": null, "shopProfileRequired": false }
```

### 02 POST `/api/admin/auth/login` — 서비스 관리자 로그인

요청은 01과 같다. 토큰에 `shop_id`가 없다. 응답 `admin`은 `{ adminId, name, role }`이고 `role`은 항상 `"ADMIN"`이다.

```json
{
  "success": true,
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiJ9.admin.signature",
    "tokenType": "Bearer",
    "expiresIn": 43200,
    "admin": { "adminId": 1, "name": "운영관리자", "role": "ADMIN" }
  },
  "error": null
}
```

에러: `LOGIN_FAILED`, `INVALID_INPUT`, (D-97) `LOGIN_TOO_MANY_ATTEMPTS` (요청 검증·로그인 시도 제한이 01과 같고 기록은 01과 따로 센다. `LOGIN_FAILED`는 0.3 정의대로 아이디 없음·비밀번호 틀림을 같은 응답으로)

### 03 GET `/api/me` — 내 계정

```json
{
  "success": true,
  "data": { "staffId": 1, "name": "박사장", "role": "OWNER", "shopId": 1, "shopName": "차곡카센터" },
  "error": null
}
```

P1부터(D-60·D-61) 01 응답의 `staff`와 이 응답에 계정 상태 필드를 더한다. 03은 임시 비밀번호·약관 동의 전 상태에서도 부를 수 있다(0.6). 화면은 다시 로그인하거나 새로 고침할 때 이 값으로 남은 단계부터 보여 준다.

| 응답 data (P1 추가) | 타입 | 설명 |
|---|---|---|
| passwordChangeRequired | boolean | `staff.password_change_required`. true면 비밀번호 변경(24) 단계 |
| termsAgreementRequired | boolean | 사장이고 그 정비소에 현재 약관 버전 동의 기록이 없으면 true. 정비사는 항상 false |
| termsVersion | string/null | `termsAgreementRequired`가 true일 때 동의할 약관 버전(화면 표시·52 요청 값). 아니면 null |
| shopProfileRequired | boolean | (P2-E1) 사장이고 그 정비소의 사업장 필수정보가 미완료(`shop.profile_completed_at` NULL)면 true — 0.6 5번과 같은 판정. 정비사는 항상 false. 01 응답 `staff`에도 같은 필드가 있다 |

```json
{
  "success": true,
  "data": {
    "staffId": 1, "name": "박사장", "role": "OWNER", "shopId": 1, "shopName": "차곡카센터",
    "passwordChangeRequired": false,
    "termsAgreementRequired": true,
    "termsVersion": "2026-11-23",
    "shopProfileRequired": false
  },
  "error": null
}
```

위 예시는 약관 동의 전 사장의 상태다.

(P2-E1) 약관 동의(52)를 마친 뒤 사업장정보를 아직 채우지 않은 사장:

```json
{
  "success": true,
  "data": {
    "staffId": 1, "name": "박사장", "role": "OWNER", "shopId": 1, "shopName": "차곡카센터",
    "passwordChangeRequired": false,
    "termsAgreementRequired": false,
    "termsVersion": null,
    "shopProfileRequired": true
  },
  "error": null
}
```

`termsVersion` 값 형식(예시의 날짜 문자열)과 현재 버전을 두는 곳(서버 설정)은 약관 전문이 확정될 때 함께 정한다(04 F-AUTH-04). 에러: (P1) `ACCOUNT_INACTIVE`·`SHOP_SUSPENDED`(정지된 정비소는 03도 막는다, 0.6 1b, P2-B4). 03은 임시 비밀번호·약관 동의 전·(P2-E1) 사업장정보 미완료 상태의 허용 API라 계정 상태 403(`PASSWORD_CHANGE_REQUIRED`·`TERMS_AGREEMENT_REQUIRED`·`SHOP_PROFILE_REQUIRED`)이 오지 않는다. 서버가 어긋나 03이 이 403을 받으면 화면은 S-01로 다시 보내지 않고 오류로 보여 준다(S-01↔03 반복 이동 방지, 사람이 다시 시도).

## 3. 홈

### 04 GET `/api/home`

| 응답 data | 타입 | 설명 |
|---|---|---|
| date | date | 오늘 |
| todayReservationCount | number | 오늘 예약 중 취소 제외 |
| todayContactCount | number | 오늘 연락할 고객 수 (04 F-HOME-01) |
| todayReservations | array | 15의 항목과 같은 모양(P0-나머지부터 `assignee { staffId, name, colorIndex }` 포함, (D-21 개정) 소요 칸 `slotCount` 포함, 상태에 `IN_PROGRESS` 가능), 시각 순, **취소 포함**(상태 라벨로 구분. `todayReservationCount`는 취소 제외 그대로, D-63 B05). P0-핵심은 이 오늘 목록이 홈의 예약 목록이고, P0-나머지부터 홈 캘린더가 15·42로 날짜별 예약을 불러온다 |

```json
{
  "success": true,
  "data": {
    "date": "2026-11-24",
    "todayReservationCount": 3,
    "todayContactCount": 5,
    "todayReservations": [
      {
        "reservationId": 5,
        "reservedAt": "2026-11-24T09:00:00",
        "slotCount": 1,
        "status": "IN_PROGRESS",
        "needsAction": false,
        "version": 0,
        "vehicleId": 5,
        "plateNumber": "90마0005",
        "customerId": 5,
        "customerName": "정우성",
        "phone": "010-****-0005",
        "purposeSummary": "엔진오일",
        "assignee": { "staffId": 2, "name": "김정비", "colorIndex": 1 }
      },
      {
        "reservationId": 1,
        "reservedAt": "2026-11-24T10:00:00",
        "slotCount": 1,
        "status": "RESERVED",
        "needsAction": false,
        "version": 0,
        "vehicleId": 4,
        "plateNumber": "78라0004",
        "customerId": 4,
        "customerName": "최지은",
        "phone": "010-****-0004",
        "purposeSummary": "엔진오일",
        "assignee": { "staffId": 2, "name": "김정비", "colorIndex": 1 }
      },
      {
        "reservationId": 2,
        "reservedAt": "2026-11-24T14:30:00",
        "slotCount": 1,
        "status": "RESERVED",
        "needsAction": false,
        "version": 0,
        "vehicleId": 7,
        "plateNumber": "22사0007",
        "customerId": 7,
        "customerName": "서민준",
        "phone": "010-****-0007",
        "purposeSummary": "기타",
        "assignee": { "staffId": 1, "name": "박사장", "colorIndex": 0 }
      }
    ]
  },
  "error": null
}
```

위 예시는 **P0-나머지 모양**이다(`assignee` 포함, `phone` 마스킹 0.5, 07 7.3 시드 3건). P0-핵심에서는 `assignee`가 없고 `phone`은 전체 번호(`010-0000-0005`)이며, 진행중(90마0005) 항목도 없다(진행중은 P0-나머지).

## 4. 고객·차량

### 05 GET `/api/customers?q=&page=&size=&sort=` — 검색·목록

`q`는 고객명·연락처·차량번호 일부(공백·하이픈 무시). 비우면 전체(최근 등록순).

P1부터: 항목에 고객 지표 `lastVisitDate`·`visitCount`·`hasUpcomingCheck`(F-CUS-09, 34-4 — 아래 표, 07과 같은 정의). 쿼리 `includeInactive`(기본 false. true면 비활성 고객도 포함)와 항목의 `status`(고객 상태)는 D-56(34-1)에서 더한다. 익명화한 고객(`ANONYMIZED`)은 `includeInactive`와 관계없이 목록에 나오지 않는다(chagok-docs#282). 차량번호 중복을 막지 않는 것은 그대로. P1부터 05는 `screen/visit`이 조립한다(D-80, 경로·기존 필드 그대로).

(P2-E5, D-101) 쿼리 `sort`와 응답 `totalAll`, 마지막 쪽 맞춤을 더한다(0.1 「목록 검색·정렬·마지막 쪽」). `sort`를 빼면 지금과 같은 최근 등록순이다.

| sort 필드 | 기본 방향 | 정렬 값 |
|---|---|---|
| `createdAt` (기본) | desc | 등록순(고객 id 순). desc = 지금의 최근 등록순 |
| `lastVisitDate` | desc | 항목의 `lastVisitDate`. 방문이 없으면 맨 뒤 |
| `name` | asc | 이름(문자 코드 순 — 한글은 가나다순) |
| `visitCount` | desc | 항목의 `visitCount` |
| `vehicleCount` | desc | 차량 수(`vehicles[]` 길이) |
| `nextDueDate` | asc | 그 고객 차량들의 항목 중 가장 이른 다음 정비 예정일(10의 `nextDueDate`와 같은 값). 없으면 맨 뒤 |

같은 값이면 고객 id 내림차순. `createdAt`은 지금처럼 DB가 쪽을 나누고, 나머지는 검색 결과 전체를 정렬한 뒤 쪽을 자른다(그래서 2쪽도 전체 기준 순서).

| 응답 data | 타입 | 설명 |
|---|---|---|
| items[].customerId, name, phone, consent | number, string, string, boolean | 모두 값 있음. phone은 P0-나머지부터 마스킹(0.5) |
| items[].vehicles[] | array | `{ vehicleId, plateNumber }`. 차량이 없으면 `[]` |
| items[].status | string | (P1, D-56) 고객 상태 `ACTIVE`·`INACTIVE`. 기본(`includeInactive=false`)은 `ACTIVE`만 나온다. 익명화(`ANONYMIZED`)는 어느 경우에도 나오지 않는다 |
| items[].lastVisitDate | string(date)/null | (P1) 그 고객 차량들의 가장 늦은 방문일. 방문 = 서로 다른 `visit_key`이고 외부 기록만 있는 방문은 세지 않으며, 방문일은 그 방문에서 외부가 아닌 기록의 가장 늦은 기록일(11과 같음, D-77). 방문이 없으면 null |
| items[].visitCount | number | (P1) 그 고객 차량들의 방문 수(위 「방문」 정의, 04 F-STAT-01·05 POL-45). 없으면 0 |
| items[].hasUpcomingCheck | boolean | (P1) 어느 차량이든 07의 `dueCount + soonCount > 0`이면 true(같은 판정, 동의와 무관). 차량이 없거나 모두 여유·미확인이면 false |
| page, size, totalElements, totalPages | number | 쪽 나누기(0.1). 결과가 없으면 `items: []`, `totalElements: 0` (화면 문구는 09 S-05). (P2-E5) 요청 쪽이 마지막 쪽보다 크면 `page`는 마지막 쪽 |
| totalAll | number | (P2-E5) 검색어 `q` 없이 센 전체 고객 수(`includeInactive`는 요청 그대로, 익명화 제외). `q`가 없으면 `totalElements`와 같다 |

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "customerId": 1,
        "name": "김민수",
        "phone": "010-****-0001",
        "consent": true,
        "vehicles": [ { "vehicleId": 1, "plateNumber": "12가0001" } ],
        "status": "ACTIVE",
        "lastVisitDate": "2026-05-20",
        "visitCount": 2,
        "hasUpcomingCheck": true
      }
    ],
    "page": 0,
    "size": 20,
    "totalElements": 1,
    "totalPages": 1,
    "totalAll": 1
  },
  "error": null
}
```

에러: `INVALID_INPUT`(쪽 나누기 값 0.1, `q` 50자 초과 0.1, (P2-E5) `sort` 0.1).

### 06 POST `/api/customers` — 신규 고객 + 첫 차량

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| name | string | ○ | 1~50자 |
| phone | string | ○ | 숫자·하이픈, 9~20자 |
| consent | boolean | ○ | 기본 false를 화면이 보냄 |
| vehicle.plateNumber | string | ○ | 1~20자, 공백 제거 |
| vehicle.model | string | ○ | 1~50자 (D-58) |
| vehicle.modelYear | number | | 1980 ~ 현재 연도 + 1 (0.1). 비어 있으면 정비 시작(방문 접수 39) 또는 정비 기록 첫 저장(12) 때 필수 |
| vehicle.mileage | number | | 정수 0~2,000,000 (0.1). 비어 있으면 `modelYear`와 같이 정비 시작 또는 정비 기록 첫 저장 때 필수. 칼럼은 `vehicle.latest_mileage`(07 3.5), 응답(07·09·17)에서는 `latestMileage` |

```json
{
  "name": "정우성",
  "phone": "010-0000-0005",
  "consent": true,
  "vehicle": { "plateNumber": "90마0005", "model": "아반떼", "modelYear": 2019, "mileage": null }
}
```

```json
{
  "success": true,
  "data": { "customerId": 5, "vehicleId": 5 },
  "error": null
}
```

차량번호 중복은 막지 않는다(에러 없음). 고객과 첫 차량은 한 트랜잭션(둘 중 하나가 실패하면 둘 다 저장 안 됨). 에러: `INVALID_INPUT`

### 07 GET `/api/customers/{customerId}` — 고객 상세

| 응답 data | 타입 | 설명 |
|---|---|---|
| customerId, name, phone, consent | number, string, string, boolean | phone 전체(D-40) |
| version | number | 동시 수정 확인용 번호(0부터). 고객 수정(22) 요청에 그대로 보낸다 (POL-124). `vehicles[]`에는 없다 |
| vehicles[].vehicleId, plateNumber, model | number, string, string | `model`은 서버 검증으로 필수(D-58)라 값이 있다 |
| vehicles[].modelYear, latestMileage | number/null | 비어 있을 수 있음(07 3.5) |
| status | string | (P1, D-56) 고객 상태 `ACTIVE`·`INACTIVE`·`ANONYMIZED` |
| vehicles[].active | boolean | (P1, D-56) 그 차량 자신의 값(07 3.5). 고객이 비활성이어도 바뀌지 않는다. 화면은 고객 `status`가 `INACTIVE`이면 차량도 비활성으로 보인다(04 F-CUS-10) |
| noShowCount | number | (P2-B2a) 그 고객 모든 차량(비활성 포함)의 최근 12개월 노쇼 횟수. 상태가 `NO_SHOW`인 예약만, 예약 날짜가 (서울 오늘 − 12개월) 이후면 센다. 0 포함 항상 값이 있다 |
| lastVisitDate, visitCount, hasUpcomingCheck | string(date)/null, number, boolean | (P1) 고객 지표(F-CUS-09). 정의는 05 표와 같다(05·07 같은 계산, `hasUpcomingCheck`는 아래 `vehicles[]`의 `dueCount + soonCount > 0`이 하나라도 있는지) |
| vehicles[].dueCount, soonCount | number | 오늘(서버 `Clock`) 기준, 그 차량의 **사용하는(`active`) 정비 항목** 중 상태가 `DUE`인 항목 수·`SOON`인 항목 수. 10을 주행거리 없이 부른 결과와 같은 기준(날짜 기준, P1부터 월평균 반영 F-CYC-03도 그대로 따름). P0는 6개 항목 모두 사용 (D-63 B01) |

```json
{
  "success": true,
  "data": {
    "customerId": 10,
    "name": "오세훈",
    "phone": "010-0000-0010",
    "consent": true,
    "version": 0,
    "status": "ACTIVE",
    "lastVisitDate": "2026-03-02",
    "visitCount": 3,
    "hasUpcomingCheck": true,
    "noShowCount": 0,
    "vehicles": [
      { "vehicleId": 10, "plateNumber": "55차0010", "model": "쏘나타", "modelYear": 2018, "latestMileage": 97000, "active": true, "dueCount": 0, "soonCount": 1 },
      { "vehicleId": 11, "plateNumber": "66카0011", "model": "K3", "modelYear": null, "latestMileage": null, "active": true, "dueCount": 0, "soonCount": 0 }
    ]
  },
  "error": null
}
```

위 예시는 P1 모양이다(고객 `status`, 차량마다 `active`). 비활성·익명화 고객도 상세는 조회된다(기존 기록 조회 가능, 04 F-CUS-10). 익명화한 고객(F-CUS-11)은 이름이 "(삭제된 고객)", `phone`이 빈 값이다. 에러: `NOT_FOUND` (X1)

### 08 POST `/api/customers/{customerId}/vehicles` — 차량 추가

요청은 06의 `vehicle`과 같다(`model` 필수, `modelYear`·`mileage` 선택).

```json
{ "plateNumber": "66카0011", "model": "K3", "modelYear": null, "mileage": null }
```

```json
{ "success": true, "data": { "customerId": 10, "vehicleId": 11 }, "error": null }
```

에러: `NOT_FOUND`(없는 고객·다른 정비소 고객 — 차량을 저장하지 않음, X17, D-63 B11), `INVALID_INPUT` (`model` 누락, 주행거리·연식 범위(0.1)), `INVALID_STATUS_TRANSITION` (P1 비활성·익명화 고객에 차량 추가)

### 09 GET `/api/vehicles/{vehicleId}` — 차량 정보

| 응답 data | 타입 | 설명 |
|---|---|---|
| vehicleId, plateNumber, model | number, string, string | `model`은 값이 있다(D-58) |
| modelYear, latestMileage | number/null | 비어 있을 수 있음(07 3.5) |
| version | number | 동시 수정 확인용 번호(0부터). 차량 수정(23) 요청에 그대로 보낸다 (POL-124). 고객의 `version`과 별개다 |
| active | boolean | (P1, D-56) 그 차량 자신의 값(07 3.5). 고객이 비활성이어도 바뀌지 않는다 |
| customer | object | `{ customerId, name, phone, consent }`, phone 전체(D-40) |

```json
{
  "success": true,
  "data": {
    "vehicleId": 4,
    "plateNumber": "78라0004",
    "model": "K5",
    "modelYear": 2020,
    "latestMileage": 45000,
    "active": true,
    "version": 0,
    "customer": { "customerId": 4, "name": "최지은", "phone": "010-0000-0004", "consent": true }
  },
  "error": null
}
```

위 예시는 P1 모양이다(`active`). 비활성 차량·비활성 고객의 차량도 조회된다(04 F-CUS-10). 고객이 익명화되었으면 `customer.phone`은 빈 값이다. 에러: `NOT_FOUND` (X2)

### 10 GET `/api/vehicles/{vehicleId}/item-status?mileage=` — 항목 상태 · 저장 전 미리보기

`mileage`를 주면 방문 중 안내(F-VIS-01, km 판정 포함), 안 주면 날짜 기준만. 기록을 남기지 않는다. `mileage`는 정수 0~2,000,000(0.1), 벗어나면 400 `INVALID_INPUT`.

| 응답 data | 타입 | 설명 |
|---|---|---|
| vehicleId | number | 경로의 차량 |
| asOf | date | 판정 기준일(오늘) |
| inputMileage | number/null | 요청의 `mileage` 그대로. 안 주면 null(날짜 기준만) |
| items | array | 아래 |

| 응답 items[] | 타입 | 설명 |
|---|---|---|
| itemId, code, name | | 항목 |
| status | enum | `UNKNOWN`·`AHEAD`·`SOON`·`DUE` |
| dueReason | enum/null | 도래면 `DATE` 또는 `KM` (둘 다면 `DATE`) |
| baseRecord | object/null | 기준 기록 `{ date, mileage, type }` |
| nextDueDate | date/null | 다음 정비일 (P1부터 월평균 반영) |
| nextDueMileage | number/null | 기준 km + 주기 km (기준 기록 km 없으면 null. 합이 INT 범위를 넘으면 방문 주행거리가 닿을 수 없어 null, chagok-backend#275) |
| lastDecline | object/null | P0-나머지부터. 지난 방문 거절 `{ date, memo }`(F-CYC-02). `date`(date)는 그 거절 기록의 날짜, `memo`(string/null)는 그 기록의 메모. 조건(그 항목의 가장 최근 기록이 거절이고 기준 기록보다 늦음)이 아니면 null |
| lastCaution | object/null | P0-나머지부터. 지난 점검 주의 `{ date, memo }`(F-CYC-02). `date`(date)는 그 점검 기록의 날짜, `memo`(string/null)는 그 기록의 메모. 조건(그 항목의 가장 최근 기록이 점검이고 결과가 `CAUTION`)이 아니면 null |

```json
{
  "success": true,
  "data": {
    "vehicleId": 4,
    "asOf": "2026-11-24",
    "inputMileage": 55000,
    "items": [
      {
        "itemId": 1, "code": "ENGINE_OIL", "name": "엔진오일",
        "status": "DUE", "dueReason": "KM",
        "baseRecord": { "date": "2026-09-24", "mileage": 45000, "type": "REPLACE" },
        "nextDueDate": "2027-03-24", "nextDueMileage": 55000
      },
      {
        "itemId": 2, "code": "AIR_CLEANER", "name": "에어클리너",
        "status": "UNKNOWN", "dueReason": null,
        "baseRecord": null, "nextDueDate": null, "nextDueMileage": null
      }
    ]
  },
  "error": null
}
```

예시는 6개 중 2개만 적었다. 실제 응답은 쓰는 항목 전부(`sortOrder` 순). 에러: `NOT_FOUND` (X6), `INVALID_INPUT`(범위 밖)

P0-나머지부터 `items[]`마다 `lastDecline`·`lastCaution`이 붙는다(해당 없으면 `null`). 두 값은 상태를 바꾸지 않는다(F-CYC-02). 둘 다 "그 항목의 가장 최근 기록" 하나에서 나오므로 **한 항목에 동시에 붙지 않는다**. `lastDecline`은 기준 기록(교체·외부)이 아직 없어도(거절만 있어도) 붙는다(`baseRecord`는 `null`, `status`는 `UNKNOWN`). 예: 07 7.2 시드 11바0006(차량 6)의 엔진오일 — 기준은 교체 D-8M이라 도래이고, 그 뒤 거절 D-1M이 있어 `lastDecline`이 붙는다(오늘 D = 2026-11-24 기준 값).

```json
{
  "itemId": 1, "code": "ENGINE_OIL", "name": "엔진오일",
  "status": "DUE", "dueReason": "DATE",
  "baseRecord": { "date": "2026-03-24", "mileage": null, "type": "REPLACE" },
  "nextDueDate": "2026-09-24", "nextDueMileage": null,
  "lastDecline": { "date": "2026-10-24", "memo": null },
  "lastCaution": null
}
```

### 11 GET `/api/vehicles/{vehicleId}/visits?page=&size=&itemId=&from=&to=` — 방문 단위 정비 이력

`visit_key`로 묶어 최신순(`visitDate` 내림차순, 같으면 나중에 저장한 방문 먼저). 쪽 나누기와 `totalElements`는 **방문 묶음 수** 기준이다(기록 행 수가 아님, 외부 기록만 있는 묶음 포함). 기록마다 자기 날짜가 있다(외부는 고객이 말한 날짜). 에러: `NOT_FOUND` (X2)

**선택 필터 (P1-보완 03-2, chagok-docs#317)**: 모두 생략하면 거르지 않는다(이전과 같은 결과). 거르기·쪽 나누기·건수는 모두 서버가 한다.

| 쿼리 | 타입 | 규칙 |
|---|---|---|
| itemId | number | 그 항목 기록이 있는 방문만, 방문 안의 `records[]`도 그 항목만. 꺼진 항목도 받고, 없는 항목·다른 정비소 항목이면 빈 결과(오류 아님). 정수가 아니면 400(0.3 타입 불일치, 「형식이 올바르지 않습니다.」) |
| from, to | date | 방문일(`visitDate`) 범위, 둘 다 포함. 형식 오류는 그 쿼리 400(0.3 타입 불일치). 둘 다 있고 `from` > `to`면 400 `INVALID_INPUT`(field `from`, 「시작일은 종료일보다 늦을 수 없습니다.」) |

확인 순서: `from` > `to` 400 → 차량 소유 404(X2). 방문 머리 값(`visitDate`·`mileage`·`staffName`)은 거르기 전 묶음 전체 기준이다.

| 응답 data (P1-보완) | 타입 | 설명 |
|---|---|---|
| visitCount | number | 차량 전체 방문 횟수(외부 기록만 있는 방문 제외, 05 POL-45). 17 `totalVisitCount`·05/07 `visitCount`와 같은 정의이고 쪽·필터와 관계없다(chagok-docs#315 ⑳). 화면의 「방문 n회」는 이 값을 쓴다 |
| recordCount | number | 필터에 맞는 기록 행 수(필터가 없으면 차량 전체 기록 행 수, 외부 기록 포함) |

필터를 주면 `totalElements`·`totalPages`·`recordCount`는 필터에 맞는 결과 기준이고 `visitCount`는 그대로다.

| 응답 items[] | 타입 | 설명 |
|---|---|---|
| visitKey | string | UUID 36자 (07 3.7) |
| visitDate | date | 아래 설명 |
| mileage | number/null | 방문 주행거리. 그 묶음에서 외부가 아닌 기록(외부만 있으면 외부 기록)을 `recordId` 오름차순으로 보아 처음 나오는 비어 있지 않은 `records[].mileage`, 없으면 null(07 3.7). 기록별 값은 아래 `records[].mileage` |
| staffName | string | 기록 담당 정비사 이름 |
| records[] | array | `{ recordId, itemId, itemName, type, date, memo }`. `type`은 0.4의 4개 값, `memo`는 null 가능 |
| records[].source | enum | P0-나머지부터. `SHOP`·`CUSTOMER_STATEMENT`(0.4). 외부(`EXTERNAL`)면 `CUSTOMER_STATEMENT`, 그 밖은 `SHOP`(07 3.7 CHECK) |
| records[].inspectResult | enum/null | P0-나머지부터. 점검(`INSPECT`)이고 결과를 남겼을 때만 `GOOD`·`CAUTION`, 그 밖은 null(07 3.7 CHECK) |

페이지 필드(`page`·`size`·`totalElements`·`totalPages`)는 05와 같다(`totalAll`·`sort`는 없음). (P2-E5) 요청 쪽이 마지막 쪽보다 크면 마지막 쪽을 돌려준다(0.1). 차량에 기록이 없으면 `items: []`. 아래 예시는 `items`를 일부(3건 중 1건)만 적었다.

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "visitKey": "5eed0000-0000-4000-8000-000000000015",
        "visitDate": "2026-10-24",
        "mileage": null,
        "staffName": "김정비",
        "records": [
          { "recordId": 16, "itemId": 1, "itemName": "엔진오일", "type": "REPLACE", "date": "2026-10-24", "memo": null }
        ]
      }
    ],
    "page": 0,
    "size": 20,
    "totalElements": 3,
    "totalPages": 1,
    "visitCount": 3,
    "recordCount": 4
  },
  "error": null
}
```

P0-나머지부터 `records[]`에 아래 필드가 붙는다. `source`·`inspectResult`는 위 표와 같다(F-MNT-02·03). 아래 네 필드는 F-MNT-04(정비 기록 수정, 37·38)가 쓰고, **모든 기록에 항상** 붙는다(수정한 적이 없어도). 17 `recentVisits[].records[]`도 같은 모양이다. `visitDate`는 그 묶음에서 외부가 아닌 기록 중 **가장 늦은 날짜**(외부 기록만 있으면 그 중 가장 늦은 `externalDate`)다. 한 방문 안의 기록 날짜가 서로 달라질 수 있어서다(37로 기록 하나의 방문일을 고쳤을 때). 묶음의 `staffName`은 바꾸지 않는다.

| 응답 records[] | 타입 | 설명 |
|---|---|---|
| version | number | 수정 확인용 번호. 기록을 저장할 때(12) 0이고 수정(37)마다 +1(07 3.7). 화면은 수정 요청에 이 값을 그대로 보낸다 |
| edited | boolean | 수정 이력(38)이 한 건이라도 있으면 `true`. 이력 내용은 38에서 받는다 |
| staff | object | 그 기록의 담당 정비사 `{ staffId, name }`. `name`은 그 계정의 현재 이름(38·41과 같음). 37로 담당을 바꾸면 이 값이 바뀐다 |
| mileage | number/null | 그 기록 행의 주행거리(07 3.7 `maintenance_record.mileage`). 외부 기록은 고객이 말한 주행거리라 확인되지 않았으면 null이다. null은 0이 아니라 "알 수 없음"이다. 37로 고치면 이 값이 바뀌고, 방문 `mileage`는 위 규칙대로 다시 정해진다 |

P0-나머지 `records[]` 예 1: 07 7.2 시드 22사0007(차량 7)의 외부 기록(고객 진술, D-1M). 수정한 적이 없어 `version`은 0, `edited`는 `false`다. 담당 `staff` 값은 예시 값이다.

```json
{
  "recordId": 9, "itemId": 3, "itemName": "에어컨필터", "type": "EXTERNAL", "date": "2026-10-24", "memo": null,
  "source": "CUSTOMER_STATEMENT", "inspectResult": null,
  "version": 0, "edited": false, "staff": { "staffId": 2, "name": "김정비" }, "mileage": null
}
```

예 2: 37·38 예시의 기록 16을 두 번 수정한 뒤의 모양이다(`version` 2, `edited` `true`, 수정한 내용은 38 예시와 같다).

```json
{
  "recordId": 16, "itemId": 1, "itemName": "엔진오일", "type": "INSPECT", "date": "2026-10-24", "memo": "합성유 사용",
  "source": "SHOP", "inspectResult": "CAUTION",
  "version": 2, "edited": true, "staff": { "staffId": 2, "name": "김정비" }, "mileage": 52000
}
```

### 12 POST `/api/vehicles/{vehicleId}/visits` — 방문·정비 기록 저장

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| visitDate | date | ○ | 오늘 이전·오늘 |
| mileage | number | 조건부 ○ | 정수 0~2,000,000 (0.1). 차량의 최근 주행거리가 비어 있고 요청에 교체·점검 항목이 있으면 필수 (D-58) |
| vehicle.modelYear | number | 조건부 ○ | 1980 ~ 현재 연도 + 1 (0.1). 차량의 연식이 비어 있고 요청에 교체·점검 항목이 있으면 필수 (D-58). 같은 트랜잭션에서 차량에 반영 |
| mechanicId | number | | P0-나머지. 담당 정비사 id. 그 정비소의 활성 사장·정비사 (X13) |
| records[] | array | ○ | 1개 이상, 같은 itemId 중복 불가 |
| records[].itemId | number | ○ | 그 정비소의 쓰는 항목 |
| records[].type | enum | ○ | P0-핵심 `REPLACE`·`INSPECT` / P0-나머지 `EXTERNAL`·`DECLINE` |
| records[].memo | string | | ~200자 |
| records[].externalDate | date | 외부면 ○ | P0-나머지. 오늘 이전·오늘. `EXTERNAL`일 때만 보낼 수 있다 |
| records[].externalMileage | number | | P0-나머지. 정수 0~2,000,000 (0.1). `EXTERNAL`일 때만 보낼 수 있다 |
| records[].inspectResult | enum | | P0-나머지. `INSPECT`일 때만 `GOOD`·`CAUTION` |
| parts[] | array | | (P2-E4) 사용 부품 `UsageInput` 0~20개, 같은 `partId` 중복 불가. `STOCK`만 현재고를 줄인다. 상세 8.13 「12 POST … `parts[]` 추가」 |

P0-나머지 세 필드는 그 구분일 때만 보낼 수 있다(값이 `null`이면 보내지 않은 것으로 본다). 구분과 맞지 않는 값을 보내면(외부가 아닌 기록의 `externalDate`·`externalMileage`, 점검이 아닌 기록의 `inspectResult`) 무시하지 않고 400 `INVALID_INPUT`이고, `fieldErrors`의 필드는 그 기록의 그 값(`records[i].externalDate`·`records[i].externalMileage`·`records[i].inspectResult`, `i`는 요청 `records` 배열에서 0부터 센 순서)이다. 외부인데 정비일이 없거나 미래면 `records[i].externalDate`, 외부 주행거리가 0~2,000,000 밖이면 `records[i].externalMileage`, 점검 결과가 `GOOD`·`CAUTION`이 아니면 `records[i].inspectResult`다. 37 수정의 `inspectResult`와 같은 규칙이다.

P0-핵심 요청 예시:

```json
{
  "visitDate": "2026-11-24",
  "mileage": 55000,
  "records": [
    { "itemId": 1, "type": "REPLACE", "memo": null },
    { "itemId": 5, "type": "INSPECT", "memo": "앞 타이어 마모 확인" }
  ]
}
```

P0-나머지 요청 예시:

```json
{
  "visitDate": "2026-11-24",
  "mileage": 55000,
  "mechanicId": 2,
  "records": [
    { "itemId": 1, "type": "REPLACE", "memo": null },
    { "itemId": 4, "type": "DECLINE", "memo": "다음 방문 때 하기로 함" },
    { "itemId": 3, "type": "EXTERNAL", "externalDate": "2026-10-01", "externalMileage": null, "memo": "다른 곳에서 교체했다고 함" },
    { "itemId": 5, "type": "INSPECT", "inspectResult": "CAUTION", "memo": "앞 타이어 마모" }
  ]
}
```

```json
{
  "success": true,
  "data": { "vehicleId": 4, "visitKey": "3f1c2b9e-0000-4000-8000-000000000012", "savedCount": 2 },
  "error": null
}
```

담당 정비사는 P0-핵심에서는 저장한 계정이다. P0-나머지부터 `mechanicId`로 고르고(정비사도 다른 정비사를 지정할 수 있음), 화면의 기본값은 예약 완료 뒤 이동이면 그 예약의 담당, 아니면 로그인 계정이다(04 F-MNT-01). 차량의 연식·최근 주행거리가 비어 있고 요청에 교체·점검 항목이 있으면 `vehicle.modelYear`와 `mileage`를 반드시 보내야 하고(없으면 400 `INVALID_INPUT`) 같은 트랜잭션에서 차량에 반영한다. 주행거리가 차량의 최근 주행거리보다 크면 갱신. 저장한 기록의 수정은 12가 아니라 37이다(삭제는 없음). P1부터 비활성 고객·차량이면 409 `INVALID_STATUS_TRANSITION`. `visitKey`는 서버가 이 요청 하나마다 새로 만든다(요청으로 받지 않음, 07 3.7). 기록 행 저장과 최근 주행거리 갱신은 한 트랜잭션 — 하나라도 실패하면 아무것도 저장하지 않는다. 예약과는 데이터로 잇지 않는다(방문 완료 18과 별도 요청, 05 POL-95). 에러: `NOT_FOUND` (X5), `INVALID_INPUT` (방문일 미래, 기록 0개, 같은 항목 중복, `itemId`가 그 정비소의 쓰는 항목이 아님 X11, P0-핵심에서 `EXTERNAL`·`DECLINE`·`inspectResult`·`mechanicId`, 차량에 비어 있는 연식·주행거리를 보내지 않음, P0-나머지부터 `mechanicId`가 없음·남의 것·비활성 X13, P0-나머지부터 외부 정비일 없음·미래, 외부 주행거리 범위 밖, `inspectResult`가 `GOOD`·`CAUTION`이 아님, 구분과 맞지 않는 `externalDate`·`externalMileage`·`inspectResult`)

`mechanicId`(12)와 37의 담당 변경은 담당 정비사 행을 잠그지 않는다(`// LIMIT:`). 정비사 비활성화(50)와 같은 순간에 오면 방금 비활성이 된 정비사가 담당으로 저장될 수 있고, 그 기록은 이후 조회에서 이름이 그대로 보인다. 예약 등록·재배정(16·19)은 행을 잠가 이 경우를 막는다. 기록 쪽은 허용 범위로 두며, 잠금이 필요해지면 `결정` 이슈로 정한다.

(P2-E4) 요청에 `parts[]`(선택, 0~20개)를 더했다. 사용 부품이 있으면 정비 기록 저장과 같은 트랜잭션에서 `STOCK` 수량만큼 재고를 줄인다. 요청·오류·예시는 8.13 「12 POST … `parts[]` 추가」.

### 13 GET `/api/items` — 정비 항목·주기

`data`는 배열(쪽 나누기 없음, 0.1). 로그인한 정비소의 항목만(I-3). 다른 정비소 항목이 섞이지 않는지 X7에서 확인한다(D-63 B06).

| 응답 data[] | 타입 | 설명 |
|---|---|---|
| itemId, code, name | number, string, string | `code`는 0.4 항목 값(기본 6개, P1-보완부터 56으로 더한 `CUSTOM_n` 포함). 꺼진 항목도 나온다. 정렬은 `sortOrder` 오름차순, 같으면 `itemId` 오름차순 |
| cycleMonths, cycleKm | number | 07 3.6 (0보다 큼) |
| active, sortOrder | boolean, number | |

```json
{
  "success": true,
  "data": [
    { "itemId": 1, "code": "ENGINE_OIL", "name": "엔진오일", "cycleMonths": 6, "cycleKm": 10000, "active": true, "sortOrder": 1 },
    { "itemId": 2, "code": "AIR_CLEANER", "name": "에어클리너", "cycleMonths": 12, "cycleKm": 15000, "active": true, "sortOrder": 2 },
    { "itemId": 3, "code": "AC_FILTER", "name": "에어컨필터", "cycleMonths": 6, "cycleKm": 10000, "active": true, "sortOrder": 3 },
    { "itemId": 4, "code": "BRAKE_PAD", "name": "브레이크패드", "cycleMonths": 12, "cycleKm": 20000, "active": true, "sortOrder": 4 },
    { "itemId": 5, "code": "TIRE", "name": "타이어 상태 점검", "cycleMonths": 6, "cycleKm": 10000, "active": true, "sortOrder": 5 },
    { "itemId": 6, "code": "BATTERY", "name": "배터리", "cycleMonths": 36, "cycleKm": 60000, "active": true, "sortOrder": 6 }
  ],
  "error": null
}
```

### 74 GET `/api/vehicles?q=&page=&size=&includeInactive=&sort=` — 차량 목록 (P2-E5, 사장·정비사)

P2 확장 E5(D-101, PM 승인 chagok-docs#315 issuecomment-7371973194, 번호 chagok-docs#335 확정). S-05 「차량」 보기가 쓴다. 고객을 고르지 않고 로그인 계정 정비소의 차량을 한 목록으로 본다. 쪽·정렬·검색 규칙은 E5 공통 목록 규약(chagok-docs#335 issuecomment-7396178143)을 따른다. 05와 같이 `screen/visit`이 조립한다.

| 요청 쿼리 | 설명 |
|---|---|
| q | 차량번호·차종·고객 이름 일부. 공백·하이픈·대소문자를 무시한다(차종 영문 대비). 연락처로는 찾지 않는다. 최대 50자(05와 같음, D-84). 비우면 전체 |
| page, size | 쪽 나누기(0.1). 요청 쪽이 마지막 쪽보다 크면 **마지막 쪽**을 돌려주고 응답 `page`가 실제 쪽이다(E5 규약). 결과가 없으면 `page` 0 |
| includeInactive | 기본 `false`: 활성 고객의 활성 차량만. `true`: 비활성 차량과 비활성 고객의 차량도 포함(04 F-CUS-10 — 비활성 고객의 차량은 고객 상태를 따른다). 익명화한 고객(`ANONYMIZED`)의 차량은 어느 경우에도 나오지 않는다(05와 같음) |
| sort | `필드` 또는 `필드,asc\|desc`. 생략하면 `createdAt,desc`. 방향은 대소문자를 가리지 않는다. 아래 표 밖의 필드, `asc`·`desc` 밖의 방향, 쉼표가 둘 이상인 값은 400 `INVALID_INPUT`(`fieldErrors[0].field = "sort"`) |

| sort 필드 | 기본 방향 | 값 |
|---|---|---|
| createdAt | desc | 차량 등록 순서(차량 id). 05의 `createdAt`이 고객 id인 것과 같은 방식 |
| lastVisitDate | desc | 아래 응답 `lastVisitDate` |
| visitCount | desc | 아래 응답 `visitCount` |
| nextDueDate | asc | 아래 응답 `nextDueDate` |
| modelYear | desc | 연식 |
| latestMileage | desc | 마지막 주행거리 |
| plateNumber | asc | 차량번호 |

- 값이 없는 차량(방문 없음, 연식·주행거리·다음 정비일 없음)은 방향과 관계없이 맨 뒤, 같은 값은 차량 id 내림차순.
- 정렬과 검색은 대상 차량 전체에 한 뒤 쪽을 자른다(2쪽도 전체 기준).

| 응답 data | 타입 | 설명 |
|---|---|---|
| items[].vehicleId, plateNumber, model | number, string, string | 차량(09와 같은 값) |
| items[].modelYear, latestMileage | number/null | 비어 있을 수 있음(07 3.5) |
| items[].active | boolean | 그 차량 자신의 값(09와 같은 뜻). 고객이 비활성이어도 바뀌지 않는다 |
| items[].customerId, customerName | number, string | 차량의 고객 |
| items[].customerStatus | string | 고객 상태 `ACTIVE`·`INACTIVE`. **고객이 `INACTIVE`면 화면은 차량도 비활성으로 보인다**(04 F-CUS-10, 07 `vehicles[].active`와 같은 규칙) |
| items[].phone | string | 고객 연락처, 마스킹(0.5, 목록 D-40) |
| items[].lastVisitDate | string(date)/null | 그 차량의 가장 늦은 방문일. 05 `lastVisitDate`와 같은 판정(방문 = 서로 다른 `visit_key`, 외부 기록만 있는 방문 제외, D-77)을 차량 하나로 본 값. 방문이 없으면 null |
| items[].visitCount | number | 그 차량의 방문 수(위 판정, 05 `visitCount`와 같은 뜻). 기록 건수가 아니다. 없으면 0 |
| items[].nextDueDate | string(date)/null | 그 차량의 사용하는 항목 중 가장 이른 다음 정비일. 10을 주행거리 없이 부른 결과의 `items[].nextDueDate` 최솟값과 같다(cycle 계산). 없으면 null |
| page, size, totalElements, totalPages | number | 쪽 나누기(0.1) |
| totalAll | number | 검색어 없이 센 그 목록(`includeInactive` 같음)의 전체 차량 수(E5 규약). 「등록된 차량 없음」과 「검색 결과 없음」을 구분한다 |

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "vehicleId": 4,
        "plateNumber": "78라0004",
        "model": "K5",
        "modelYear": 2020,
        "latestMileage": 45000,
        "active": true,
        "customerId": 4,
        "customerName": "최지은",
        "customerStatus": "ACTIVE",
        "phone": "010-****-0004",
        "lastVisitDate": "2026-05-20",
        "visitCount": 2,
        "nextDueDate": "2026-12-20"
      }
    ],
    "page": 0,
    "size": 20,
    "totalElements": 1,
    "totalPages": 1,
    "totalAll": 27
  },
  "error": null
}
```

예시 값은 모양을 보이는 가상 값이다. 차량 목록의 제조사·연료는 07에 칸이 없어 넣지 않았다(chagok-docs#335 계약 초안 ❓2). 「최근 정비일」(외부 정비 포함)은 `lastVisitDate`와 다른 값이 필요해지면 따로 정한다(chagok-backend#236).

- 에러: `INVALID_INPUT`(`q` 51자 이상, 허용 밖 `sort` 필드·방향, 쪽 나누기 값 0.1), `AUTH_REQUIRED`, `FORBIDDEN`(서비스 관리자, X16). 다른 정비소 차량은 섞이지 않는다(X7). 요청의 `shopId`는 무시한다(X8)

## 5. 재점검 대상

### 14 GET `/api/targets` — 재점검 대상 목록

쪽 나누기 없이 전부(`// LIMIT: 정비소당 대상 수백 건 이하 가정`). 정렬: 도래가 있는 차량 먼저, 그다음 가장 이른 다음 정비일 순.

| 응답 data | 설명 |
|---|---|
| asOf | 판정 기준일(오늘) |
| items | 아래. 대상이 없으면 `[]` |

| 응답 items[] | 설명 |
|---|---|
| customerId, customerName, phone | phone은 P0-나머지부터 마스킹 |
| vehicleId, plateNumber | |
| targetItems[] | 도래·임박 항목만 `{ itemId, name, status, nextDueDate, baseDate }`. P0-나머지부터 `lastDecline`·`lastCaution`(10과 같은 모양·조건) |
| activeReservation | 유효 예약 `{ reservationId, reservedAt }` 또는 null ("예약 있음"). 유효 예약 = `RESERVED` + 예약 날짜 ≥ 오늘, 또는 `IN_PROGRESS`(P0-나머지) (D-22, D-52, 16의 R3과 같은 기준) |
| contactedAt | (P1, chagok-docs#263) 그 고객의 가장 최근 연락 기록(29)의 날짜(date, `contact_log.contacted_at`의 서울 날짜). 기록한 날 D부터 D+29일까지 값이 있고 D+30일부터 `null`(「연락함(날짜)」 꼬리표 30일, D-59, 04 F-CON-02). 결과 값과 관계없이 모든 기록을 센다. 고객 단위 값이라 같은 고객의 차량 줄에는 같은 값. 대상 판정·정렬에는 영향 없음. 예: `"contactedAt": "2026-11-21"` |

`targetItems[]`의 `status`·`nextDueDate`는 10을 주행거리 없이 부른 결과와 같고(`baseDate` = 10의 `baseRecord.date`), 대상 판정은 날짜 기준이다(F-CYC-01: P0에서 km만 넘은 차량은 뜨지 않음). P1부터 F-CYC-03 예상일 포함(`nextDueDate`가 예상일이고, 10의 `dueReason`은 `DATE`).

```json
{
  "success": true,
  "data": {
    "asOf": "2026-11-24",
    "items": [
      {
        "customerId": 2, "customerName": "이영희", "phone": "010-0000-0002",
        "vehicleId": 2, "plateNumber": "34나0002",
        "targetItems": [
          { "itemId": 1, "name": "엔진오일", "status": "DUE", "nextDueDate": "2026-11-14", "baseDate": "2026-05-14" }
        ],
        "activeReservation": { "reservationId": 3, "reservedAt": "2026-11-26T10:00:00" },
        "contactedAt": "2026-11-21"
      },
      {
        "customerId": 1, "customerName": "김민수", "phone": "010-0000-0001",
        "vehicleId": 1, "plateNumber": "12가0001",
        "targetItems": [
          { "itemId": 1, "name": "엔진오일", "status": "DUE", "nextDueDate": "2026-11-17", "baseDate": "2026-05-17" }
        ],
        "activeReservation": null,
        "contactedAt": null
      }
    ]
  },
  "error": null
}
```

시드 기준 실제 응답은 6대(07 7.5). 예시는 그중 2대를 정렬 순서대로 적었다(앞에 11바0006이 더 있다). 안내 수신 미동의 고객은 나오지 않는다. `contactedAt`은 P1부터(chagok-docs#263) 있고, 예시의 이영희 값은 설명용이다(시연 시드의 `contact_log` 행은 chagok-backend#138 착수 때 정한다).

## 6. 예약

### 15 GET `/api/reservations?from=&to=` — 기간 조회 (날짜별 목록·캘린더)

`from`·`to`는 날짜(둘 다 포함). 최대 42일(월 보기 6주). 취소·노쇼 포함, 시각 순. P0-핵심은 홈의 날짜별 예약 목록(앞뒤 날짜 이동)이, P0-나머지부터는 홈 캘린더의 주 보기와 월 보기의 날짜 목록 패널이 이 API를 쓴다. 일 보기(2026-12-07 복원, D-102, [PM 결정](https://github.com/OneMonthproJect/chagok-docs/issues/315#issuecomment-7469772074))도 그날 하루(`from`=`to`)로 이 API를 쓴다(계약 변경 없음). 월 보기의 날짜별 건수·상태별 건수는 요약 API 42를 쓴다(15는 쪽 나누기 없이 기간 전체를 돌려준다, 0.1). (P2-E6, D-101) 「내 담당만」을 켠 월 보기만 42 대신 이 API를 달력 42칸 기간과 `assigneeId`로 불러 화면이 42와 같은 규칙(취소만 제외)으로 센다(04 F-RSV-05, 15·42 계약 변경 없음).

| 응답 data | 설명 |
|---|---|
| from, to | 요청 기간 그대로 (date) |
| items | 아래. 기간에 예약이 없으면 `[]` |

| 쿼리 | 타입 | 필수 | 설명 |
|---|---|---|---|
| from, to | date | ○ | 기간 (둘 다 포함) |
| assigneeId | number | | P0-나머지. 그 담당의 예약만("내 담당만" 보기, 화면 필터일 뿐 데이터 권한이 아님). 없는 id나 다른 정비소 직원의 id는 오류가 아니라 200과 빈 `items`이고(정비소 조건은 그대로라 다른 정비소 예약은 나오지 않음, 본문 안의 담당 id가 400인 X13과 다름), 숫자가 아니면 400 `INVALID_INPUT` |

| 응답 items[] | 설명 |
|---|---|
| reservationId, reservedAt, status | `status`는 P0-나머지부터 `IN_PROGRESS` 가능 |
| slotCount | (D-21 개정, PM 승인 chagok-docs#315 issuecomment-7467969729) 차지하는 30분 칸 수 1~4(서버 필수, V9 전 행은 1). 끝 시각 = `reservedAt` + `slotCount` × 30분. 화면은 「10:00~11:30」처럼 범위로 보이고 주 보기에서 칸 수만큼 잇는다 |
| needsAction | `status = RESERVED`이고 `reservedAt`이 현재 시각보다 이전 → "처리 필요" (D-23). 오늘 시각이 지난 예약은 "처리 필요"이면서 유효 예약(14·16 기준)이기도 하다. `IN_PROGRESS`는 "처리 필요"가 아니다 |
| version | 동시 수정 확인용 번호. 변경(19)·방문 완료(18)·취소(20)·노쇼(21)·방문 접수(39)·정정(40) 요청에 그대로 보낸다 (D-42, M1 결정 B) |
| vehicleId, plateNumber, customerId, customerName, phone | phone은 P0-나머지부터 마스킹 |
| purposeSummary | 고른 항목 이름을 `·`로 잇고, 기타면 "기타". 없으면 null |
| assignee | P0-나머지부터. 담당 정비사 `{ staffId, name, colorIndex }`. `colorIndex`는 36과 같은 값(화면은 색과 함께 이름 라벨을 보인다) |

```json
{
  "success": true,
  "data": {
    "from": "2026-11-23",
    "to": "2026-11-23",
    "items": [
      {
        "reservationId": 4,
        "reservedAt": "2026-11-23T15:00:00",
        "slotCount": 1,
        "status": "RESERVED",
        "needsAction": true,
        "version": 0,
        "vehicleId": 10, "plateNumber": "55차0010",
        "customerId": 10, "customerName": "오세훈", "phone": "010-0000-0010",
        "purposeSummary": "배터리"
      }
    ]
  },
  "error": null
}
```

P0-나머지부터는 `items[]`의 각 항목에 `assignee`가 더해진다(위 표). 예: `"assignee": { "staffId": 1, "name": "박사장", "colorIndex": 0 }`

에러: `INVALID_INPUT` (`from`·`to` 누락, `from` > `to`, 42일 초과). `fieldErrors`의 필드는 누락·형식 오류가 그 파라미터(`from`·`to`), `from` > `to`가 `from`, 42일 초과가 `to`다(42와 같은 규칙)

### 16 POST `/api/reservations` — 예약 등록

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| vehicleId | number | ○ | 그 정비소 차량 |
| reservedAt | datetime | ○ | 시작 시각. 분이 00·30, 초 00 (R1). 날짜 ≥ 오늘 (R2). (P2-E1) 운영시간을 설정한 정비소면 차지하는 칸마다 영업시간 안·휴무일 아님·휴게 아님 (8.14, 0.4) |
| slotCount | number | | (D-21 개정, PM 승인 chagok-docs#315 issuecomment-7467969729) 소요 시간 = 30분 칸 수. 빼거나 null이면 1. 1~4 밖의 정수(0·5 등)면 400 `INVALID_INPUT` field `slotCount` 「소요 칸은 1~4칸으로 입력해 주세요.」, 소수(1.5)나 숫자로 읽을 수 없는 값이면 0.2(본문을 읽을 수 없음)대로 400 `INVALID_INPUT` + `fieldErrors` 빈 배열(0.1 주행거리와 같음), 끝 시각(`reservedAt` + `slotCount` × 30분)이 그날 24:00을 넘으면 같은 field 「예약은 그날 24:00까지 끝나야 합니다.」 (R33) |
| purpose.itemIds | number[] | | 그 정비소의 쓰는 항목, 중복 없음 |
| purpose.other | boolean | | 기본 false |
| purpose.memo | string | | ~200자 |
| assigneeId | number | P0-나머지 ○ | 담당 정비사 id. 그 정비소의 활성 사장·정비사 (X13). P0-핵심은 요청에 이 필드가 없고 서버가 토큰의 계정을 담당으로 채운다 (D-51) |
| contactLogId | number | | (P2-E2 3단계, 선택) 「예약함」 연락에서 바로 등록하면 그 연락 기록 id. 그 정비소 기록·이 차량 고객의 기록·결과 `RESERVED`·아직 연결되지 않음이어야 하고, 어긋나면 400 `INVALID_INPUT` field `contactLogId`(「연락 기록을 찾을 수 없습니다.」·「이 차량 고객의 연락 기록이 아닙니다.」·「「예약함」 연락 기록만 연결할 수 있습니다.」·「이미 다른 예약과 연결된 연락 기록입니다.」, 차량 소유 404 다음). 다른 정비소 연락 id는 「없음」(격리). 연락 하나에 예약 하나(07 `reservation.contact_log_id`) |

P0-핵심 요청 예시:

```json
{
  "vehicleId": 1,
  "reservedAt": "2026-11-27T11:30:00",
  "purpose": { "itemIds": [1], "other": false, "memo": null }
}
```

```json
{
  "success": true,
  "data": { "reservationId": 5, "status": "RESERVED", "reservedAt": "2026-11-27T11:30:00", "slotCount": 1, "vehicleId": 1, "version": 0 },
  "error": null
}
```

응답 `slotCount`는 저장된 칸 수(서버 필수, 요청에서 뺐으면 1, D-21 개정). 2칸 이상 요청은 `"slotCount": 3`을 더하고(예: 10:00~11:30) 응답도 3이다.

P0-나머지 요청·응답 예시(`assigneeId` 추가, 응답에 `assignee`):

```json
{
  "vehicleId": 1,
  "reservedAt": "2026-11-27T11:30:00",
  "assigneeId": 2,
  "purpose": { "itemIds": [1], "other": false, "memo": null }
}
```

```json
{
  "success": true,
  "data": {
    "reservationId": 5, "status": "RESERVED", "reservedAt": "2026-11-27T11:30:00", "slotCount": 1, "vehicleId": 1, "version": 0,
    "assignee": { "staffId": 2, "name": "김정비", "colorIndex": 1 }
  },
  "error": null
}
```

서버가 확인하는 순서: 형식(필수 누락·타입·길이, 400, 18~23·37·39·40과 같은 공통 순서. `purpose.memo` 200자 초과도 여기서 400) → 차량 소유(`getOwned`, 아니면 404) → (P2-E2 3단계, `contactLogId`가 있을 때) 연락 연결 확인(400 field `contactLogId` — 그 정비소 기록 → 이 차량 고객 → 결과 `RESERVED` → 아직 연결 안 됨 순, 같은 연락의 동시 연결은 고객 행 잠금으로 줄을 서 뒤 요청이 「이미 연결됨」 400) → 입력 검증(30분 단위 → `slotCount`(범위·24:00, D-21 개정) → 항목, P0-나머지부터 `assigneeId` 포함, 400) → 날짜 ≥ 오늘(400) → **(P2-E1) 운영시간(400 `OUTSIDE_BUSINESS_HOURS` + `details.reason`, 운영시간을 설정한 정비소만, 차지하는 칸마다)** → 같은 차량 유효 예약 1건(`RESERVED` + 날짜 ≥ 오늘, 또는 `IN_PROGRESS`, 409) → (P0-나머지) 담당 중복(같은 담당 + 시간이 겹치는 유효 예약, 409). 운영시간 검사는 형식·날짜 400 뒤, 409 검사 전이다. 이때 서버는 `shop` 행을 공유 잠금(`FOR SHARE`)한 뒤 판정해 운영시간 저장(70)·임시 휴무 추가(71)와 겹치지 않게 한다 — 잠금 순서는 차량(소유 확인의 행 잠금) → 정비소(공유) → 담당·등록자 직원(chagok-backend#252). 운영시간을 설정하지 않은 정비소는 지금처럼 시각 제한이 없다(24:00 규칙은 그대로). **담당 중복은 시간 겹침으로 본다**(D-21 개정, PM 승인 chagok-docs#315 issuecomment-7467969729): 구간 `[reservedAt, reservedAt + slotCount × 30분)`끼리 겹치면 409 — 10:00 3칸(~11:30)은 같은 담당의 11:00 예약을 막고(R34) 11:30 예약은 막지 않는다(끝 = 시작, R35). 모두 1칸이면 예전 「같은 시작 시각」과 같다. 같은 시각 다른 담당은 허용한다. 예약 행과 예약 목적 행은 한 트랜잭션으로 저장하고 `version`은 0에서 시작한다.

에러: `NOT_FOUND` (X4), `INVALID_INPUT` (R1, `slotCount` 범위·24:00 R33, 항목 X11, P0-나머지부터 `assigneeId` 누락·없음·남의 것·비활성 X13, P2-E2 3단계부터 `contactLogId` 없음·남의 것·다른 고객·`RESERVED` 아님·이미 연결됨), `INVALID_STATUS_TRANSITION` (P1 비활성 고객·차량, F-CUS-10), `RESERVATION_PAST_DATE` (R2), `RESERVATION_ACTIVE_EXISTS` (R3), `MECHANIC_SLOT_CONFLICT` (P0-나머지, R15), (P2-E1) `OUTSIDE_BUSINESS_HOURS`

(P2-E1) 운영시간에 걸린 일시 — 예: 2026-11-26을 임시 휴무로 정한 정비소에 `"reservedAt": "2026-11-26T10:00:00"`:

```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "OUTSIDE_BUSINESS_HOURS",
    "message": "운영시간이 아닌 일시입니다. 영업시간·휴무일을 확인해 주세요.",
    "fieldErrors": [],
    "details": { "reason": "CLOSURE" }
  }
}
```

`RESERVATION_ACTIVE_EXISTS`는 기존 예약 번호를 함께 준다. 화면은 그 예약의 상세 패널을 열어 확인·변경하게 한다(전화 예약 중 기존 예약 발견, 02 2.2):

```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "RESERVATION_ACTIVE_EXISTS",
    "message": "이 차량에는 이미 유효한 예약이 있습니다.",
    "fieldErrors": [],
    "details": { "reservationId": 3 }
  }
}
```

`MECHANIC_SLOT_CONFLICT`(P0-나머지)도 겹친 예약 번호를 준다(여럿이면 시작이 가장 이른 것). 화면은 겹친 예약을 열 수 있게 하고 다른 시각·다른 담당을 고르게 한다(09 M-02). 예: 담당 김정비(`assigneeId` 2)로 2026-11-24T10:00에 등록하면 시드 예약 1과 겹친다:

```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "MECHANIC_SLOT_CONFLICT",
    "message": "이 정비사는 해당 시각에 이미 예약이 있습니다. 다른 시각이나 다른 담당을 선택해 주세요.",
    "fieldErrors": [],
    "details": { "reservationId": 1 }
  }
}
```

### 17 GET `/api/reservations/{reservationId}/panel` — 예약 상세 패널

| 응답 data | 설명 |
|---|---|
| reservation | `{ reservationId, reservedAt, slotCount, status, needsAction, version, purpose: { items: [{ itemId, name }], other, memo }, assignee }` — `slotCount`는 15와 같음(D-21 개정, 화면은 「12월 8일 (화) 10:00~11:30 (1시간 30분)」). `version`은 18~21·39·40 요청에 보낸다. `assignee`는 P0-나머지부터 `{ staffId, name, colorIndex }`. `status`는 P0-나머지부터 `IN_PROGRESS` 가능 |
| customer | `{ customerId, name, phone, consent, noShowCount }` (phone 전체, D-40. P1 익명화 고객은 빈 값. `noShowCount`는 P2-B2a, 07과 같은 기준의 그 고객 최근 12개월 노쇼 횟수) |
| vehicle | `{ vehicleId, plateNumber, model, modelYear, latestMileage }` |
| recentVisits | 최근 방문 **최대 2회** (11의 항목 모양, D-54가 D-26의 3회를 대체) |
| totalVisitCount | 그 차량의 전체 방문 횟수(서로 다른 `visit_key` 수, 외부 기록만 있는 방문 제외, 05 POL-45). **3 이상이면 화면이 "상세 이동" 버튼(→ 차량 상세 S-07)을 활성**하고 그 미만은 비활성으로 보인다 |
| itemStatuses | 10의 `items` 모양 + `highlighted`(예약 목적으로 고른 항목). 값은 10을 **주행거리 없이** 부른 결과와 같다(날짜 기준, P1부터 F-CYC-03 월평균 예상일 포함, `dueReason`은 `DATE`·null만). 같은 차량의 14 `targetItems`와 상태·다음 정비일이 같아야 한다. **순서는 정비 항목 `sortOrder` 순**이고 `highlighted` 항목도 자리를 옮기지 않는다(화면이 굵게 등으로만 강조, D-63 B02) |

```json
{
  "success": true,
  "data": {
    "reservation": {
      "reservationId": 4,
      "reservedAt": "2026-11-23T15:00:00",
      "slotCount": 1,
      "status": "RESERVED",
      "needsAction": true,
      "version": 0,
      "purpose": { "items": [ { "itemId": 6, "name": "배터리" } ], "other": false, "memo": null }
    },
    "customer": { "customerId": 10, "name": "오세훈", "phone": "010-0000-0010", "consent": true, "noShowCount": 0 },
    "vehicle": { "vehicleId": 10, "plateNumber": "55차0010", "model": "쏘나타", "modelYear": 2018, "latestMileage": 97000 },
    "recentVisits": [
      {
        "visitKey": "5eed0000-0000-4000-8000-000000000015",
        "visitDate": "2026-10-24",
        "mileage": null,
        "staffName": "김정비",
        "records": [ { "recordId": 16, "itemId": 1, "itemName": "엔진오일", "type": "REPLACE", "date": "2026-10-24", "memo": null } ]
      },
      {
        "visitKey": "5eed0000-0000-4000-8000-000000000014",
        "visitDate": "2026-08-24",
        "mileage": null,
        "staffName": "김정비",
        "records": [
          { "recordId": 14, "itemId": 2, "itemName": "에어클리너", "type": "REPLACE", "date": "2026-08-24", "memo": null },
          { "recordId": 15, "itemId": 3, "itemName": "에어컨필터", "type": "REPLACE", "date": "2026-08-24", "memo": null }
        ]
      }
    ],
    "totalVisitCount": 3,
    "itemStatuses": [
      {
        "itemId": 1, "code": "ENGINE_OIL", "name": "엔진오일",
        "status": "AHEAD", "dueReason": null,
        "baseRecord": { "date": "2026-10-24", "mileage": null, "type": "REPLACE" },
        "nextDueDate": "2027-04-24", "nextDueMileage": null,
        "highlighted": false
      },
      {
        "itemId": 6, "code": "BATTERY", "name": "배터리",
        "status": "SOON", "dueReason": null,
        "baseRecord": { "date": "2023-12-14", "mileage": null, "type": "REPLACE" },
        "nextDueDate": "2026-12-14", "nextDueMileage": null,
        "highlighted": true
      }
    ]
  },
  "error": null
}
```

`itemStatuses`는 예시에서 6개 중 2개만 적었다(실제는 쓰는 항목 전부, 순서는 `sortOrder` 순, D-63 B02). 강조(`highlighted`)된 배터리도 `sortOrder`대로 뒤에 있다. P0-나머지부터는 `reservation`에 `assignee`가 더해진다(위 표). 예: `"assignee": { "staffId": 1, "name": "박사장", "colorIndex": 0 }`. 예시 값은 07 7.2 시드(기록 id·`visitKey`, 55차0010 기록은 주행거리 없음)와 같다. 에러: `NOT_FOUND` (X3)

### 18 POST `/api/reservations/{reservationId}/complete` — 방문 완료

`RESERVED`(시각 전·후 모두) 또는 `IN_PROGRESS`(P0-나머지, D-52)에서 가능. 화면이 읽은 예약의 `version`을 함께 보낸다(M1 결정 B 확정). 진행중에서 완료해도 화면은 S-08로 이동한다.

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| version | number | ○ | 화면이 읽은 예약의 `version` (04·15·17 응답). 누락이거나 숫자가 아니면 400 `INVALID_INPUT`. 숫자이면(음수 포함) 서버 값과 다를 때 409 `CONCURRENT_MODIFICATION` |

```json
{ "version": 0 }
```

| 응답 data | 타입 | 설명 |
|---|---|---|
| reservationId | number | |
| status | enum | `COMPLETED` |
| vehicleId | number | 화면이 방문·정비 기록(S-08)을 열 때 쓴다 |
| version | number | 바뀐 `version` (요청 값 + 1) |

```json
{ "success": true, "data": { "reservationId": 1, "status": "COMPLETED", "vehicleId": 4, "version": 1 }, "error": null }
```

에러: `NOT_FOUND`, `INVALID_INPUT` (`version` 누락·숫자 아님, R13), `INVALID_STATUS_TRANSITION` (R5·R10), `CONCURRENT_MODIFICATION` (R10·R12)

서버 처리 (상태 변경 18·20·21 공통, 19와 같은 순서): 정비소 소유(`getOwned`, 아니면 404) → 지금 상태가 허용 상태인지(18·20은 `RESERVED`, P0-나머지부터 `IN_PROGRESS`도. 21은 `RESERVED`만. 아니면 409 `INVALID_STATUS_TRANSITION`) → 요청 `version` = DB `version`인지 서버가 직접 비교(아니면 409 `CONCURRENT_MODIFICATION`) → (21만) 시각이 지났는지(아니면 409 `INVALID_STATUS_TRANSITION`) → Entity 상태 전이 → `@Version` 조건으로 저장(`… WHERE id = ? AND version = ?`, 비교한 뒤 저장 전에 다른 요청이 먼저 바꿨으면 409 `CONCURRENT_MODIFICATION`). 성공하면 `version`을 1 올리고 응답에 준다. 하나라도 어긋나면 상태·일시·예약 목적·`version` 모두 그대로다.

- 다른 직원이 이미 끝낸 예약 → `INVALID_STATUS_TRANSITION` (상태 확인이 먼저).
- 다른 직원이 일시·목적을 먼저 바꾼 예약(아직 `RESERVED`) → `CONCURRENT_MODIFICATION`. 바뀐 예약을 다시 보고 처리하게 한다.
- **화면 처리**: 두 409 모두 예약 상세 패널을 다시 조회(17)해 최신 상태·`version`을 보여 주고, S-08로 이동하지 않는다. 자동으로 다시 보내지 않는다(05 POL-104·125).

응답의 `vehicleId`로 화면이 방문·정비 기록(S-08)을 연다. 정비 기록 저장(12)은 별도 요청이며 이 예약과 데이터로 잇지 않는다. 기록 저장이 실패하거나 하지 않아도 예약은 `COMPLETED`로 남는다(05 POL-95).

### 19 PATCH `/api/reservations/{reservationId}` — 변경 (P0-핵심, D-42)

`RESERVED`만(진행중·끝난 예약은 변경 불가, 409 `INVALID_STATUS_TRANSITION`). 보낸 필드만 바꾼다. 고객·차량은 바꿀 수 없다(바꾸려면 취소 후 새로 등록). 담당 정비사는 P0-나머지부터 `assigneeId`로 재배정한다.

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| version | number | ○ | 화면이 읽은 예약의 `version` (04·15·16·17 응답). 누락이거나 숫자가 아니면 400 `INVALID_INPUT`. 숫자이면(음수 포함) 서버 값과 다를 때 409 `CONCURRENT_MODIFICATION` |
| reservedAt | datetime | | 16과 같음: 30분 단위, 날짜 ≥ 오늘. (P2-E1) 운영시간은 지금 값과 **다른 일시로 바꿀 때만** 본다(아래) |
| slotCount | number | | (D-21 개정, PM 승인 chagok-docs#315 issuecomment-7467969729) 소요 칸 수. 빼거나 null이면 그대로. 검증·문구는 16과 같음(끝 시각은 바꾼 뒤의 `reservedAt` 기준). 지금 값과 같으면 바꾸는 것이 아니다(R14) — 같은 칸 수 밖에 바뀌는 것이 없으면 400 `INVALID_INPUT` field `slotCount` 「바뀐 항목이 없습니다. 지금 소요 시간과 같습니다.」(담당이 같을 때의 `assigneeId`와 같은 방식, 같은 담당도 함께 보냈으면 `assigneeId`) |
| purpose.itemIds | number[] | | 보내면 예약 목적 항목 전체를 이 목록으로 바꾼다. 빈 목록 `[]`이면 항목을 모두 지운다. 목록 안에 null이 있으면 400 `INVALID_INPUT`(`purpose.itemIds`) |
| purpose.other | boolean | | |
| purpose.memo | string | | ~200자. 보내지 않거나 null이면 그대로, 빈 문자열 `""`이면 비운다 |
| assigneeId | number | | P0-나머지. 담당 재배정. 그 정비소의 활성 사장·정비사 (X13). 재배정 규칙은 아래 |
| reassignReason | string | 당일 사장 재배정이면 ○ | P0-나머지. 재배정 사유, ~200자 💡. 없으면 400 `INVALID_INPUT` |

`version` 밖에 바꿀 필드(`reservedAt`, `slotCount`(D-21 개정), `purpose.itemIds`·`other`·`memo`, P0-나머지부터 `assigneeId`)가 하나도 없으면 400 `INVALID_INPUT`(`fieldErrors`는 `reservedAt`)이고, 예약과 `version`을 바꾸지 않는다(R14, M1 설계 확정). 이 검사는 요청 형식 검증이라 소유 확인보다 먼저 한다.

서버가 확인하는 것: 정비소 소유(`getOwned`, 아니면 404) → 상태가 `RESERVED`인지 → `version` 일치 → 입력 검증(30분 단위 → `slotCount` → 항목, 16과 같은 순서) → 날짜 규칙 → **(P2-E1) 운영시간(400 `OUTSIDE_BUSINESS_HOURS`, `reservedAt`이나 `slotCount`가 바뀔 때만, 차지하는 칸마다)** → (P0-나머지) 담당 재배정 마감·당일 재배정 사유 → 같은 차량 유효 예약 1건(자기 자신 제외, **`reservedAt`을 보낼 때만**) → (P0-나머지) 담당 중복(같은 담당 + 시간이 겹치는 다른 유효 예약, 자기 자신 제외 — 바꾸지 않은 쪽은 지금 값으로 본다). 하나라도 어긋나면 아무것도 바꾸지 않는다.

날짜 규칙(`RESERVATION_PAST_DATE`)과 같은 차량 유효 예약 확인은 일시를 바꿀 때(`reservedAt`을 보낼 때)만 적용한다. 칸 수(`slotCount`)만 바꾸는 변경은 두 검사를 하지 않는다(D-21 개정). 유효 예약이 둘이 되는 길은 일시를 바꿔 지난 예약을 오늘 이후로 옮기는 것뿐이기 때문이다. 그래서 날짜가 어제 이전인 `RESERVED` 예약("처리 필요")도 일시를 바꾸지 않는 변경(예약 목적·메모)은 할 수 있고, 같은 차량에 다른 유효 예약이 있어도 막히지 않는다. 끝난 예약(완료·취소·노쇼)의 정정은 P0-나머지에서 별도(40번)이고, `RESERVED`는 날짜가 지났어도 40의 대상이 아니다.

**운영시간 (P2-E1, chagok-backend#252)**: 운영시간을 설정한 정비소에서 `reservedAt`을 **지금 값과 다른 일시로** 보내거나 `slotCount`를 **지금과 다른 칸 수로** 보낼 때만(D-21 개정 — 끝 시각이 바뀌므로) 16과 같은 판정(400 `OUTSIDE_BUSINESS_HOURS` + `details.reason`)을 한다. 담당·예약 목적·메모만 바꾸거나 지금과 같은 `reservedAt`을 보내는 변경은 막지 않는다 — 운영시간을 바꿔도 걸린 예약은 자동 취소·변경하지 않으므로(70·71) 사람이 손댈 수 있어야 한다(제안 기본값 2, chagok-docs#335 issuecomment-7396755488 — 리뷰 채택으로 확정 chagok-docs#335 issuecomment-7403963857 5). 순서는 날짜 400 → 운영시간 400 → 담당 재배정 마감·사유이고, 차량 행을 잠근 뒤 `shop` 행을 공유 잠금(`FOR SHARE`)하고 한 번 더 본다(16과 같은 차량 → 정비소 → 직원 순서, 그 사이에 70·71이 커밋했을 때만 결과가 다르다).

**담당 재배정 규칙 (P0-나머지, D-53)**: 마감 기준 날짜는 **변경 전 예약 날짜**다(일시와 담당을 한 요청에 같이 보내도 변경 전 날짜로 판정).
- 사장·정비사 모두: 오늘 < 예약 날짜(= 예약 날짜 전날까지)일 때만. 아니면 409 `ASSIGNEE_CHANGE_CLOSED`.
- **사장만** 예약 날짜 = 오늘도 재배정할 수 있고, 이때 `reassignReason`이 필수다. 지난 날짜(예약 날짜 < 오늘)는 사장도 409 `ASSIGNEE_CHANGE_CLOSED`, 진행중은 상태 확인에서 409 `INVALID_STATUS_TRANSITION`이다.
- 재배정은 `reservation_revision`(`kind = ASSIGNEE`)에 새 담당·이전 담당·사유·수정자·시각을 남긴다(조회는 41).
- **지금 담당과 같은 `assigneeId`는 재배정이 아니다.** 마감 판정도 이력도 없이 넘긴다. 일시·예약 목적 변경을 함께 보냈으면 그 변경만 적용하고, 바뀌는 것이 하나도 없으면 R14처럼 400 `INVALID_INPUT`(`fieldErrors`는 `assigneeId`)이다.
- `reassignReason`은 당일 사장 재배정에서만 필수다. 그 밖의 재배정에서 보내면 이력의 사유로 남기고, 공백뿐인 값은 사유 없음으로 본다.
- 입력 검증 안의 순서는 16과 같다: 30분 단위 → `slotCount`(D-21 개정) → 항목 → `assigneeId`(X13) → 날짜. 담당 중복(R18)은 재배정이면 **새 담당**과 새 시각·새 칸 수(안 바꾼 쪽은 지금 값)로 본다.

- `version` 일치는 요청의 `version`과 DB에서 읽은 값을 서버가 직접 비교한다(JPA `@Version`은 읽은 뒤 저장 사이의 충돌만 잡으므로 둘 다 필요). 상태 확인이 먼저라, 다른 직원이 이미 끝낸 예약에 낡은 `version`으로 보내면 `INVALID_STATUS_TRANSITION`이 난다.
- 성공하면 바꾼 필드와 상관없이 `version`을 1 올린다. **예약 목적 항목(`purpose.itemIds`)만 바뀌어 `reservation` 행의 칼럼이 그대로여도 올린다**(`OPTIMISTIC_FORCE_INCREMENT` 또는 `updated_at` 갱신). 그렇지 않으면 목적만 바꾼 두 요청이 서로를 덮어쓴다.
- 예약 목적 항목은 기존 행을 지운 뒤 다시 넣는다(07 3.9). 항목 id는 16과 같은 검증(X11).

P0-핵심 요청·응답 예시:

```json
{ "version": 0, "reservedAt": "2026-11-28T09:00:00", "purpose": { "itemIds": [1, 4], "other": false, "memo": null } }
```

```json
{ "success": true, "data": { "reservationId": 3, "status": "RESERVED", "reservedAt": "2026-11-28T09:00:00", "slotCount": 1, "vehicleId": 2, "version": 1 }, "error": null }
```

P0-나머지 담당 재배정 예시(예약 3의 담당을 김정비에서 박사장으로, 오늘 11-24 < 예약 날짜 11-26이라 전날까지 규칙 통과):

```json
{ "version": 0, "assigneeId": 1 }
```

```json
{
  "success": true,
  "data": {
    "reservationId": 3, "status": "RESERVED", "reservedAt": "2026-11-26T10:00:00", "slotCount": 1, "vehicleId": 2, "version": 1,
    "assignee": { "staffId": 1, "name": "박사장", "colorIndex": 0 }
  },
  "error": null
}
```

에러: `NOT_FOUND`, `INVALID_INPUT` (`version` 누락, 바꿀 필드 없음 R14, 30분 단위 아님, `slotCount` 범위·24:00 R33, P0-나머지부터 `assigneeId`가 없음·남의 것·비활성 X13, 당일 사장 재배정에 `reassignReason` 없음), `RESERVATION_PAST_DATE` (R7), `RESERVATION_ACTIVE_EXISTS`, `MECHANIC_SLOT_CONFLICT` (P0-나머지, R18, 칸 수를 늘려 겹침 R36), `ASSIGNEE_CHANGE_CLOSED` (P0-나머지, R24), `INVALID_STATUS_TRANSITION` (R9, 진행중 R21, P1 비활성 고객·차량), `CONCURRENT_MODIFICATION` (R8·R11), (P2-E1) `OUTSIDE_BUSINESS_HOURS`(`reservedAt`이나 `slotCount`가 바뀔 때, 16 예시와 같은 모양). 화면은 409 `CONCURRENT_MODIFICATION`이면 최신 예약을 다시 불러와 보여 주고 다시 수정하게 한다(09 M-02).

### 20 POST `/api/reservations/{reservationId}/cancel` — 취소 (P0-나머지)

`RESERVED` 또는 `IN_PROGRESS`에서, 시각 전·후 모두. 요청 본문은 `version`과 (P2-E2 3단계) 선택 `cancelReason`(`CUSTOMER_SCHEDULE`·`DONE_ELSEWHERE`·`NOT_NEEDED`·`SHOP_SCHEDULE`·`OTHER`). 빼거나 `null`·빈 문자열이면 「미입력」, 모르는 값은 400 field `cancelReason` 「허용하지 않는 값입니다.」(정비소 소유 확인보다 먼저, 05 POL-100 개정). 요청·서버 처리·실패 처리·화면 처리는 18과 같다. 선행 DB 변경 없음(`CANCELED`는 V1에 있음. `IN_PROGRESS`는 39와 같이 V2).

```json
{ "version": 0 }
```

(P2-E2 3단계) 사유를 고르면:

```json
{ "version": 0, "cancelReason": "DONE_ELSEWHERE" }
```

```json
{ "success": true, "data": { "reservationId": 3, "status": "CANCELED", "vehicleId": 2, "version": 1 }, "error": null }
```

에러: `NOT_FOUND`, `INVALID_INPUT` (`version` 누락, (P2-E2 3단계) 모르는 `cancelReason`), `INVALID_STATUS_TRANSITION` (끝난 예약), `CONCURRENT_MODIFICATION` (R12). 취소하면 그 차량은 바로 다시 "유효 예약 없음"이 된다(재점검 대상의 "예약 있음"이 사라짐).

### 21 POST `/api/reservations/{reservationId}/no-show` — 노쇼 (P0-나머지)

`RESERVED`이고 `reservedAt`이 현재 시각보다 이전인 예약만 (R6). 요청 본문은 `version`만. 요청·서버 처리·실패 처리·화면 처리는 18과 같고, 시각 확인은 `version` 비교 다음에 `Clock`으로 한다(`markNoShow(now)`). 선행 DB 변경: `V2`의 `reservation.status` CHECK에 `NO_SHOW` (07 6장).

```json
{ "version": 0 }
```

```json
{ "success": true, "data": { "reservationId": 4, "status": "NO_SHOW", "vehicleId": 10, "version": 1 }, "error": null }
```

에러: `NOT_FOUND`, `INVALID_INPUT` (`version` 누락), `INVALID_STATUS_TRANSITION` (R6: 시각 전, 끝난 예약), `CONCURRENT_MODIFICATION` (R12)

### 예약 상태 변경 요약

| 현재 → | 방문 접수 (39, P0-나머지) | 방문 완료 (18) | 일시·목적·담당 변경 (19) | 취소 (20) | 노쇼 (21) |
|---|---|---|---|---|---|
| RESERVED, 시각 전 | ○ | ○ | ○ | ○ | × |
| RESERVED, 시각 지남 (처리 필요) | ○ | ○ | ○ (오늘 이후로) | ○ | ○ |
| IN_PROGRESS (P0-나머지) | × | ○ | × | ○ | × |
| COMPLETED · CANCELED · NO_SHOW | × | × | × | × | × |

× = `INVALID_STATUS_TRANSITION`. P0-핵심에는 `IN_PROGRESS`와 39가 없다. 18~21·39 모두 화면이 읽은 `version`을 보내고, 다른 직원이 같은 예약을 먼저 바꿨으면 `CONCURRENT_MODIFICATION`이나 `INVALID_STATUS_TRANSITION`으로 실패하며 덮어쓰지 않는다. 끝난 예약(`COMPLETED`·`CANCELED`·`NO_SHOW`)의 상태·메모 정정은 이 표가 아니라 40의 허용표를 따른다(7장). "처리 필요"인 `RESERVED` 예약의 정리는 정정이 아니라 18·20·21이다.

| | 변경 (19) | 방문 완료·취소·노쇼 (18·20·21) |
|---|---|---|
| 요청 본문 | `version`(필수) + 바꿀 필드(하나 이상, 없으면 400) | `{ "version": n }` (필수) |
| 확인 순서 | 형식 → 소유 → 상태 → 요청 `version` = DB `version` → 시각·날짜 → (P0-나머지) 담당 재배정 마감 → 같은 차량 유효 예약 1건 → (P0-나머지) 담당 중복 → `@Version` 저장 | 형식 → 소유 → 상태 → 요청 `version` = DB `version` → (21만) 시각 지남 → `@Version` 저장 |
| 다른 직원이 먼저 끝냄 | `INVALID_STATUS_TRANSITION` | `INVALID_STATUS_TRANSITION` |
| 다른 직원이 먼저 일시·목적 변경 | `CONCURRENT_MODIFICATION` | `CONCURRENT_MODIFICATION` |
| 거의 동시 (비교 뒤 저장 전) | `CONCURRENT_MODIFICATION` (`@Version`) | `CONCURRENT_MODIFICATION` (`@Version`) |
| 실패 시 | 예약·예약 목적·`version` 그대로 | 예약·`version` 그대로 |
| 성공 시 응답 `version` | 요청 값 + 1 (목적·담당만 바뀌어도) | 요청 값 + 1 |
| 화면 (409) | 최신 예약을 다시 불러와 다시 수정 | 예약 상세 패널 다시 조회, S-08 이동 없음 |
| 단계 | P0-핵심 | 18 P0-핵심, 20·21 P0-나머지 |

## 7. P0-나머지 확정 범위와 고객·차량 수정

### 7.0 P0-나머지 확정 범위 (M1 결정 D)

여기까지 확정한다. **요청·응답 표와 JSON 예시는 그 기능의 착수 PR에서 이 문서에 확정**한다. 2026-11-27 현재 착수 때 표·예시를 확정한 문서 이슈: 22·23(chagok-docs#148·#153), 36(#135), 37~39(#155·#181), 40·41과 19 재배정(#150), 42와 15 `assigneeId` 쿼리(#142), 15 기간 위반 `fieldErrors`(#164), 10·11·14 확장(#139), 12 P0-나머지 검증(#176), 11·17 `records[].mileage`(#174). 각 행은 13 changelog. 20·21의 요청·응답은 18과 같은 모양으로 M1 설계 확정 때 확정했다(6장). 36~42(D-51~D-55)는 이 표와 7.1의 요약까지 확정하고 상세 JSON은 착수 PR에서 정한다. 착수 전에 이 표와 다른 것이 필요하면 `결정` 이슈부터.

| API | 메서드·경로 | 책임 | 역할·격리 | 상태 전환·동시 수정 | 선행 DB 변경 |
|---|---|---|---|---|---|
| 20 | POST `/api/reservations/{reservationId}/cancel` | 예약 취소 (F-RSV-07). 본문 `{ version, cancelReason? }` — P2-E2 3단계부터 `cancelReason`(선택): `CUSTOMER_SCHEDULE`·`DONE_ELSEWHERE`·`NOT_NEEDED`·`SHOP_SCHEDULE`·`OTHER`, 빼면 「미입력」, 모르는 값은 400 field `cancelReason` 「허용하지 않는 값입니다.」(소유 확인보다 먼저, 05 POL-100 개정) | 사장·정비사. 남의 예약 404 (X12) | `RESERVED`·`IN_PROGRESS` → `CANCELED`, 시각 전·후. 6장 상태 변경 공통. P1-보완(㉑, V5): 취소 시각 `canceled_at`(07 3.8)에 서버 시각을 남긴다 | `IN_PROGRESS`는 V2 (39와 같음) |
| 21 | POST `/api/reservations/{reservationId}/no-show` | 노쇼 (F-RSV-08). 본문 `{ version }` | 사장·정비사. 남의 예약 404 (X12) | `RESERVED` + 시각 지남 → `NO_SHOW` (R6). 6장 공통 | V2: status CHECK `NO_SHOW` |
| 22 | PATCH `/api/customers/{customerId}` | 고객명·연락처·동의 수정 (F-CUS-06). 보낸 필드만 | 사장·정비사. 남의 고객 404 (X12) | 요청에 `version` 필수, 다르면 409 `CONCURRENT_MODIFICATION` (POL-124) | V2: `customer.version` |
| 23 | PATCH `/api/vehicles/{vehicleId}` | 차량번호·차종·연식·최근 주행거리 수정 (F-CUS-06). 고객은 바꾸지 않음 | 사장·정비사. 남의 차량 404 (X12) | 22와 같음 | V2: `vehicle.version` |
| 12 확장 | POST `/api/vehicles/{vehicleId}/visits` | 외부·거절·점검 결과 입력 (F-MNT-02·03), 담당 `mechanicId` (D-51) | 같음. 남의 정비사 id 400 (X13) | — (기록은 추가만) | V2: `inspect_result` |
| 10·11·14·17 확장 | 기존 경로 | `lastDecline`·`lastCaution`(10·14·17), `source`·`inspectResult`·`version`·`edited`·`staff`·`mileage`(11·17 `recentVisits`) (F-CYC-02, F-MNT-04) | 같음 | — | V2: `inspect_result`, `maintenance_record.version` |
| 04·05·14·15 확장 | 기존 경로 | 목록 `phone` 마스킹 (F-CUS-07) | 같음 | — | 없음 |
| 04·15·17 확장 | 기존 경로 | `assignee`(담당 이름·색), 15 쿼리 `assigneeId`, 상태 `IN_PROGRESS` (D-51·D-52) | 같음 | — | V2: `IN_PROGRESS` |
| 15 (캘린더) | 기존 경로 | 홈 캘린더 일·주·월 보기는 같은 기간 조회(일 보기는 하루, 2026-12-07 복원). 월 보기 건수는 42 (F-RSV-05) | 같음 | — | 없음 |
| 16·19 확장 | 기존 경로 | 16 `assigneeId`(필수)·`MECHANIC_SLOT_CONFLICT`, 19 `assigneeId` 재배정·`reassignReason`·`ASSIGNEE_CHANGE_CLOSED` (D-51·D-53) | 같음. 남의 정비사 id 400 (X13) | 19는 `RESERVED`만 (재배정 마감 규칙은 19) | V2: `reservation_revision` (재배정 이력) |
| 36 | GET `/api/staff/assignees` | 담당 후보 목록 (F-RSV-01·06, F-MNT-01·04): 활성 사장·정비사 | 사장·정비사. 그 정비소 직원만 | — | 없음 (`staff` UNIQUE(shop_id, id)는 V1) |
| 37 | PATCH `/api/records/{recordId}` | 정비 기록 수정 (F-MNT-04). 보낸 필드만. 삭제 없음 | 사장은 전체, 정비사는 본인 담당·방문일 기준 3일 이내. 남의 기록 404 (X14) | 요청에 `version` 필수, 다르면 409 `CONCURRENT_MODIFICATION`. P1: 익명화 고객 차량의 기록은 409 `INVALID_STATUS_TRANSITION`(`version`·권한 확인보다 먼저, K22) | V2: `maintenance_record.updated_at·version`, `maintenance_record_revision` |
| 38 | GET `/api/records/{recordId}/revisions` | 정비 기록 수정 이력 (F-MNT-04) | 사장·정비사. 남의 기록 404 (X14) | — | V2: 37과 같음 |
| 39 | POST `/api/reservations/{reservationId}/start` | 방문 접수 (F-RSV-09). 차량 도착 | 사장·정비사. 남의 예약 404 (X14) | `RESERVED` → `IN_PROGRESS`, 시각 전·후. 요청에 `version` 필수. 6장 공통 | V2: status CHECK `IN_PROGRESS` |
| 40 | POST `/api/reservations/{reservationId}/correct` | 지난 예약 정정 (F-RSV-10): 상태·메모 | 상태 정정은 사장, 메모는 사장·담당 정비사(예약 날짜 + 3일 이내). 남의 예약 404 (X14) | 허용표 밖 409 `INVALID_STATUS_TRANSITION`. P1: 익명화 고객 차량의 예약도 409 `INVALID_STATUS_TRANSITION`(끝난 예약·`version`·권한 확인보다 먼저, K22). 요청에 `version` 필수. P1-보완(㉑, V5): `CANCELED`로 정정하면 `canceled_at`(07 3.8)에 서버 시각을 넣고, `CANCELED`에서 다른 상태로 정정하면 비운다. P2-E2 3단계: 정정으로는 취소 사유를 받지 않는다 — 정정으로 취소가 되면 「미입력」, 취소에서 벗어나면 `cancel_reason`을 비운다 | V2: `reservation_revision` |
| 41 | GET `/api/reservations/{reservationId}/revisions` | 예약 재배정·정정 이력 (F-RSV-06·10) | 사장·정비사. 남의 예약 404 (X14) | — | V2: 40과 같음 |
| 42 | GET `/api/reservations/summary?from=&to=` | 월 보기의 날짜별 건수·상태별 건수 (F-RSV-05) | 사장·정비사. 토큰의 정비소만 | — | 없음 |

### 22 PATCH `/api/customers/{customerId}`

보낸 필드만. `name`·`phone`·`consent` (검증은 06과 같음). 화면은 고객 상세(07)에서 읽은 `version`을 함께 보낸다.

| 요청 필드 | 타입 | 필수 | 설명 |
|---|---|---|---|
| version | number | ○ | 화면이 읽은 고객의 `version` (07 응답). 누락이거나 숫자가 아니면 400 `INVALID_INPUT`. 숫자이면(음수 포함) 서버 값과 다를 때 409 `CONCURRENT_MODIFICATION` |
| name, phone, consent | string, string, boolean | 선택 | 보낸 것만 바꾼다 |

| 응답 data | 타입 | 설명 |
|---|---|---|
| customerId, name, phone, consent | number, string, string, boolean | 바뀐 뒤의 값 |
| version | number | 바뀐 `version` (요청 값 + 1). 화면은 이 값을 다음 수정에 쓴다 |

```json
{ "version": 0, "consent": false }
```

```json
{ "success": true, "data": { "customerId": 1, "name": "김민수", "phone": "010-0000-0001", "consent": false, "version": 1 }, "error": null }
```

서버가 확인하는 순서: ① 요청 본문 형식(`version` 누락·숫자 아님, 값 형식, 400) → ② 정비소 소유(고객 행을 잠가 읽음, 아니면 404) → ②-2 **익명화한 고객이면 409 `INVALID_STATUS_TRANSITION`**(지운 이름·연락처가 수정으로 되살아나지 않게. 비활성 고객은 수정할 수 있다) → ③ `version` 일치(409). ①은 요청 값만 보고 가를 수 있어 DB를 읽기 전에 거르는 것이 효율적이고(6장 표와 같음), 남의 정비소 데이터가 있는지 알려 주지 않으려고 ②를 ②-2·③보다 먼저 한다. ②-2는 되돌릴 수 없는 상태라 낡은 `version`이어도 ③ `CONCURRENT_MODIFICATION`이 아니라 이 409로 답한다. 고객 행을 잠가 읽어서, 익명화(49)와 겹쳐도 판정과 저장 사이에 상태가 바뀌지 않는다. 하나라도 어긋나면 아무것도 바꾸지 않는다. 요청 `version`과 DB에서 읽은 값은 서버가 직접 비교한다(18·19와 같음).

- 성공하면 바꾼 필드가 무엇이든 `version`을 1 올린다.
- **보낸 값이 지금 값과 모두 같으면** 200으로 지금 값을 돌려주고 `version`은 올리지 않는다. (chagok-docs#148에서 확정, 13 changelog)
- **화면 처리**: 409 `CONCURRENT_MODIFICATION`이면 고객 상세(07)를 다시 조회해 최신 값·`version`을 보여 주고, 입력한 값은 지우지 않는다. 자동으로 다시 보내지 않는다(05 POL-124).

에러: `NOT_FOUND`, `INVALID_INPUT` (`version` 누락·숫자 아님, 형식 오류), `INVALID_STATUS_TRANSITION` (익명화한 고객), `CONCURRENT_MODIFICATION`

동의를 해제하면 재점검 대상·홈 숫자에서 바로 빠진다.

### 23 PATCH `/api/vehicles/{vehicleId}`

`plateNumber`·`model`·`modelYear`·`latestMileage`(최근 주행거리). 고객은 바꾸지 않는다. `model`은 비울 수 없고, `modelYear`·`latestMileage`도 값이 있으면 비울 수 없다(F-CUS-06). 요청에 차량 정보(09)에서 읽은 `version`(필수)을 함께 보낸다. 요청·서버 처리·실패 처리·화면 처리는 22와 같다(화면은 09를 다시 조회). 단 순서는 ① 형식 → ② 차량 소유(없거나 다른 정비소 차량 404) → ②-2 그 차량의 고객이 익명화했으면 409 `INVALID_STATUS_TRANSITION`(`익명-{vehicleId}` 번호가 실제 번호로 덮이지 않게. 차량 → 고객 순으로 행을 잠가 읽음) → `modelYear`가 현재 연도 + 1보다 크면(시각이 필요해 서비스가 확인) 400 `INVALID_INPUT`(`fieldErrors`는 `modelYear`) → ③ `version` 일치(409)이다.

최근 주행거리는 방문 기록(12)으로도 바뀐다(수정값이 기존보다 클 때 갱신). **그때 `vehicle.version`도 1 올라간다.** 수정 폼을 연 사이에 방문 기록이 저장되면 차량 수정은 409 `CONCURRENT_MODIFICATION`이 되고, 화면은 09를 다시 조회해 최신 주행거리를 보여 준다. 의도된 동작이다.

```json
{ "version": 0, "model": "K5 하이브리드" }
```

```json
{ "success": true, "data": { "vehicleId": 4, "plateNumber": "78라0004", "model": "K5 하이브리드", "modelYear": 2020, "latestMileage": 45000, "version": 1 }, "error": null }
```

에러: `NOT_FOUND`, `INVALID_INPUT` (`version` 누락·숫자 아님, 형식 오류), `INVALID_STATUS_TRANSITION` (익명화한 고객의 차량), `CONCURRENT_MODIFICATION`

### 7.1 신규 API 36~42 요약 (D-51~D-55, 상세 JSON은 각 기능 착수 PR)

공통: 정비소 API라 토큰의 `shop_id`만 쓰고, 서비스 관리자 토큰은 403(X16). 남의 정비소 id는 404(X14).

- **36** `GET /api/staff/assignees` (담당 후보). 응답 `items: [ { staffId, name, role, colorIndex } ]`, 활성 사장·정비사만(비활성 제외는 `staff.active`가 생기는 P1(V3)부터이고, P0-나머지는 그 정비소의 사장·정비사 전원). `items`는 `staffId` 오름차순(= `colorIndex` 순번 순서)이고 직원이 없으면 빈 배열이다. `colorIndex`는 그 정비소 사장·정비사 계정 id 순서(비활성 포함)를 8로 나눈 나머지(8색 순환, 첫 계정이 0)이며 15·17·04의 `assignee.colorIndex`와 같은 값이다. 쪽 나누기 없음(정비소 직원 수 상한이 작음, `// LIMIT:`). 요청 파라미터 없음(정비소는 토큰의 `shop_id`로만 정한다).

  ```json
  {
    "success": true,
    "data": {
      "items": [
        { "staffId": 1, "name": "박사장", "role": "OWNER", "colorIndex": 0 },
        { "staffId": 2, "name": "김정비", "role": "MECHANIC", "colorIndex": 1 }
      ]
    },
    "error": null
  }
  ```
- **37** `PATCH /api/records/{recordId}` (정비 기록 수정, D-55, F-MNT-04). **기록 1행**의 방문일·주행거리·구분·항목·점검 결과·메모·담당 정비사를 고친다. 보낸 필드만 바꾼다. 차량은 바꿀 수 없고 삭제는 없다. 사장·정비사가 호출할 수 있고 정비사는 아래 권한 규칙을 따른다.

  | 요청 | 타입 | 필수 | 검증 |
  |---|---|---|---|
  | version | number | ○ | 화면이 읽은 기록의 `version`(11 `records[].version`). 누락이거나 숫자가 아니면 400 `INVALID_INPUT`, 서버 값과 다르면 409 `CONCURRENT_MODIFICATION` |
  | recordDate | date | | 바꿀 방문일. 오늘 이전·오늘(미래는 400). 외부 기록(`EXTERNAL`)이면 고객이 말한 정비일 |
  | mileage | number | | 바꿀 주행거리. 정수 0~2,000,000 (0.1) |
  | type | enum | | 바꿀 구분 `REPLACE`·`INSPECT`·`EXTERNAL`·`DECLINE` (0.4). 출처(`source`)는 서버가 맞춘다(`EXTERNAL`이면 `CUSTOMER_STATEMENT`, 그 밖은 `SHOP`, 07 3.7 CHECK) |
  | itemId | number | | 바꿀 항목. 그 정비소의 쓰는 항목(X11), 아니면 400 |
  | inspectResult | enum | | `GOOD`·`CAUTION`. 수정 뒤 구분이 `INSPECT`일 때만 보낼 수 있고 아니면 400 |
  | memo | string | | ~200자. 빈 문자열 `""`이면 메모를 비운다(19·40과 같음) |
  | mechanicId | number | | 바꿀 담당 정비사. 그 정비소의 사장·정비사(X13), 아니면 400. 정비사도 다른 정비사를 지정할 수 있다(12와 같음) |
  | reason | string | | 수정 사유, ~200자. 공백뿐이면 사유 없음으로 본다 |

  - 같은 값으로 두는 필드(`mileage`·`itemId` 등)는 바꾸는 것이 아니다. `reason`도 수정할 값이 아니다. 바뀌는 필드가 하나도 없으면(`version`만 보냈거나, `version`·`reason`만 보냈거나, 모두 지금과 같음) 400 `INVALID_INPUT`이고 `fieldErrors`는 보낸 필드 중 요청 표 순서로 첫째(`version`·`reason`은 세지 않는다), 하나도 없으면 `recordDate`이다. 이때 이력은 남지 않는다.
  - **권한(수정 전 기록 기준)**: 사장은 모든 기록·기간 제한 없음. 정비사는 **수정 전 담당이 본인인 기록**만이고 아니면 403 `FORBIDDEN`(H3), **수정 전 방문일 + 3일 이내**(오늘 ≤ 방문일 + 3일)여야 하고 넘으면 403 `EDIT_PERIOD_EXPIRED`(H10). 외부 기록은 방문일이 고객이 말한 정비일이므로 **저장일(`created_at`의 서울 날짜)** 로 센다. 담당을 다른 정비사로 바꾸는 것도 이 기준으로 한 번 확인할 뿐 바뀐 담당에게는 제한이 없다.
  - **구분·점검 결과**: 구분을 `INSPECT`가 아닌 것으로 바꾸면 기존 점검 결과는 비워진다. `INSPECT`로 바꾸면서 `inspectResult`를 보내지 않으면 `null`(결과 없음)이다. 같은 방문(`visit_key`)에 같은 항목이 둘이 되면 400 `INVALID_INPUT`이고 `fieldErrors`는 `itemId`(H7). 수정 뒤 값으로 검사한다.
  - **주행거리**: 수정한 `mileage`가 차량 최근 주행거리보다 크면 차량 값을 갱신하고 작거나 같으면 갱신하지 않는다(05 POL-60). 오류가 아니다.
  - **서버가 확인하는 순서**: 형식(타입·길이·범위·미래 방문일, 400) → 정비소 소유(`getOwned`, 아니면 404, X14) → 그 기록 차량의 고객이 익명화됐으면 409 `INVALID_STATUS_TRANSITION`(K22, chagok-docs#305) → `version` 일치(409) → 권한(403 `FORBIDDEN` → `EDIT_PERIOD_EXPIRED`) → `itemId`·`mechanicId`(400, X11·X13) → 구분·점검 결과 짝(400) → 지금 값과 같은 필드를 뺀 뒤 바뀐 것이 있는지(400) → 같은 방문 항목 중복(400) → 저장. 하나라도 어긋나면 기록·`version`·이력이 모두 그대로다.
  - **응답**: `{ recordId, vehicleId, version }`(`version` +1). 수정된 기록 전체는 싣지 않는다. 화면은 수정 뒤 11을 다시 조회해 최신 값과 `edited`를 보여 준다. 주기 상태는 저장하지 않고 조회 때 계산하므로 수정 즉시 다음 정비일·상태·재점검 대상에 반영된다(H2).
  - 수정할 때마다 `maintenance_record_revision`에 **1행**(수정자·수정 시각·수정 전 값 전체·사유)을 같은 트랜잭션으로 남긴다. 조회는 38.
  - 에러: `NOT_FOUND`(X14), `INVALID_INPUT`(`version` 누락, 미래 방문일, 값 범위·길이, `itemId`·`mechanicId` 오류, `inspectResult`와 구분 불일치, 같은 방문 항목 중복, 바뀐 것 없음), `FORBIDDEN`(정비사가 남이 담당한 기록), `EDIT_PERIOD_EXPIRED`(정비사 기간 초과), `INVALID_STATUS_TRANSITION`(익명화한 고객의 기록, K22), `CONCURRENT_MODIFICATION`.

  요청·응답 예시(사장이 11 예시의 기록 16에 주행거리·메모를 보완):

  ```json
  { "version": 0, "mileage": 52000, "memo": "합성유 사용", "reason": "입력 누락 보완" }
  ```

  ```json
  { "success": true, "data": { "recordId": 16, "vehicleId": 10, "version": 1 }, "error": null }
  ```

  구분 정정 요청 예시(교체 → 점검, 이때 점검 결과를 함께 보낼 수 있다):

  ```json
  { "version": 1, "type": "INSPECT", "inspectResult": "CAUTION" }
  ```
- **38** `GET /api/records/{recordId}/revisions` (정비 기록 수정 이력 조회, D-55). 사장·정비사 모두 볼 수 있다. 남의 정비소 기록은 404(X14, H5). 이력은 쓰기만 하고 고치거나 지우지 않는다.

  | 응답 data | 설명 |
  |---|---|
  | items | 아래 목록. 수정 이력이 없으면 `[]` |

  | 응답 items[] | 설명 |
  |---|---|
  | revisionNo | 그 기록의 수정 번호. 1부터(07 4.1) |
  | changedAt | 수정한 일시 (datetime) |
  | changedBy | 수정한 사람 `{ staffId, name }` |
  | reason | 수정 사유. 없으면 `null` |
  | changes | `[ { field, before, after } ]`. 그 수정에서 바뀐 필드마다 한 항목, 아래 `field` 순서로 |

  | changes[].field | before·after |
  |---|---|
  | recordDate | date |
  | mileage | number 또는 `null` |
  | type | enum (`REPLACE`·`INSPECT`·`EXTERNAL`·`DECLINE`) |
  | item | `{ itemId, name }` (37 요청의 `itemId`) |
  | inspectResult | `GOOD`·`CAUTION` 또는 `null` |
  | memo | string 또는 `null` |
  | mechanic | `{ staffId, name }` (37 요청의 `mechanicId`, 담당 정비사) |

  서버는 한 수정의 수정 전 값(`prev_*`)과 **다음 수정의 수정 전 값**(마지막 수정은 지금 기록)을 비교해 `changes`를 만든다. 순서는 `revisionNo` 오름차순(오래된 것부터)이고 쪽 나누기는 없다. 구분을 바꿔 점검 결과가 비워진 것은 `inspectResult`의 `changes` 항목으로 나온다. `name`은 그 항목·계정의 현재 이름이다. 화면은 수정 날짜·수정자·`항목명: 전 → 후`를 보여 준다(F-MNT-04).

  ```json
  {
    "success": true,
    "data": {
      "items": [
        {
          "revisionNo": 1,
          "changedAt": "2026-11-25T10:05:00",
          "changedBy": { "staffId": 1, "name": "박사장" },
          "reason": "입력 누락 보완",
          "changes": [
            { "field": "mileage", "before": null, "after": 52000 },
            { "field": "memo", "before": null, "after": "합성유 사용" }
          ]
        },
        {
          "revisionNo": 2,
          "changedAt": "2026-11-26T09:30:00",
          "changedBy": { "staffId": 1, "name": "박사장" },
          "reason": null,
          "changes": [
            { "field": "type", "before": "REPLACE", "after": "INSPECT" },
            { "field": "inspectResult", "before": null, "after": "CAUTION" }
          ]
        }
      ]
    },
    "error": null
  }
  ```
- **39** `POST /api/reservations/{reservationId}/start` (방문 접수, D-52, F-RSV-09). 상태 `RESERVED`인 예약을 `IN_PROGRESS`로 바꾼다(차량 도착). 시각 전·후 모두 가능하다. 사장·정비사가 호출할 수 있고 담당 정비사가 아니어도 된다.

  | 요청 | 타입 | 필수 | 검증 |
  |---|---|---|---|
  | version | number | ○ | 18~21·40과 같음. 누락이거나 숫자가 아니면 400 `INVALID_INPUT`, 서버 값과 다르면 409 `CONCURRENT_MODIFICATION` |
  | modelYear | number | 조건부 ○ | 차량의 연식이 비어 있으면 필수(D-58, 없으면 400). 1980 ~ 현재 연도 + 1 (0.1) |
  | mileage | number | 조건부 ○ | 차량의 최근 주행거리가 비어 있으면 필수(D-58, 없으면 400). 정수 0~2,000,000 (0.1) |

  - **차량 반영**(같은 트랜잭션): `modelYear`는 차량 연식이 비어 있을 때만 채우고 이미 있으면 바꾸지 않는다. `mileage`는 차량 최근 주행거리가 비어 있거나 보낸 값이 더 클 때만 갱신하고, 같거나 작으면 바꾸지 않으며 오류가 아니다(05 POL-60). 차량에 값이 이미 있으면 보내지 않아도 된다. 보낸 값은 범위를 확인한다.
  - **서버가 확인하는 순서**: 형식(400) → 정비소 소유(`getOwned`, 아니면 404, X14) → 지금 상태가 `RESERVED`인지(아니면 409 `INVALID_STATUS_TRANSITION`, 진행중·끝난 예약 포함) → `version` 일치(409) → 차량의 비어 있는 연식·주행거리가 요청에 있는지(400, `fieldErrors`는 `modelYear`·`mileage` 중 빠진 것을 모두) → 보낸 값의 범위(400) → 저장. 하나라도 어긋나면 예약·차량·`version`이 모두 그대로다.
  - **응답**: 18·20·21·40과 같은 `{ reservationId, status, vehicleId, version }`(`status`는 `IN_PROGRESS`, `version` +1). 화면은 접수 뒤 17을 다시 조회해 최신 값을 보여 준다.
  - 진행중이 되면 변경(19)·재배정은 되지 않고 완료(18)·취소(20)만 되며, 담당의 시작 시각을 계속 점유한다(R22). 접수 뒤 정비 기록(12)은 별도 요청이다(05 POL-95).
  - 에러: `NOT_FOUND`(X14), `INVALID_INPUT`(`version` 누락, 비어 있는 연식·주행거리 미입력, 범위 밖), `INVALID_STATUS_TRANSITION`(`RESERVED`가 아님, P1 비활성 고객·차량), `CONCURRENT_MODIFICATION`.

  요청·응답 예시(차량 연식·주행거리가 비어 있어 함께 보낼 때의 형식. 07 7.2 시드의 예약 3 차량 34나0002는 연식·주행거리가 이미 있어 실제로는 아래 「차량에 이미 값이 있을 때」 요청을 쓴다):

  ```json
  { "version": 1, "modelYear": 2018, "mileage": 55000 }
  ```

  ```json
  { "success": true, "data": { "reservationId": 3, "status": "IN_PROGRESS", "vehicleId": 2, "version": 2 }, "error": null }
  ```

  차량에 이미 값이 있을 때의 요청 예시:

  ```json
  { "version": 0 }
  ```
- **40** `POST /api/reservations/{reservationId}/correct` (지난 예약 정정, D-53, F-RSV-10). **끝난 예약(`COMPLETED`·`CANCELED`·`NO_SHOW`)의 상태·예약 메모**를 사후에 고친다. `RESERVED`·`IN_PROGRESS`는 정정 대상이 아니라 409 `INVALID_STATUS_TRANSITION`이다("처리 필요"인 예약의 정리는 정정이 아니라 18·20·21). 사장·정비사가 호출할 수 있고 할 수 있는 일은 아래처럼 갈린다.

  | 요청 | 타입 | 필수 | 검증 |
  |---|---|---|---|
  | version | number | ○ | 18~21과 같음. 누락이거나 숫자가 아니면 400 `INVALID_INPUT`, 서버 값과 다르면 409 `CONCURRENT_MODIFICATION` |
  | status | enum | | 바꿀 상태: `COMPLETED`·`CANCELED`·`NO_SHOW` 중 하나. 그 밖의 값은 400 `INVALID_INPUT` |
  | purposeMemo | string | | 바꿀 예약 메모, ~200자. 빈 문자열 `""`이면 메모를 비운다(19와 같음) |
  | reason | string | | 정정 사유, ~200자. 공백뿐이면 사유 없음으로 본다 |

  - **상태 정정 허용표**: 취소→노쇼, 노쇼→취소, 취소→완료, 노쇼→완료. 모두 **사장만**이고 정비사가 `status`를 보내면 403 `FORBIDDEN`(R27). 완료→취소·노쇼를 포함한 그 밖의 전이는 409 `INVALID_STATUS_TRANSITION`(R26). 완료로 정정해도 정비 기록은 자동으로 만들지 않는다.
  - **메모 정정**: 사장은 기간 제한이 없다. 정비사는 **그 예약의 담당**일 때만 가능하고 **예약 날짜 + 3일 이내**(오늘 ≤ 예약 날짜 + 3일)여야 한다. 담당이 아니면 403 `FORBIDDEN`(R29), 기간이 지났으면 403 `EDIT_PERIOD_EXPIRED`(R28)이며 담당 여부를 먼저 본다.
  - 지금 값과 같은 `status`·`purposeMemo`는 바꾸는 것이 아니다. 바뀌는 필드가 하나도 없으면(둘 다 없거나 모두 지금과 같음) 400 `INVALID_INPUT`이고 `fieldErrors`는 `status`를 보냈으면 `status`, 아니면 `purposeMemo`이다.
  - `status`와 `purposeMemo`를 함께 보내면 둘 다 허용될 때만 적용하고, 하나라도 안 되면 아무것도 바꾸지 않는다. 정비사가 메모만 고치려고 `status`를 함께 보내면 `status` 때문에 403이다.
  - **서버가 확인하는 순서**: 형식(400) → 정비소 소유(`getOwned`, 아니면 404, X14) → 그 예약 차량의 고객이 익명화됐으면 409 `INVALID_STATUS_TRANSITION`(K22, chagok-docs#305) → 지금 상태가 끝난 예약인지(409) → `version` 일치(409) → 권한(403) → 지금 값과 같은 필드를 뺀 뒤 바뀐 것이 있는지(400) → 상태 허용표(409) → `@Version` 조건으로 저장. 하나라도 어긋나면 상태·메모·`version`·이력 모두 그대로다.
  - **응답**: 18·20·21과 같은 `{ reservationId, status, vehicleId, version }`(`version` +1, `status`는 정정 뒤 상태. 메모만 고쳤으면 지금 상태 그대로). 화면은 정정 뒤 17을 다시 조회해 최신 값을 보여 준다.
  - 모든 정정은 `reservation_revision`에 남긴다. 상태를 고치면 `kind = STATUS`(이전·이후 상태), 메모를 고치면 `kind = MEMO`(이전·이후 메모) 한 행씩이고, 둘 다 고치면 같은 `reason`·수정자·시각으로 두 행을 같은 트랜잭션에 남긴다.
  - 에러: `NOT_FOUND`(X14), `INVALID_INPUT`(`version` 누락, `status` 값 오류, 바뀐 것 없음, 사유·메모 길이), `INVALID_STATUS_TRANSITION`(끝난 예약이 아님, 허용표 밖, 익명화한 고객의 예약 K22), `FORBIDDEN`(정비사의 상태 정정, 담당이 아닌 정비사의 메모 정정), `EDIT_PERIOD_EXPIRED`(담당 정비사가 예약 날짜 + 3일 초과), `CONCURRENT_MODIFICATION`.

  요청·응답 예시(예약 4 노쇼를 사장이 취소로 정정, 시드 예약 4와 같은 값):

  ```json
  { "version": 1, "status": "CANCELED", "reason": "고객이 전날 전화로 취소함" }
  ```

  ```json
  { "success": true, "data": { "reservationId": 4, "status": "CANCELED", "vehicleId": 10, "version": 2 }, "error": null }
  ```

  메모 정정 요청 예시(담당 정비사, 예약 날짜 + 3일 이내):

  ```json
  { "version": 2, "purposeMemo": "배터리 교체, 단자 청소 요청", "reason": "통화 내용 반영" }
  ```
- **41** `GET /api/reservations/{reservationId}/revisions` (예약 이력 조회, D-53). 사장·정비사 모두 볼 수 있다. 남의 예약은 404(X14). 이력은 쓰기만 하고 고치거나 지우지 않는다.

  | 응답 data | 설명 |
  |---|---|
  | items | 아래 목록. 이력이 없으면 `[]` |

  | 응답 items[] | 설명 |
  |---|---|
  | kind | `STATUS`(상태 정정, 40) · `MEMO`(메모 정정, 40) · `ASSIGNEE`(담당 재배정, 19) |
  | changedAt | 이력이 남은 일시 (datetime) |
  | changedBy | 바꾼 사람 `{ staffId, name }` |
  | reason | 사유. 없으면 `null` |
  | changes | `[ { field, before, after } ]`. 한 이력에 한 항목: `STATUS`는 `status`(이전·이후 상태 enum), `MEMO`는 `purposeMemo`(이전·이후 메모, 없으면 `null`), `ASSIGNEE`는 `assignee`(이전·이후 담당 `{ staffId, name }`) |

  순서는 `changedAt` 오름차순(오래된 것부터)이고 같으면 이력 번호 순이다(07 4.2). 번호 필드는 응답에 주지 않는다. 쪽 나누기는 없다. 바꾼 사람과 담당의 `name`은 그 계정의 현재 이름이고, 비활성 계정(P1)이어도 이름은 보인다.

  ```json
  {
    "success": true,
    "data": {
      "items": [
        {
          "kind": "ASSIGNEE",
          "changedAt": "2026-11-21T16:20:00",
          "changedBy": { "staffId": 1, "name": "박사장" },
          "reason": null,
          "changes": [
            { "field": "assignee", "before": { "staffId": 2, "name": "김정비" }, "after": { "staffId": 1, "name": "박사장" } }
          ]
        },
        {
          "kind": "STATUS",
          "changedAt": "2026-11-25T09:10:00",
          "changedBy": { "staffId": 1, "name": "박사장" },
          "reason": "고객이 전날 전화로 취소함",
          "changes": [
            { "field": "status", "before": "NO_SHOW", "after": "CANCELED" }
          ]
        },
        {
          "kind": "MEMO",
          "changedAt": "2026-11-25T09:10:00",
          "changedBy": { "staffId": 1, "name": "박사장" },
          "reason": "고객이 전날 전화로 취소함",
          "changes": [
            { "field": "purposeMemo", "before": null, "after": "배터리 교체, 단자 청소 요청" }
          ]
        }
      ]
    },
    "error": null
  }
  ```
- **42** `GET /api/reservations/summary?from=&to=`. 응답 `data: { from, to, items: [ { date, total, reserved, inProgress, completed, canceled, noShow } ] }`(15와 같은 규칙: `from`·`to`는 요청 그대로). `total`은 취소만 제외(진행중·노쇼 포함)이고 나머지 다섯 값은 그 날짜의 상태별 건수다. **예약이 한 건도 없는 날짜는 `items`에 없다**(없는 날은 0건으로 본다). 취소만 있는 날은 예약이 있는 날이라 `items`에 들어가고 `total`은 0, `canceled`는 그 건수다(화면이 `total` 0인 칸을 어떻게 보일지는 화면이 정한다). `items`는 `date` 오름차순이다. `from`·`to` 규칙은 15와 같다(둘 다 필수·포함, 최대 42일). 위반은 400 `INVALID_INPUT`이고 `fieldErrors`의 필드는 누락·형식 오류가 그 파라미터(`from`·`to`), `from` > `to`가 `from`, 42일 초과가 `to`다. 요청에 `assigneeId`는 없다(담당 필터는 15만). 정비소는 토큰의 `shop_id`로만 정한다.

  ```json
  {
    "success": true,
    "data": {
      "from": "2026-11-01",
      "to": "2026-11-30",
      "items": [
        { "date": "2026-11-23", "total": 3, "reserved": 2, "inProgress": 0, "completed": 1, "canceled": 1, "noShow": 0 },
        { "date": "2026-11-24", "total": 1, "reserved": 0, "inProgress": 1, "completed": 0, "canceled": 0, "noShow": 0 }
      ]
    },
    "error": null
  }
  ```

## 8. P1 API

요청·응답의 큰 모양만 정한다. **표와 JSON 예시는 그 기능의 P1 착수 PR에서 이 문서에 채운다**(CONTRIBUTING 7장, D-63 C07). D-59 항목의 ❓는 없음(51의 옛 ❓7은 8.1에서 정했다). 계정·온보딩 API(24·26·32·35·51·52, 03의 P1 필드)는 D-60~D-62로 8.1에 요청·응답·오류·JSON까지 정했다. 서비스 관리자의 정비소 목록·정지·재개(31·33·34)도 8.1에 정했다(chagok-docs#216, F-ADM-01·02 착수 문서 보완). 50·51은 8.1, 48·49는 8.4에 요청·응답·오류·JSON까지 정했다(PM 초안과 PM 답 chagok-docs#216). 43~49(D-56)는 05 POL-46 시연 범위 검토가 끝나(2026-11-29, 05 4.1) 구현을 시작할 수 있다. 43~47(F-CUS-10)은 8.5에 요청·응답·오류·JSON까지 정했다. **55~61(P1-보완, D-96)** 은 8.7~8.12에 요청·응답·오류·JSON까지 정했다(구현이 먼저 들어간 것을 계약 댓글과 대조해 옮김, chagok-docs#315 ⑩). **75~82(P2 확장 E4 재고 1단계, D-101 ①)** 는 8.13에 같은 수준으로 정했다(계약 chagok-docs#335와 구현 chagok-backend#247을 대조해 옮김). 정비 사용(12의 `parts`·83·84)도 8.13에 같은 수준으로 정했다(구현 chagok-backend#255).

| 번호 | 요청 | 응답 data | 메모 |
|---|---|---|---|
| 24 | `{ currentPassword, newPassword }` | 없음 | 사장·정비사 (D-60 B09). 임시 비밀번호 상태에서도 호출 가능(0.6). 상세 8.1 |
| 25 | — | `[{ staffId, loginId, name, role }]` | 사장. **활성 계정만** 준다(사장 포함, `role`로 구분, `staffId` 오름차순). 비활성 정비사는 나오지 않고 `active` 필드는 없다(50이 성공하면 화면은 25를 다시 읽어 그 줄이 사라진다, chagok-docs#216) |
| 26 | `{ loginId, name, temporaryPassword }` | `{ staffId }` | 사장. 역할 MECHANIC 고정. 신규 아이디 규칙·비밀번호 규칙, 아이디 중복 409 `CONFLICT`, 만든 계정은 `password_change_required = true`. 상세 8.1 |
| 27 | `{ cycleMonths?, cycleKm?, active? }` | 13의 항목 하나 | 사장. 항목의 켜기·끄기, 개월·km 수정(기본 6개와 56으로 더한 항목 모두, 04 F-ITEM-01). 새 항목 추가는 56(P1-보완, D-100). 상세 8.6 |
| 28 | — | `{ customerId, phone(전체), text }` | 14 대상 고객만(미동의·대상 항목 없음 포함 그 밖은 404). `text` 끝에는 수신거부 안내 한 줄(「수신을 원하지 않으시면 {정비소 연락처}로 알려 주세요」)이 고정으로 붙는다(D-81, 05 POL-115). 상세 8.3 |
| 29 | `{ customerId, result, memo? }` | `{ contactId }` | `result`는 6개 값: 예약함 `RESERVED`·부재 `ABSENT`·이미 정비함 `ALREADY_DONE`·연락함 `CONTACTED`·번호 오류 `WRONG_NUMBER`·연락 거부 `REFUSED` (04 F-CON-02). "연락 거부"는 화면이 동의 해제 확인 대화상자를 띄우고 자동 해제하지 않는다. 상세 8.3 |
| 30 | `?from=&to=` | `{ newCustomers, returningCustomers }` | 재방문 정의는 04 F-STAT-01 한 곳(그 기간에 방문 기록이 있고 그 이전에도 방문 기록이 있는 고객). 화면은 홈(S-02) "고객 집계" 카드. 표·JSON은 8.2 |
| 31 | — | `[{ shopId, name, status, createdAt }]` | 정비소 안의 숫자는 주지 않음. 사업자등록번호·정비소 주소(`brn`·`shopAddress`)도 주지 않음(8.1 32). 정지 정비소 포함, `shopId` 오름차순. 상세 8.1 |
| 32 | `{ name, phone, brn, shopAddress, owner: { loginId, name, temporaryPassword } }` | `{ shopId, ownerStaffId }` | 기본 기준표 6행을 함께 생성. 사장 아이디·임시 비밀번호는 26과 같은 규칙, 아이디 중복이면 409 `CONFLICT`이고 정비소도 만들지 않음(한 트랜잭션). `brn`(사업자등록번호)·`shopAddress`(정비소 주소)는 필수(D-73), 다른 정비소에 등록된 사업자등록번호면 409 `CONFLICT`(`fieldErrors` `brn`, D-104). 상세 8.1 |
| 33·34 | — (본문 없음) | `{ shopId, status }` | 정지(33)·재개(34). 정지는 로그인과 기존 토큰 요청을 모두 막는다(D-97 S6, 08 0.6 1b). 이미 그 상태면 409 `INVALID_STATUS_TRANSITION`, 없는 정비소 404. 상세 8.1 |
| 35 | `{ temporaryPassword }` | 없음 | 사장 계정 `password_change_required = true`. 임시 비밀번호는 비밀번호 규칙(8.1) |
| 43·44 | — (본문 없음) | `{ customerId, status }` | 고객 비활성화(43)·활성화(44) (F-CUS-10, 사장). 상세 8.5 |
| 45 | — (본문 없음) | 없음 | 고객 삭제 `DELETE` (F-CUS-10, 사장). 이력(정비 기록·예약(취소·노쇼 포함)·연락 기록)이 없을 때만, 이력 없는 차량도 함께 삭제. 상세 8.5 |
| 46·47 | — (본문 없음) | `{ vehicleId, active }` | 차량 비활성화(46)·활성화(47) (F-CUS-10, 사장). 차량은 비활성화만(물리 삭제 없음). 상세 8.5 |
| 48 | `?page=&size=`, (P2-E5) `q`·`sort` | `items: [ { customerId, name(마스킹 없음), lastVisitDate, baseDate, vehicles } ]`, (P2-E5) `totalAll`·`criteria` | 보관 기간 경과 고객 목록 (F-CUS-11, 사장). 쪽 나누기 사용(0.1). 상세 8.4. POL-46 시연 범위 검토 완료(05 4.1) |
| 49 | — | `{ customerId, anonymizedAt }` | 익명화 (F-CUS-11, 사장, 되돌릴 수 없음). 이름·연락처와 함께 그 고객 차량의 `plateNumber`를 `익명-{vehicleId}`로 바꾼다(D-82, 05 POL-43). 에러 `NOT_FOUND`, `INVALID_INPUT`(경로 형식), `INVALID_STATUS_TRANSITION`(이미 익명화), `RETENTION_NOT_REACHED`, `HAS_ACTIVE_RESERVATION`, `CONCURRENT_MODIFICATION`, `FORBIDDEN`. 상세 8.4. POL-46 시연 범위 검토 완료(05 4.1) |
| 50 | — | `{ staffId, active }` (`active`는 항상 `false`) | 정비사 비활성화 (F-STF-01, 사장). 상세 8.1. 에러 `NOT_FOUND`(없는 계정·다른 정비소 계정, X15), `INVALID_STATUS_TRANSITION`(이미 비활성), `HAS_ACTIVE_RESERVATION`(그 정비사가 담당한 유효 예약이 있음, `details.reservationId`), 사장 본인은 400 `INVALID_INPUT`, `FORBIDDEN`. 비활성 정비사는 로그인할 수 없고(`ACCOUNT_INACTIVE`) 36 담당 후보에서 빠진다. **비활성화 전에 받은 토큰으로 부르는 정비소 API도 403 `ACCOUNT_INACTIVE`**(0.6, D-62) |
| 51 | `{ temporaryPassword }` | 없음 | 정비사 임시 비밀번호 재발급 (F-STF-01, 사장, D-60 A09). 비활성 정비사·사장 계정이 대상이면 400 `INVALID_INPUT`. 상세 8.1 |
| 52 | `{ termsVersion }` | `{ shopId, termsVersion, acceptedAt }` | 서비스 이용약관 동의 (F-AUTH-04, 사장, D-61). 상세 8.1 |
| 53 | — | `{ shopId, name, phone, brn, shopAddress }` | 정비소 정보 조회 (F-ADM-01, 서비스 관리자). 상세 8.1 |
| 54 | `{ name, phone, brn, shopAddress, version }` | 53과 같은 모양 | 정비소 정보 수정 (F-ADM-01, 서비스 관리자, D-70 예외 chagok-docs#296). 사장의 68과 같은 `shop` 행·같은 사업장정보 `version`을 쓴다 — `version`이 다르면 409 `CONCURRENT_MODIFICATION`, 다른 정비소 사업자등록번호면 409 `CONFLICT`, 바뀐 칸은 변경 이력(D-104). 상세 8.1 |
| 55 | — | 11 `items[]` 한 건 | 방문 한 건 (F-CUS-05, P1-보완, D-99). 사장·정비사. 확인 순서: 형식 400 → 차량 404 → 방문 404. 상세 8.7 |
| 56 | `{ name, cycleMonths, cycleKm }` | 13의 항목 하나 | 새 항목 추가 (F-ITEM-01, P1-보완, D-100). 사장. `code`는 서버가 `CUSTOM_n`으로 정함, 정비소당 12개(꺼진 항목 포함)까지, 같은 이름은 409 `CONFLICT`. 상세 8.8 |
| 57 | — | `{ date, today, tasks, topTask, distinctCustomerCount, inventory, slots }` | 운영 브리핑 (F-STAT-01, P1-보완, S-13. `today`·`topTask`·`inventory`·`slots.days[].closed`·업무 `NO_SHOW_NOT_FOLLOWED`는 P2-E2 확장). 사장. 상세 8.9 |
| 58 | `?from=&to=` | 기간 운영 분석(예약·방문·연락·취소·담당·항목·제안) | 운영 분석 (F-STAT-01, P1-보완 + P2-E2·E3, S-12). 사장. 최대 366일(P2-E2 1단계부터, P1-보완 구현은 92일), 비율은 0~1이고 분모 0이면 `null`. P2-E2·E3: 직전 기간 비교·차트별 요약·노쇼·회복·정비·담당·차량 지표·제안 R6~R13. 상세 8.10 |
| 59 | `?keyword=&page=` | `{ status, items, page, size, totalElements, totalPages }` | 정비소 주소 검색 (F-ADM-01, P1-보완, 공공데이터). 서비스 관리자. 외부 실패는 200 `UNAVAILABLE`. 상세 8.11 |
| 60 | `{ brn }` | `{ brn, status, closedDate, checkedAt }` | 사업자 상태조회 (F-ADM-01, P1-보완, 공공데이터). 서비스 관리자. 참고 표시만(상태 결과로 32·54 저장을 막지 않음. 중복 번호는 32·54가 따로 409, D-104). 상세 8.11 |
| 61 | — | `{ items, totalModels }` | 우리 정비소 등록 차종 (F-CUS-02·03·06 차종 칸 추천, P1-보완). 사장·정비사. 상세 8.12 |
| 62 | — | `{ variables, items: [MessageTemplateItem] }` | 문자 템플릿 목록 (P2-A2). 사장. 상세 8.15 |
| 63 | `{ body, version }` | `MessageTemplateItem` | 템플릿 저장 (P2-A2). 사장. 409 `CONCURRENT_MODIFICATION`. 상세 8.15 |
| 64 | — | `MessageTemplateItem`(기본) | 기본 문장으로 되돌리기 (P2-A2). 사장. 멱등. 상세 8.15 |
| 65 | `{ type, body }` | `{ text }` | 미리보기 (P2-A2). 사장. 저장 안 함. 상세 8.15 |
| 66 | — | `[{ consent, changedAt, source, changedByStaffId, changedByName }]` 최신순 | 고객 동의 이력 (P2-B5). 사장·정비사. 상세 8.16 |
| 67 | — | `ShopProfile` | 사업장정보 + 오늘 운영시간 `today` (P2-E1). 사장·정비사(정비사는 대표자·사업자 칸이 `null`). 상세 8.14 |
| 68 | `{ name, phone, ownerName, ownerPhone, brn, shopAddress, version }` | `ShopProfile` + `brnCheck` | 사업장정보 저장 (P2-E1). 사장. 사업자등록번호를 바꿀 때만 60과 같은 상태조회. 상세 8.14 |
| 69 | — | `BusinessHours` | 운영시간·오늘 이후 임시 휴무 (P2-E1). 사장·정비사. 상세 8.14 |
| 70 | `{ weekdays[7], version }` | `BusinessHours` + `conflicts`·`conflictCount` | 운영시간 저장 (P2-E1). 사장. 걸린 예약은 안내만(자동 취소·변경 없음). 상세 8.14 |
| 71 | `{ date, reason? }` | `{ date, reason, conflicts, conflictCount }` | 임시 휴무 추가 (P2-E1). 사장. 상세 8.14 |
| 72 | — | `{ date }` | 임시 휴무 삭제 (P2-E1). 사장. 오늘 이후만. 상세 8.14 |
| 73 | `?keyword=&page=` | 59와 같은 모양 | 사장용 주소 검색 (P2-E1). 사장. 상세 8.14 |
| 75 | `?q=&category=&stock=&active=&page=&size=` | 쪽 나누기 `items: [Part]` | 부품 목록 (P2-E4). 사장·정비사. 상세 8.13 |
| 76 | — | `Part` | 부품 상세 (P2-E4). 사장·정비사. 상세 8.13 |
| 77 | `{ partNo, name, category, manufacturer?, spec?, unit, initialQuantity, safetyQuantity, location?, supplierName? }` | `Part` | 부품 등록 (P2-E4). 사장. 최초 재고를 `INITIAL` 이동 한 줄로 남김. 상세 8.13 |
| 78 | 77에서 `unit`·`initialQuantity`를 뺀 칸 중 보낸 것 + `version` | `Part` | 부품 정보 수정 (P2-E4). 사장. 상세 8.13 |
| 79·80 | `{ version }` | `Part` | 사용 안 함(79)·다시 쓰기(80) (P2-E4). 사장. 삭제 API는 없음. 상세 8.13 |
| 81 | `{ type, quantity, memo?, version }` | `{ part: Part, movement: Movement }` | 입출고·실사 조정 (P2-E4). 사장. 재고 부족 409 `INSUFFICIENT_STOCK`. 상세 8.13 |
| 82 | `?from=&to=&page=&size=` | 쪽 나누기 `items: [Movement]` 최신순 | 재고 이동 이력 (P2-E4). 사장·정비사. 상세 8.13 |
| 83 | — | `{ visitKey, parts: [Usage] }` | 방문 사용 부품 조회 (P2-E4). 사장·정비사. 상세 8.13 |
| 84 | `{ parts: [UsageInput] }` | 83과 같은 모양 | 방문 사용 부품 교체 (P2-E4). 사장·정비사(정비사는 그 방문 담당·방문일 3일 이내). 재고 부족 409 `INSUFFICIENT_STOCK`. 상세 8.13 |

### 8.1 계정·온보딩 계약 (P1, D-60~D-62)

**공통 입력 규칙** (화면과 서버가 같은 규칙, 05 11장)

| 대상 | 규칙 | 어긋나면 |
|---|---|---|
| 신규 아이디 (26 `loginId`, 32 `owner.loginId`) | 6~20자, `a-z`·`0-9`·`_`만, 첫 글자는 영문 소문자 (`^[a-z][a-z0-9_]{5,19}$`). `staff.login_id`는 정비소를 넘어 전체에서 유일 | 형식 400 `INVALID_INPUT` + `fieldErrors`, 중복 409 `CONFLICT` |
| 새 비밀번호·임시 비밀번호 (24 `newPassword`, 26·32 `temporaryPassword`, 35·51 `temporaryPassword`) | 8~20자. 허용 문자는 공백을 뺀 ASCII 출력 문자(`!`~`~`, 코드 0x21~0x7E). 영문(`A-Z`·`a-z`) 1자 이상, 숫자 1자 이상, 특수문자(ASCII 문장부호 32자: `` !"#$%&'()*+,-./:;<=>?@[\]^_`{\|}~ ``) 1자 이상. 대·소문자를 따로 요구하지 않는다. 길이는 문자 수 | 400 `INVALID_INPUT` + `fieldErrors`. `reason`은 「영문·숫자·특수문자를 모두 포함하여 8~20자로 입력해 주세요.」 하나(09 S-01 화면 문구와 같음, 24·26·32·35·51 공통, chagok-docs#288 PM 결정) |
| 현재 비밀번호 (24 `currentPassword`) | 1~100자(01과 같음). 조합 규칙을 적용하지 않는다 | 형식 400. 틀린 비밀번호는 아래 24 |
| 기존 계정 로그인 (01·02) | 1~50자 / 1~100자 그대로. 신규 규칙을 적용하지 않는다(시연 `1234`, D-44) | 01·02 |

- 비밀번호 원문은 응답·로그·오류 메시지·`fieldErrors`에 넣지 않는다. 저장은 BCrypt 해시(07 3.3). 아래 예시의 비밀번호는 모두 가린 값이다.
- 임시 비밀번호는 발급자가 직접 만들어 넣는다(자동 생성·이메일·SMS 없음, D-60 A02).

#### 24 POST `/api/me/password` — 내 비밀번호 변경 (사장·정비사)

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| currentPassword | string | ○ | 1~100자. 지금 비밀번호(임시 비밀번호 포함) |
| newPassword | string | ○ | 비밀번호 규칙(위 표) |

```json
{ "currentPassword": "********", "newPassword": "********" }
```

```json
{ "success": true, "data": null, "error": null }
```

- 성공하면 해시를 바꾸고 `password_change_required = false`. 토큰은 그대로 쓴다(0.6). 다음 단계는 03을 다시 불러 판단한다(사장이고 약관 동의 전이면 약관 단계).
- 에러: `INVALID_INPUT`(형식, 또는 현재 비밀번호가 맞지 않음 → `fieldErrors: [{ "field": "currentPassword", "reason": "현재 비밀번호가 맞지 않습니다." }]`. 401로 보내지 않는다 — 화면이 로그아웃되지 않게), (P1 공통) `ACCOUNT_INACTIVE`
- 새 비밀번호 확인 칸은 화면에만 있다(서버로 보내지 않음, 09 S-01).

#### 26 POST `/api/staff` — 정비사 계정 발급 (사장)

```json
{ "loginId": "mech_kim01", "name": "이정비", "temporaryPassword": "********" }
```

```json
{ "success": true, "data": { "staffId": 4 }, "error": null }
```

역할은 `MECHANIC` 고정, `shop_id`는 토큰의 정비소, `password_change_required = true`, `active = true`(V3). `name`은 앞뒤 공백을 뺀 1~50자(32 `owner.name`과 같음): 없거나 빈 값·공백만이면 「필수 입력입니다.」, 50자를 넘으면 「1~50자로 입력해 주세요.」(칸마다 문구 하나). 에러: `INVALID_INPUT`, `CONFLICT`(아이디 중복), `FORBIDDEN`(정비사 토큰)

#### 31 GET `/api/admin/shops` — 정비소 목록 (서비스 관리자, F-ADM-01)

요청 값이 없다. 쪽 나누기를 쓰지 않고 `data`가 배열이다(0.1, 25와 같은 방식).

```json
{
  "success": true,
  "data": [
    { "shopId": 1, "name": "차곡카센터", "status": "ACTIVE", "createdAt": "2026-11-01T09:00:00" },
    { "shopId": 2, "name": "바른카센터", "status": "ACTIVE", "createdAt": "2026-11-01T09:00:00" },
    { "shopId": 3, "name": "새길카센터", "status": "SUSPENDED", "createdAt": "2026-11-24T10:00:00" }
  ],
  "error": null
}
```

정비소 1·2는 시드(07 7.1), 3은 32 예시로 만든 뒤 33으로 정지한 가상 정비소다. `createdAt` 값은 예시다.

| 응답 data[] | 타입 | 설명 |
|---|---|---|
| shopId | number | 정비소 id |
| name | string | 정비소 이름(07 3.2 `shop.name`) |
| status | string | `ACTIVE` 이용 중 · `SUSPENDED` 정지(0.4, 07 3.2 CHECK와 같음) |
| createdAt | string(datetime) | 정비소를 만든 일시(0.1 일시 형식, 07 3.2 `shop.created_at`) |

- **나오는 정비소**: 모든 정비소. 정지한 정비소도 `SUSPENDED`로 나온다(재개 34를 하려면 목록에 보여야 한다). 시드 정비소(`created_by_admin_id`가 NULL)도 나온다.
- **정렬**: `shopId` 오름차순(25와 같은 방식). 정비소가 없으면 `data: []`.
- **주지 않는 값**: 정비소 연락처·사업자등록번호·주소(8.1 32), 사장 계정 정보, 정비소 안의 고객·차량·이력·예약 수(04 F-ADM-01, 06, 09 S-10 「정비소 안의 숫자는 보여주지 않는다」).
- 에러: 그 밖의 것 없음(0.1 공통 오류 — 사장·정비사 토큰 403 `FORBIDDEN` X18, 토큰 없음·만료 401 `AUTH_REQUIRED`).

#### 32 POST `/api/admin/shops` — 정비소 개설 + 사장 계정 발급 (서비스 관리자)

```json
{
  "name": "새길카센터",
  "phone": "02-0000-0003",
  "brn": "123-45-67890",
  "shopAddress": "서울시 새길구 새길로 1",
  "owner": { "loginId": "owner_new01", "name": "정사장", "temporaryPassword": "********" }
}
```

```json
{ "success": true, "data": { "shopId": 3, "ownerStaffId": 5 }, "error": null }
```

정비소·사장 계정(`password_change_required = true`)·기본 기준표 6행을 한 트랜잭션으로 만든다. 에러: `INVALID_INPUT`, `CONFLICT`(사업자등록번호 중복 `fieldErrors` `brn` 또는 사장 아이디 중복 `fieldErrors` 빈 배열 — 둘 다 정비소·계정을 만들지 않음), `FORBIDDEN`(사장·정비사 토큰, X18)

- **정비소 이름·연락처, 사장 이름** (chagok-docs#216): 정비소 `name`과 `owner.name`은 앞뒤 공백을 뺀 1~50자(07 3.2·3.3 `VARCHAR(50)`, 26 `name`과 같음), 정비소 `phone`은 숫자·하이픈만 9~20자(06 고객 연락처와 같은 형식, 07 3.2 `VARCHAR(20)`). 어긋나면 400 `INVALID_INPUT` + 그 칸 `fieldErrors`.
- **`owner` 안의 칸 오류**: `fieldErrors[].field`는 점 경로로 쓴다 — `owner.loginId`·`owner.name`·`owner.temporaryPassword`(0.1 `purpose.itemIds`·`records`와 같은 방식). 화면(09 S-10)은 이 이름으로 그 칸에 오류를 보인다.

**사업자등록번호·정비소 주소** (D-73, 저장 칼럼 07 3.2 `shop.brn`·`shop.shop_address`, chagok-docs#126 PM 채택)

| 요청 | 타입 | 필수 | 검증 | 저장 |
|---|---|---|---|---|
| brn | string | ○ | 앞뒤 공백을 뺀 뒤 숫자와 하이픈만 받는다. 하이픈을 뺀 뒤 **숫자 10자리**. 검증번호(체크섬) 계산은 하지 않는다 | 하이픈을 뺀 숫자 10자리(예시는 `1234567890`). 다른 정비소와 같은 번호는 409(아래, D-104). 동시 저장은 DB UNIQUE가 막는다(D-107 V11, 07 3.2) |
| shopAddress | string | ○ | 앞뒤 공백을 뺀 뒤 1~200자. 주소 검색·외부 API 없음 | 앞뒤 공백을 뺀 값 |

- 어긋나면 400 `INVALID_INPUT`. 다른 칸 오류와 함께 `fieldErrors`에 모은다(0.2). 문구는 화면 blur 검사(09 S-10)와 같다.

  | field | 경우 | reason |
  |---|---|---|
  | `brn` | 없음·빈 값·공백만 | 필수 입력입니다. |
  | `brn` | (값이 있을 때) 하이픈을 뺀 뒤 숫자 10자리가 아님, 숫자·하이픈 밖의 문자 | 사업자등록번호는 숫자 10자리로 입력해 주세요. |
  | `shopAddress` | 없음·공백만 | 필수 입력입니다. |
  | `shopAddress` | 공백을 뺀 뒤 200자 초과 | 200자 이하로 입력해 주세요. |

  한 칸에는 문구 하나만 넣는다(빈 값이면 필수 문구만).

  ```json
  {
    "success": false,
    "data": null,
    "error": {
      "code": "INVALID_INPUT",
      "message": "입력값을 확인해 주세요.",
      "fieldErrors": [
        { "field": "brn", "reason": "사업자등록번호는 숫자 10자리로 입력해 주세요." },
        { "field": "shopAddress", "reason": "필수 입력입니다." }
      ],
      "details": null
    }
  }
  ```

- **사업자등록번호 중복 금지 (D-104, chagok-docs#349)**: 다른 정비소에 같은 번호(숫자로 비교 — 하이픈·공백 무시)가 있으면 409 `CONFLICT` + `fieldErrors: [{ "field": "brn", "reason": "다른 정비소에 등록된 사업자등록번호입니다." }]`(0.2). 빈 문자열 `''`(V2 이전 정비소)은 비교하지 않는다. 종사업장·사업자단위과세 예외는 없다. **서버가 확인하는 순서**: 본문 형식 400 → 사업자등록번호 중복 409 → 사장 아이디 중복 409 → 저장(한 트랜잭션). 54·68과 같은 서버 검사 한 곳을 쓴다. 서버 검사를 함께 통과한 동시 요청은 DB UNIQUE(`uk_shop_brn_key`, D-107 V11)가 막아 같은 409 `CONFLICT` + `fieldErrors` `brn`이 된다(07 3.2)
- 두 값은 정비소 목록(31)에 넣지 않는다(개인사업자의 사업자등록번호는 개인정보일 수 있어 노출을 늘리지 않음). 이 필수·검증 규칙은 32로 만드는 새 정비소부터이고, V2 이전에 있던 행(빈 문자열 `''`)은 그대로 둔다. 시연 시드 정비소 A·B는 이 저장 형식과 같은 숫자 10자리 가짜 값이고, 정비소 C만 담당자가 정한 실제 기관 값(저장 형식은 같음)이다(07 3.2·7.1).

#### 33·34 POST `/api/admin/shops/{shopId}/suspend`·`/resume` — 정비소 이용 정지·재개 (서비스 관리자, F-ADM-02)

요청 본문이 없다. 응답은 바뀐 정비소의 id와 상태다. 화면(S-10)은 성공하면 31을 다시 읽는다.

| 번호 | 요청 | 응답 data | 하는 일 |
|---|---|---|---|
| 33 | `POST /api/admin/shops/{shopId}/suspend` | `{ shopId, status }` | 정비소를 `SUSPENDED`로. 응답 `status`는 `SUSPENDED` |
| 34 | `POST /api/admin/shops/{shopId}/resume` | `{ shopId, status }` | 정비소를 `ACTIVE`로. 응답 `status`는 `ACTIVE` |

```json
{ "success": true, "data": { "shopId": 3, "status": "SUSPENDED" }, "error": null }
```

```json
{ "success": true, "data": { "shopId": 3, "status": "ACTIVE" }, "error": null }
```

위 예시는 순서대로 33·34다.

- **효과 (04 F-ADM-02, 05 POL-15)**: 정지하면 그 정비소의 사장·정비사 계정은 01 로그인이 403 `SHOP_SUSPENDED`다. 정비소 데이터와 계정은 그대로 둔다. **이미 발급된 토큰도 정비소 API 요청마다 403 `SHOP_SUSPENDED`로 막는다**(D-97 S6, 0.6 1b·POL-15, 비활성 정비사의 기존 토큰 차단 POL-146과 같은 방식). 재개하면 다시 로그인할 수 있다. 사장 비밀번호 재발급(35)은 정비소 상태와 관계없이 할 수 있다.
- **같은 요청을 한 번 더 부르면 오류다**(멱등으로 두지 않는다, 8.5 43~47·8.1 50과 같다). 이미 `SUSPENDED`인 정비소에 33, 이미 `ACTIVE`인 정비소에 34는 409 `INVALID_STATUS_TRANSITION`이고 상태를 바꾸지 않는다. 화면은 409를 받으면 31을 다시 읽는다.
- **서버가 확인하는 순서**(8.5와 같은 「형식 → 대상 → 지금 상태」): 경로 `shopId` 형식(400 `INVALID_INPUT`, 0.3 타입 불일치) → 정비소가 없으면 404 `NOT_FOUND` → 지금 상태(409 `INVALID_STATUS_TRANSITION`) → 저장. 사장·정비사 토큰(403 `FORBIDDEN`, X18)은 그보다 앞의 경로 규칙에서 막는다. 서비스 관리자는 정비소에 속하지 않으므로 정비소 소유 확인(`getOwned`)은 없다.
- 에러: `INVALID_INPUT`(경로 형식), `NOT_FOUND`(없는 정비소), `INVALID_STATUS_TRANSITION`(이미 그 상태). 새 에러 코드는 없다.

#### 35 POST `/api/admin/shops/{shopId}/owner-password-reset` — 사장 임시 비밀번호 재발급 (서비스 관리자)

```json
{ "temporaryPassword": "********" }
```

```json
{ "success": true, "data": null, "error": null }
```

- 대상은 경로 정비소의 사장 계정이다. 해시를 바꾸고 `password_change_required = true`. 서비스 관리자는 기존 비밀번호를 볼 수 없다(05 POL-16). 정비소 데이터·사장 계정은 그대로다.
- 그 사장이 이미 받은 토큰은 다음 요청부터 403 `PASSWORD_CHANGE_REQUIRED`(0.6). 그 정비소에 현재 약관 버전 동의 기록이 있으면 약관은 다시 묻지 않는다.
- 에러: `NOT_FOUND`(없는 정비소), `INVALID_INPUT`(비밀번호 규칙), `FORBIDDEN`(사장·정비사 토큰, X18)

#### 53·54 GET·PATCH `/api/admin/shops/{shopId}` — 정비소 정보 조회·수정 (서비스 관리자, F-ADM-01, D-70 예외 chagok-docs#296)

계약은 chagok-docs#301에서 구현 전에 정했고(chagok-backend#190·chagok-frontend#175가 그대로 구현), P1 문서 일괄 반영으로 옮겼다.

**53 GET** — 수정 화면이 최신 값을 채울 때 쓴다.

- 응답 data: `{ shopId, name, phone, brn, shopAddress, version }`. `brn`은 저장 형식 그대로 숫자 10자리. V2 이전 정비소는 `brn`·`shopAddress`가 빈 문자열 `""`(07 3.2). `version`(number, D-104)은 사업장정보 version(07 4.6 `profile_version`, 67·68과 같은 값) — 54가 그대로 돌려보낸다
- 상태·생성일·사장 계정 정보·정비소 안의 숫자는 주지 않는다. **31 목록은 그대로**(`brn`·`shopAddress`·연락처를 목록에 더하지 않음, 32)

```json
{ "success": true, "data": { "shopId": 3, "name": "새길카센터", "phone": "02-0000-0003", "brn": "1234567890", "shopAddress": "서울시 새길구 새길로 1", "version": 0 }, "error": null }
```

**54 PATCH** — 정비소 정보 수정.

```json
{ "name": "새길카센터", "phone": "02-0000-0033", "brn": "123-45-67890", "shopAddress": "서울시 새길구 새길로 2", "version": 0 }
```

```json
{ "success": true, "data": { "shopId": 3, "name": "새길카센터", "phone": "02-0000-0033", "brn": "1234567890", "shopAddress": "서울시 새길구 새길로 2", "version": 1 }, "error": null }
```

- 요청 `{ name, phone, brn, shopAddress, version }` **다섯 칸 모두 필수**. 네 칸의 검증·앞뒤 공백 제거·오류 문구는 **32와 같다**(이름 1~50자, 연락처 숫자·하이픈 9~20자, 사업자등록번호는 하이픈을 뺀 숫자 10자리·체크섬 없음·하이픈 제거 저장, 주소 1~200자). `version`(D-104)은 53이 준 값 — 빠지면 「필수 입력입니다.」, 숫자가 아니면 본문을 읽을 수 없는 400(`fieldErrors` 빈 배열, 0.2, 68과 같음). 한 칸에 문구 하나
- 응답 data: 53과 같은 모양(바뀐 뒤 값)
- 위 다섯 칸 밖의 필드(`shopId`·`status`·`createdAt`·`owner` 등)는 무시한다(X8과 같은 방식). 정비소 id·상태·생성일·`created_by_admin_id`·사장·정비사 계정과 정비소 안의 데이터는 바뀌지 않는다
- 보낸 값이 지금 값과 모두 같으면 200으로 지금 값을 돌려주고 아무것도 바꾸지 않는다(22와 같음, `version`도 그대로). 한 칸이라도 바뀌면 `version` 1 증가
- **정지(`SUSPENDED`) 정비소도 수정할 수 있다**(35 「정비소 상태와 관계없이」와 같음). 수정은 로그인·상태에 영향이 없다
- **동시 수정은 `version`으로 막는다**(D-104 — 이전의 「마지막 저장이 이긴다」를 바꿈). 53으로 읽은 뒤 다른 관리자의 54나 사장의 68이 먼저 저장했으면 409 `CONCURRENT_MODIFICATION`이고 아무것도 바꾸지 않는다. 화면은 53을 다시 읽어 최신 값을 보이고 다시 고치게 한다(0.2). 서버는 바뀐 칼럼만 저장해 54와 33·34가 겹쳐도 54가 상태(정지)를 되돌리지 않고 33·34도 이름·연락처를 되돌리지 않는다(33·34는 `version`을 바꾸지 않음)
- **서버가 확인하는 순서**: 경로 `shopId`·본문 형식(400 `INVALID_INPUT`) → 정비소 없음(404 `NOT_FOUND`) → `shop` 행 잠금 → `version` 다름(409 `CONCURRENT_MODIFICATION`) → 다른 정비소에 같은 사업자등록번호(409 `CONFLICT` + `fieldErrors` `brn`, 32·68과 같은 검사 한 곳, 자기 정비소의 지금 번호를 그대로 두는 저장은 허용) → 저장·`version` 증가·변경 이력(한 트랜잭션). 사장·정비사 토큰(403 `FORBIDDEN`, X18)은 그보다 앞의 경로 규칙에서 막는다. 정비소 소유 확인(`getOwned`)은 없다(서비스 관리자는 정비소에 속하지 않음)
- 바뀐 이름·연락처는 다음 문자 초안(28)부터 쓰인다
- 에러: `INVALID_INPUT`, `NOT_FOUND`, `CONCURRENT_MODIFICATION`, `CONFLICT`, `FORBIDDEN`, (공통) `AUTH_REQUIRED`. 새 에러 코드 없음(D-104로 기존 코드 두 개를 더 씀)
- **변경 이력 (D-104)**: 바뀐 칸마다 `shop_change_log` 한 행(`actor_type = 'ADMIN'`, 07 4.6) — `name`·`phone`·`shopAddress`는 값 그대로, `brn`은 68과 같이 값 대신 「변경됨」. 54는 상태조회(60)를 하지 않으므로 `brnCheck`는 없다
- 사업자등록번호·주소·연락처는 로그·오류 메시지에 남기지 않는다
- **(P2-E1·D-104) 사장의 68과 겹칠 때**: 54와 68은 같은 `shop` 행·같은 `version`을 쓴다. 54가 먼저 저장하면 사장의 68은 409 `CONCURRENT_MODIFICATION`(67을 다시 읽음), 68이 먼저면 54가 409. 54가 바꾼 값은 사장 쪽 67·68에 그대로 보인다

#### 50 POST `/api/staff/{staffId}/deactivate` — 정비사 비활성화 (사장, F-STF-01, D-57·D-62)

요청 본문 없음. 응답은 비활성화된 계정의 id와 상태다. 화면(S-09)은 성공하면 25 목록을 다시 읽는다.

```json
{ "success": true, "data": { "staffId": 2, "active": false }, "error": null }
```

예시의 `mech_a`(2)는 시드 그대로면 유효 예약의 담당이라 409다(07 7.3). 19로 재배정한 뒤 보내면 위 응답이다.

| 응답 data | 설명 |
|---|---|
| staffId | 비활성화한 정비사 계정 id (경로 값 그대로) |
| active | 항상 `false` |

- 대상은 **그 정비소의 정비사**다. 사장만 호출할 수 있고 정비사 토큰은 403 `FORBIDDEN`이다.
- **유효 예약이 있으면 못 한다.** 그 정비사가 담당(`assignee_staff_id`)인 유효 예약(`RESERVED` + 예약 날짜 ≥ 오늘, 또는 `IN_PROGRESS`, 14·16과 같은 정의)이 하나라도 있으면 409 `HAS_ACTIVE_RESERVATION`이고 비활성화하지 않는다. 사장이 먼저 19로 재배정한다. `error.details`는 `{ "reservationId": n }` 하나다(그 정비사 담당 유효 예약 가운데 가장 이른 예약, 16의 `RESERVATION_ACTIVE_EXISTS`와 같은 모양, 0.2). 화면은 그 예약을 열어 재배정을 안내한다. 취소·완료·노쇼 예약, 날짜가 어제 이전인 `RESERVED`("처리 필요") 예약은 막지 않는다.
- 비활성 정비사가 담당인 날짜 지난 「처리 필요」 예약이 19(일시 변경)·39(접수)로 다시 유효 예약이 될 수 있지만 **막지 않는다**. 비활성 정비사가 담당인 예약은 사장이 19로 재배정한다(범위 동결 D-70에 맞는 작은 쪽, chagok-docs#216 PM 답). 19에서 `assigneeId`를 보내지 않고 일시·목적만 바꾸는 요청은 담당이 비활성이어도 400이 아니다(담당 확인은 `assigneeId`를 보낼 때만, X13).
- 사장 계정이 대상이면 400 `INVALID_INPUT`(`fieldErrors`는 `staffId`). 없는 계정·다른 정비소 계정은 404 `NOT_FOUND`(X15).
- **이미 비활성인 정비사**를 다시 보내면 409 `INVALID_STATUS_TRANSITION`이다(멱등 200으로 두지 않는다. 43~47과 같다, 8.5). 화면은 409를 받으면 25를 다시 읽는다. 재활성화 API는 없다(F-STF-01).
- 효과(서버가 `staff.active`로 판정): 01 로그인 403 `ACCOUNT_INACTIVE` / 비활성화 전에 받은 토큰도 다음 요청부터 403 `ACCOUNT_INACTIVE`(0.6의 2번, D-62, X19, 같은 정비소 다른 계정은 영향 없음) / 36 담당 후보에서 제외(단 `colorIndex`는 비활성 포함 계정 id 순서 그대로) / 16·19·12·37의 담당·`mechanicId`로 보내면 없는 id와 같은 400(X13) / **과거 예약·기록의 담당 이름은 그대로 보임**(활성 여부로 거르지 않음).
- 에러: `NOT_FOUND`(X15), `INVALID_INPUT`(대상이 사장, 경로 `staffId` 형식), `FORBIDDEN`(정비사 토큰), `INVALID_STATUS_TRANSITION`(이미 비활성), `HAS_ACTIVE_RESERVATION`.
- **서버가 확인하는 순서**(8.5와 같은 「형식 → 소유 → 지금 상태 → 업무 조건」): 경로 `staffId` 형식(400) → 정비소 소유(없음·다른 정비소는 404, X15) → 대상이 사장이면 400 `INVALID_INPUT` → 이미 비활성이면 409 `INVALID_STATUS_TRANSITION` → 유효 예약이 있으면 409 `HAS_ACTIVE_RESERVATION` → 저장. 사장·정비사 구분(403)은 그보다 앞의 권한 확인에서 한다. 시드 `owner_a`는 유효 예약 담당이라 사장 대상 400이 409보다 먼저다.
- 25 정비사 목록에는 `active`를 더하지 않는다. 25는 활성 계정만 주므로 S-09에 「비활성」 꼬리표는 없고, 50이 성공하면 25를 다시 읽어 그 줄이 사라진다(chagok-docs#216 PM 답. 비활성 정비사를 보여 줘야 하면 `active` 추가는 하위 호환 필드 추가다).

#### 51 POST `/api/staff/{staffId}/password-reset` — 정비사 임시 비밀번호 재발급 (사장)

```json
{ "temporaryPassword": "********" }
```

```json
{ "success": true, "data": null, "error": null }
```

- 대상은 **그 정비소의 정비사**다. 해시를 바꾸고 `password_change_required = true`. 계정·정비 기록·담당 예약은 그대로다.
- 그 정비사가 이미 받은 토큰은 서명이 유효해도 다음 요청부터 403 `PASSWORD_CHANGE_REQUIRED`(0.6) — 새 비밀번호를 정할 때까지 CRM을 쓸 수 없다.
- 에러: `NOT_FOUND`(없는 계정·다른 정비소 계정, X15), `INVALID_INPUT`(비밀번호 규칙, 대상이 사장 계정 — 사장 본인은 24, 사장 재발급은 서비스 관리자 35), `FORBIDDEN`(정비사 토큰).
- **비활성 정비사가 대상**이면 400 `INVALID_INPUT`, `fieldErrors: [{ "field": "staffId", "reason": "비활성화된 계정입니다." }]`이다. 비활성 계정은 로그인할 수 없고(0.6 `ACCOUNT_INACTIVE`) 재활성화 API도 없어 재발급이 의미가 없다. 대상이 사장 계정일 때의 400도 `field`는 `staffId`다(50과 같은 모양, chagok-docs#216, 옛 ❓7).

#### 52 POST `/api/me/terms-agreement` — 서비스 이용약관 동의 (사장)

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| termsVersion | string | ○ | 03이 준 `termsVersion`(서버의 현재 약관 버전)과 같아야 한다 |

```json
{ "termsVersion": "2026-11-23" }
```

```json
{
  "success": true,
  "data": { "shopId": 1, "termsVersion": "2026-11-23", "acceptedAt": "2026-11-24T09:10:00" },
  "error": null
}
```

- 서버가 정비소·동의한 사장(토큰)·약관 버전·동의 시각(`Clock`)을 기록한다(07 4.4). 체크박스 상태는 보내지 않는다 — 요청 자체가 동의이고, 화면은 체크 전에는 버튼을 비활성화한다(09 S-01).
- 같은 정비소가 같은 버전에 이미 동의했으면 새로 기록하지 않고 기존 기록을 200으로 돌려준다(두 번 눌러도 기록 하나). 단 (P2-E1) 아래 단서의 사장은 403이다.
  - (P2-E1) 단, 동의를 마치고 0.6 5번(사업장정보 미완료)에 있는 사장이 52를 다시 보내면 200이 아니라 403 `SHOP_PROFILE_REQUIRED`다 — 52는 5번의 허용 API가 아니다(0.6, chagok-backend#250, 현 상태 유지 결정 chagok-docs#335 issuecomment-7403963857 6). 화면은 이 403을 03 재조회로 처리한다(0.2). 사업장정보를 마치면 다시 위처럼 200이다.
- 에러: `INVALID_INPUT`(버전이 현재 버전과 다름 → 화면은 03을 다시 불러 최신 버전을 보여 줌), `PASSWORD_CHANGE_REQUIRED`(비밀번호 변경 전), `FORBIDDEN`(정비사 토큰 — 정비사에게는 필수 동의가 없다, D-61), (P1 공통) `ACCOUNT_INACTIVE`, (P2-E1) `SHOP_PROFILE_REQUIRED`(동의를 마치고 사업장정보가 미완료인 사장이 다시 보냄, 0.6 5번)
- 약관 전문·개인정보 처리방침은 API로 내려주지 않는다. 화면이 버전별 전문(또는 링크)과 처리방침 링크를 보여 준다. 전문 작성·법률 검토는 별도 선행 과제다(04 F-AUTH-04, 05 POL-46).

### 8.2 30 GET `/api/stats/customers?from=&to=` — 신규·재방문 고객 집계 (P1, F-STAT-01, 34)

사장·정비사(06). 로그인 계정의 정비소만 센다(요청의 `shopId`는 읽지 않음, X8). 규칙은 chagok-docs#216 PM 채택안(2026-11-29).

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| from, to | string(date) | ○ | `YYYY-MM-DD`, 둘 다 포함. 누락·형식 오류는 400 `INVALID_INPUT`(그 필드). `from` > `to`면 400(`from`, 15·42와 같은 규칙). 기간 상한은 없다(화면의 「직접 선택」) |

| 응답 data | 타입 | 설명 |
|---|---|---|
| newCustomers | number | `customer.created_at`의 서울 날짜(서버 `Clock`, 07 1장)가 기간 안인 고객 수 |
| returningCustomers | number | 기간 안에 방문이 있고 **`from` 이전**에도 방문이 있는 고객 수(04 F-STAT-01 원문). 방문 = 서로 다른 `visit_key`, 외부 기록만 있는 방문 제외(05 POL-45), 방문일 = 그 방문의 외부가 아닌 기록 중 가장 늦은 날(D-77). 고객 지표(05·07)와 같은 판정(CONVENTIONS 4장 「방문」 행). 처음 온 고객이 기간 안에 두 번 와도 재방문이 아니다 |

```json
{
  "success": true,
  "data": { "newCustomers": 3, "returningCustomers": 5 },
  "error": null
}
```

비활성·익명화 고객(D-56)도 이 집계에 **포함한다**(고객의 현재 상태로 거르지 않는다). 집계는 그 기간에 있었던 일이라, 나중에 고객을 정리해도 지난 기간의 숫자가 바뀌지 않는다(chagok-docs#282). 에러: `INVALID_INPUT`, (P1 공통) `FORBIDDEN`(서비스 관리자 토큰).

### 8.3 28·29 문자 초안·연락 결과 기록 (P1, F-CON-01·02, chagok-docs#263)

사장·정비사(06, D-57). 로그인 계정의 정비소만(요청의 `shopId`는 읽지 않음, X8). 28은 `screen/target`이 조립하고(정비소명·정비소 연락처는 `shop.api`에서 읽기만, chagok-docs#263 PM 답), 29는 `domain/contact`가 `customer.api`로 고객 행을 잠가 읽어 소속·익명화 여부를 확인하고 저장한다(익명화 49와 겹쳐도 익명화된 고객에게 메모가 남지 않게. CONVENTIONS 3장, chagok-docs#263 (a)). 두 API 모두 새 에러 코드는 없다.

#### 28 GET `/api/targets/{customerId}/message-draft` — 문자 초안

| 응답 data | 타입 | 설명 |
|---|---|---|
| customerId | number | |
| phone | string | **전체 번호**(발송용, D-40, 05 POL-38). 마스킹하지 않는다 |
| text | string | 고정 템플릿 1종(04 F-CON-01). 그 고객의 14 대상 차량·항목을 묶고 도래 먼저(05 POL-110). 끝 줄은 수신거부 안내 「수신을 원하지 않으시면 {정비소 연락처}로 알려 주세요」로 고정(D-81, 05 POL-115). 화면은 문장을 만들지 않고 그대로 복사·전달한다 |

서버가 확인하는 순서: 경로 `customerId` 형식(정수가 아니면 400 `INVALID_INPUT`, 0.3 타입 불일치) → 소유(`customer.api`, 없음·다른 정비소 고객이면 404 `NOT_FOUND`) → **대상 여부**: 14 목록에 나오지 않는 고객이면 404 `NOT_FOUND`. 안내 수신 미동의(05 POL-33), 도래·임박 항목이 있는 차량이 없음, (D-56 칼럼 이후) 비활성·익명화 고객이 여기에 든다. 소유와 대상 여부는 같은 응답이라 동의 여부가 응답으로 드러나지 않는다.

```json
{
  "success": true,
  "data": {
    "customerId": 1,
    "phone": "010-0000-0001",
    "text": "[차곡카센터] 김민수 고객님, 12가0001 차량의 엔진오일(도래, 마지막 기록 2026-05-17) 정비 시기가 되었습니다. 방문 예약은 02-0000-0001로 연락 주세요.\n수신을 원하지 않으시면 02-0000-0001로 알려 주세요"
  },
  "error": null
}
```

`text`의 문장(변수 밖 부분)은 예시다. 변수(04 F-CON-01: 정비소명·고객명·차량번호·항목·상태·마지막 기록일·정비소 연락처)와 끝 줄은 고정이고, 문장은 구현 PR(chagok-backend#138)에서 정해 이 예시를 고친다.

#### 29 POST `/api/contacts` — 연락 결과 기록

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| customerId | number | ○ | 누락은 400 `INVALID_INPUT`(`fieldErrors[].field = customerId`). 숫자가 아니면 0.2(본문을 읽을 수 없음)대로 400, `fieldErrors` 빈 배열. 없음·다른 정비소 고객은 404 `NOT_FOUND`(0.1 「요청 본문 안의 id」) |
| result | string | ○ | 0.4 연락 결과 6개 중 하나. 누락은 400(`result`). 6개 밖 값·문자열이 아님은 enum으로 읽을 수 없어 0.2대로 400, `fieldErrors` 빈 배열(12 `type`과 같음) |
| memo | string/null | | 07 4.3 `VARCHAR(200) NULL`. 보낸 값이 200자를 넘으면 400 `INVALID_INPUT`(`memo`). 보내지 않음·`null`·빈 문자열·공백만이면 `null`로 저장하고, 그 밖에는 앞뒤 공백을 뺀 값을 저장한다 |

| 응답 data | 타입 | 설명 |
|---|---|---|
| contactId | number | 새 `contact_log.id` |

서버가 확인하는 순서: 형식(본문 읽기·필수 누락·`memo` 길이, 400. 칸 오류는 `fieldErrors`에 모은다, 0.2) → 고객 소유(`customer.api`, 없음·다른 정비소 고객이면 404, 같은 응답) → (D-56 칼럼 이후) **익명화한 고객이면 409 `INVALID_STATUS_TRANSITION`**(이름·연락처가 지워져 연락할 수 없는 고객이라 기록하지 않는다) → 저장(`contacted_at` = 서버 `Clock`, `staff_id` = 토큰의 계정). **비활성 고객은 기록할 수 있다**(소속과 익명화 여부만 확인. 04 F-CUS-10은 새 예약·정비 기록을 막지만, 연락은 사람이 이미 한 일이라 막지 않는다. 기록 직전에 사장이 비활성화해도 방금 한 연락 기록이 사라지지 않는다). **안내 수신 동의·대상 여부는 확인하지 않는다**(chagok-docs#263 (a) ④ 소속만). 연락은 사람이 이미 한 일이라 기록을 막지 않는다(예: 「연락 거부」 기록 뒤 동의를 해제한 고객을 다른 탭에서 다시 기록). 「연락 거부」를 기록해도 동의는 바뀌지 않는다. 동의 해제는 화면이 확인 대화상자를 거쳐 22로 따로 보낸다(자동 해제 없음, 05 POL-112). 기록은 수정·삭제하지 않는다(07 4.3). 그래서 연락 기록이 있는 고객은 이력이 있는 고객이라 삭제(45)할 수 없다(409 `HAS_HISTORY`, `contact_log` FK `RESTRICT`, chagok-docs#282). 익명화(49) 때는 그 고객의 `contact_log.memo`만 비운다(8.4 49, PM 답 chagok-backend#155).

```json
{ "customerId": 1, "result": "ABSENT", "memo": "저녁에 다시 연락" }
```

```json
{ "success": true, "data": { "contactId": 1 }, "error": null }
```

에러: 28·29 모두 `INVALID_INPUT`, `NOT_FOUND`, (P1 공통) `FORBIDDEN`(서비스 관리자 토큰). 29는 `INVALID_STATUS_TRANSITION`(익명화 고객)도 난다. 다른 정비소 고객은 X15.

### 8.4 48·49 보관 기간 경과 고객·익명화 (P1, F-CUS-11, 34-2)

8장 표의 48·49 모양은 그대로다. 비어 있던 48 원소 모양·49 오류는 chagok-docs#216 PM 답(옛 ❓12·❓13)으로 정했다. 사장만(정비사 403 `FORBIDDEN` K8, 서비스 관리자 403 X16), 로그인 계정의 정비소만 본다(X8·X15).

#### 48 GET `/api/customers/retention-due?q=&page=&size=&sort=` — 보관 기간 경과 고객 목록 (사장)

쪽 나누기 목록이다(0.2 목록 응답, `page`·`size`는 0.1).

(P2-E5, D-101) 쿼리 `q`·`sort`와 응답 `totalAll`·`criteria`, 마지막 쪽 맞춤을 더한다(0.1 「목록 검색·정렬·마지막 쪽」). `q`·`sort`를 빼면 지금과 같은 순서·결과다(새 필드만 붙고, 범위 밖 쪽만 마지막 쪽으로 바뀜, 0.1 ①).

| 요청 | 타입 | 설명 |
|---|---|---|
| q | string | (P2-E5) 이름·연락처 일부. 05·74와 같은 정규화로 비교한다(공백·하이픈·대소문자 무시, 0.1 공통 `q`). 50자 이하(0.1). 보관 기간이 지난 고객 안에서만 찾는다. 연락처는 비교에만 쓰고 응답에 싣지 않는다 |
| sort | string | (P2-E5) 아래 표 |

| sort 필드 | 기본 방향 | 정렬 값 |
|---|---|---|
| `baseDate` (기본) | asc | 기준일 — 오래 지난 순(지금의 48 순서) |
| `lastVisitDate` | desc | 마지막 방문일. 방문이 없으면 맨 뒤 |
| `createdAt` | desc | 고객 등록 **날짜**(일 단위) |
| `name` | asc | 이름(문자 코드 순 — 한글은 가나다순) |

같은 값이면 **고객 id 오름차순**(아래 「정렬」의 기존 순서, 0.1 ②의 예외 — chagok-docs#335 확정 ①). 같은 날 등록한 고객끼리도 id 오름차순이다(확정 ③).

```json
{
  "success": true,
  "data": {
    "items": [
      { "customerId": 22, "name": "최예시", "lastVisitDate": null, "baseDate": "2020-11-30", "vehicles": [] },
      { "customerId": 21, "name": "정예시", "lastVisitDate": "2021-03-02", "baseDate": "2021-03-02", "vehicles": [ { "vehicleId": 31, "plateNumber": "77타0031" } ] }
    ],
    "page": 0,
    "size": 20,
    "totalElements": 2,
    "totalPages": 1,
    "totalAll": 2,
    "criteria": { "retentionYears": 5, "basis": "LAST_VISIT_OR_REGISTERED" }
  },
  "error": null
}
```

시연 시드에는 보관 기간이 지난 고객이 3명(방문 없음 고예시·마지막 방문 5년 초과 남예시·유효 예약이 있는 도예시) 있고 기준일 오름차순으로 도예시 → 고예시 → 남예시가 나온다. 비활성 고객(구휴면)과 5년 직전 고객(엄직전)은 보관 기간이 지나지 않아 나오지 않는다(07 7.2). 예시 값은 그 모양을 보이는 가상 값이다. 첫 줄은 방문이 없어 기준일이 등록일인 고객이다.

- **정렬**: `baseDate` 오름차순(보관 기간이 지난 지 가장 오래된 고객이 먼저), 같으면 `customerId` 오름차순. (P2-E5) `sort`를 주면 위 표, 같은 값 순서는 그대로 `customerId` 오름차순.
- **5년 경계**(PM 결정, chagok-docs#300): 「기준일 + 5년」은 달력 연 단위로 더하고, 기준일이 2월 29일이면 평년의 2월 28일로 맞춘다(`LocalDate.plusYears` 동작). 판정은 서울 날짜 기준 「기준일 + 5년 ≤ 오늘」(49도 같다).
- **나오는 고객**: 비활성 고객(`INACTIVE`)도 나온다(보관 기간은 비활성 여부와 무관하고, 거래를 끊은 고객이 주 대상이다. 49도 막지 않는다). 익명화한 고객(`ANONYMIZED`)은 나오지 않는다(이미 처리됐고 49를 다시 보내면 409, K20). chagok-docs#281 PM 리뷰.

| 응답 data.items[] | 타입 | 설명 |
|---|---|---|
| customerId | number | 고객 id |
| name | string | 고객 이름(마스킹 없음, 8장 표) |
| lastVisitDate | string(date)/null | 그 고객 차량들의 마지막 방문일(외부 기록만 있는 방문 제외, 04 F-CUS-11). 방문이 없으면 `null` |
| baseDate | string(date) | 기준일. `lastVisitDate`, 그것이 `null`이면 고객 등록일이라 항상 값이 있다. 기준일 + 5년 ≤ 오늘인 고객만 나온다(04 F-CUS-11) |
| vehicles[] | array | `{ vehicleId, plateNumber }`(05 목록의 `vehicles[]`와 같은 모양, 마스킹 없음). 차량이 없으면 `[]` |

| 응답 data (P2-E5) | 타입 | 설명 |
|---|---|---|
| page | number | 실제 쪽. 요청 쪽이 마지막 쪽보다 크면 마지막 쪽(0.1) |
| totalAll | number | 검색어 `q` 없이 센 보관 기간 경과 고객 전체 수. `q`가 없으면 `totalElements`와 같다 |
| criteria.retentionYears | number | 보관 기간(년). 지금은 항상 5(05 POL-42) |
| criteria.basis | string | 기준일 정의. 지금은 `LAST_VISIT_OR_REGISTERED` 하나(= 위 `baseDate`: 마지막 방문일, 없으면 등록일). 화면(09 S-09)은 이 값으로 선정 기준을 설명하고 날짜를 다시 계산하지 않는다. 모르는 값이면 설명을 보이지 않는다 |

- 에러: `INVALID_INPUT`(쪽 나누기 값, 0.1. (P2-E5) `q` 50자 초과는 `field` `q`, 허용하지 않는 `sort`는 `field` `sort`), `FORBIDDEN`.

#### 49 POST `/api/customers/{customerId}/anonymize` — 익명화 (사장, 되돌릴 수 없음)

요청 본문 없음.

```json
{ "success": true, "data": { "customerId": 7, "anonymizedAt": "2026-11-24T10:00:00" }, "error": null }
```

예시 값은 가상이다. 시연 시드의 공식 시나리오 고객(예: 고객 7)에게 보내면 409 `RETENTION_NOT_REACHED`이고, 보관 경과 고객 중 유효 예약이 있는 고객에게 보내면 409 `HAS_ACTIVE_RESERVATION`이다(07 7.2).

| 응답 data | 설명 |
|---|---|
| customerId | 익명화한 고객 id (경로 값 그대로) |
| anonymizedAt | 익명화 일시(0.1 일시 형식). 07 `customer.anonymized_at`과 같은 값 |

- **서버가 확인하는 순서**(8.5와 같음): 경로 `customerId` 형식(400) → 정비소 소유(없음·다른 정비소는 404, X15) → 이미 익명화한 고객이면 409 `INVALID_STATUS_TRANSITION`(멱등 200으로 두지 않는다. 익명화 고객의 43·44·45·29와 같다) → 5년 미경과면 409 `RETENTION_NOT_REACHED` → 유효 예약이 있으면 409 `HAS_ACTIVE_RESERVATION`(`details`는 `null`) → 저장. 비활성 고객(`INACTIVE`)도 익명화할 수 있다(48에 나옴).
- 요청에 `version`은 없다. 서버가 읽은 뒤 저장할 때 22·23 수정과 겹쳐 낙관적 락이 충돌하면 409 `CONCURRENT_MODIFICATION`이다(`Customer`·`Vehicle`의 `@Version`). 화면은 48 목록을 다시 읽는다. 22·23·29·49는 같은 고객 행을 잠가 읽으므로, 겹치면 보통 앞 요청이 끝난 뒤 처리되어 정상 처리되거나 409 `INVALID_STATUS_TRANSITION`이다. 409 `CONCURRENT_MODIFICATION`은 잠금 밖의 쓰기가 끼어든 예외 경우다(chagok-docs#305).
- **메모 처리**(PM 답, chagok-backend#155 2026-12-01): 같은 트랜잭션에서 그 고객의 `contact_log.memo`를 모두 비운다(결과·연락일·기록 계정은 남아 이력은 유지). 정비 기록 `memo`, 예약 `purpose_memo`·정정 사유는 건드리지 않는다(차량·정비 이력·예약은 보존, 05 POL-42·43·44). 입력 화면의 「이름·연락처를 적지 마세요」 안내는 이번 범위에서 만들지 않는다.
- 에러: `NOT_FOUND`, `INVALID_INPUT`(경로 형식), `INVALID_STATUS_TRANSITION`(이미 익명화), `RETENTION_NOT_REACHED`, `HAS_ACTIVE_RESERVATION`, `CONCURRENT_MODIFICATION`, `FORBIDDEN`.

### 8.5 43~47 고객·차량 비활성화·삭제 (P1, F-CUS-10, D-56, chagok-docs#282)

사장만(06, 정비사 403 `FORBIDDEN` K8, 서비스 관리자 403 X16). 로그인 계정의 정비소만 보고(요청의 `shopId`는 읽지 않음, X8), 없는 id·다른 정비소 id는 같은 404 `NOT_FOUND`(X15). 모두 요청 본문이 없고, 경로 id가 정수가 아니면 400 `INVALID_INPUT`(0.3 타입 불일치). 판정과 저장은 `screen/lifecycle`이 조립한다(D-74, chagok-docs#221). 새 에러 코드는 없다.

| 번호 | 요청 | 응답 data | 하는 일 |
|---|---|---|---|
| 43 | `POST /api/customers/{customerId}/deactivate` | `{ customerId, status }` | 고객을 `INACTIVE`로. 응답 `status`는 `INACTIVE` |
| 44 | `POST /api/customers/{customerId}/activate` | `{ customerId, status }` | 고객을 `ACTIVE`로. 응답 `status`는 `ACTIVE` |
| 45 | `DELETE /api/customers/{customerId}` | 없음(`data: null`) | 고객과 그 고객의 이력 없는 차량을 지운다(서버가 차량 → 고객 순, 한 트랜잭션, 07 1장) |
| 46 | `POST /api/vehicles/{vehicleId}/deactivate` | `{ vehicleId, active }` | 차량을 비활성으로. 응답 `active`는 `false` |
| 47 | `POST /api/vehicles/{vehicleId}/activate` | `{ vehicleId, active }` | 차량을 활성으로. 응답 `active`는 `true` |

**서버가 확인하는 순서**: 형식(400) → 정비소 소유(`getOwned`, 없음·다른 정비소는 404) → 지금 상태(409 `INVALID_STATUS_TRANSITION`) → 업무 조건(`HAS_ACTIVE_RESERVATION`·`HAS_HISTORY`, 409) → 저장. 판정 전에 대상 행을 잠그고 예약 등록·변경(16·19)도 같은 행을 확인해, 판정과 저장 사이에 예약이 새로 생기는 경우를 막는다(chagok-docs#223 리뷰).

| 번호 | 409 `INVALID_STATUS_TRANSITION` | 그 밖의 409 |
|---|---|---|
| 43 | 고객이 이미 `INACTIVE`, 또는 `ANONYMIZED` | `HAS_ACTIVE_RESERVATION`: 그 고객 차량 중 하나라도 유효 예약(상태 `RESERVED` + 예약 날짜 ≥ 오늘, 또는 `IN_PROGRESS`)이 있음(K5). 지난 날짜의 `RESERVED`만 있으면 비활성화할 수 있다 |
| 44 | 고객이 이미 `ACTIVE`, 또는 `ANONYMIZED`(익명화는 되돌릴 수 없다) | 없음 |
| 45 | 고객이 `ANONYMIZED` | `HAS_HISTORY`: 고객과 연결된 기록이 하나라도 있음 = 정비 기록, 예약(취소·노쇼 포함), 연락 기록(K1). 차량에 딸린 기록도 그 고객의 이력이다 |
| 46 | 차량이 이미 비활성, 또는 그 차량의 **고객이 `ACTIVE`가 아님**(차량은 고객 상태를 따르므로 이미 비활성으로 보인다) | `HAS_ACTIVE_RESERVATION`: 그 차량의 유효 예약이 있음 |
| 47 | 차량이 이미 활성, 또는 그 차량의 **고객이 `ACTIVE`가 아님**(고객을 먼저 활성화해야 한다) | 없음 |

- **같은 요청을 한 번 더 부르면 오류다**(멱등으로 두지 않는다). 상태 충돌을 숨기면 다른 직원이 먼저 처리한 것을 모르고 넘어가기 때문이다. 화면은 409를 받으면 최신 상태를 다시 불러온다.
- **고객을 비활성화해도 차량의 `active`는 바꾸지 않는다.** 조회에서 걸러낼 뿐이라, 고객을 다시 활성화(44)하면 차량은 자기 값으로 돌아온다. 차량만 따로 비활성화한 것(46)은 고객을 활성화해도 비활성으로 남고 47로 켠다.
- 비활성 고객·차량에는 새 예약(16)·예약 변경(19)·방문 접수(39)·정비 기록(12)·차량 추가(08)가 409 `INVALID_STATUS_TRANSITION`(비활성 고객의 활성 차량도 같다). 기존 기록 조회(07·09·11)는 그대로 된다. 연락 결과 기록(29)은 비활성 고객에게도 허용한다(8.3).
- 비활성 고객·차량은 재점검 대상(14)·홈 「오늘 연락할 고객」(04)에서 빠지고, 05는 기본으로 안 나온다(`includeInactive=true`면 나온다. 익명화 고객은 어느 경우에도 안 나온다).
- 에러 요약: 43 `NOT_FOUND`·`FORBIDDEN`·`INVALID_STATUS_TRANSITION`·`HAS_ACTIVE_RESERVATION`, 44 `NOT_FOUND`·`FORBIDDEN`·`INVALID_STATUS_TRANSITION`, 45 `NOT_FOUND`·`FORBIDDEN`·`INVALID_STATUS_TRANSITION`·`HAS_HISTORY`, 46 `NOT_FOUND`·`FORBIDDEN`·`INVALID_STATUS_TRANSITION`·`HAS_ACTIVE_RESERVATION`, 47 `NOT_FOUND`·`FORBIDDEN`·`INVALID_STATUS_TRANSITION`.

```json
{ "success": true, "data": { "customerId": 10, "status": "INACTIVE" }, "error": null }
```

```json
{ "success": true, "data": { "customerId": 10, "status": "ACTIVE" }, "error": null }
```

```json
{ "success": true, "data": null, "error": null }
```

```json
{ "success": true, "data": { "vehicleId": 11, "active": false }, "error": null }
```

```json
{ "success": true, "data": { "vehicleId": 11, "active": true }, "error": null }
```

위 예시는 순서대로 43·44·45·46·47이다. 409 예시는 공통 응답 형식(0.2)대로 `error.code`에 위 표의 코드가 들어간다.

### 8.6 27 PATCH `/api/items/{itemId}` — 항목 기준표 수정 (P1, F-ITEM-01, 사장)

8장 표의 27 모양은 그대로다. 표·JSON이 비어 있던 채 backend(chagok-backend#174)가 먼저 구현했고 프론트(chagok-frontend#159)도 그 동작을 따랐다. 이 절은 **구현된 동작을 옮긴 것**이고, 정책 2건(전부 끄기·동시 수정)은 PM 결정(chagok-docs#299)이다.

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| cycleMonths | number | | 바꿀 개월. 정수 1~32767(07 3.6 SMALLINT, CHECK > 0). 범위 밖이면 400 `fieldErrors` 「1 이상이어야 합니다.」·「32767 이하여야 합니다.」 |
| cycleKm | number | | 바꿀 km. 정수 1 이상(07 3.6 INT). 1 미만이면 「1 이상이어야 합니다.」, INT 범위를 넘는 수는 본문을 읽을 수 없어 400(`fieldErrors` 빈 배열, 0.2) |
| active | boolean | | 켜기(`true`)·끄기(`false`) |

```json
{ "cycleMonths": 12, "active": true }
```

```json
{ "success": true, "data": { "itemId": 1, "code": "ENGINE_OIL", "name": "엔진오일", "cycleMonths": 12, "cycleKm": 10000, "active": true, "sortOrder": 1 }, "error": null }
```

- 바꿀 필드만 보낸다. 없거나 `null`인 필드는 바꾸지 않는다. 셋 다 없는 빈 본문 `{}`은 400 `INVALID_INPUT` + `fieldErrors: [{ "field": "body", "reason": "바꿀 값을 하나 이상 보내야 합니다." }]`
- 응답 data는 13의 항목 하나(바뀐 뒤 값)
- **서버가 확인하는 순서**: 형식·범위(400) → 빈 본문(400) → 정비소 소유(경로 `itemId`가 그 정비소 항목인지, 아니면 404 `NOT_FOUND`, X15) → 저장. 정비사 토큰은 403 `FORBIDDEN`, 요청 `shopId`는 무시(X8)
- **항목을 전부 꺼도 막지 않는다**(최소 1개 규칙 없음, PM 결정 chagok-docs#299). 전부 끄면 재점검 대상이 비고 S-08 기록 입력·S-02 예약 목적에서 고를 항목이 없다. 다시 켜면 돌아온다(상태를 저장하지 않으므로 이관 없음, 04 F-ITEM-01)
- **동시 수정**: `version`이 없고 마지막 쓰기가 이긴다. 409 `CONCURRENT_MODIFICATION`을 내지 않는다(PM 결정 chagok-docs#299, 07 3.6에 `version`·`updated_at`이 없는 것과 같은 결정)
- 에러: `INVALID_INPUT`, `NOT_FOUND`(없는 항목·다른 정비소 항목, X15), `FORBIDDEN`(정비사), (공통) `AUTH_REQUIRED`

### 8.7 55 GET `/api/vehicles/{vehicleId}/visits/{visitKey}` — 방문 한 건 (P1-보완, F-CUS-05, D-99, 사장·정비사)

방문 상세 화면 S-11의 본문(chagok-docs#314, 계약 chagok-docs#317 issuecomment-7342822605). 읽기 전용이고 DB 변경은 없다. **응답 data는 11 `items[]` 한 줄과 같은 모양·같은 규칙**이다(`visitKey`·`visitDate`·`mileage`·`staffName`·`records[]`, `records[]`의 P0-나머지 필드 포함). 지난 방문과 비교하는 `previous` 칸은 두지 않는다(화면이 이미 받은 11 첫 쪽에서 찾는다, PM 결정 chagok-docs#317 issuecomment-7368270122).

| 경로 변수 | 타입 | 검증 |
|---|---|---|
| vehicleId | number | 정수가 아니면 400 `INVALID_INPUT`(field `vehicleId`, 「형식이 올바르지 않습니다.」) |
| visitKey | string | UUID 8-4-4-4-12(16진, 대소문자 무관). 아니면 400 `INVALID_INPUT`(field `visitKey`, 「방문 식별자 형식이 올바르지 않습니다.」) |

- **서버가 확인하는 순서**: 형식(400) → 차량 소유(없는 차량·다른 정비소 차량 404 `NOT_FOUND`, X2) → 그 차량에 그 방문이 없으면 404 `NOT_FOUND`(같은 정비소 다른 차량의 방문도 404, X14). 404는 있는지 드러내지 않는다
- `version`이 없다(읽기 전용). 기록 수정은 기존 37(M-03)이고, 화면은 저장 뒤 55·11을 다시 부른다
- 에러: `INVALID_INPUT`, `NOT_FOUND`, `FORBIDDEN`(서비스 관리자, X16), (공통) `AUTH_REQUIRED`

```json
{
  "success": true,
  "data": {
    "visitKey": "5eed0000-0000-4000-8000-000000000015", "visitDate": "2026-10-24", "mileage": null, "staffName": "김정비",
    "records": [
      { "recordId": 16, "itemId": 1, "itemName": "엔진오일", "type": "REPLACE", "date": "2026-10-24", "memo": null,
        "source": "SHOP", "inspectResult": null, "version": 0, "edited": false, "staff": { "staffId": 2, "name": "김정비" }, "mileage": null }
    ]
  },
  "error": null
}
```

### 8.8 56 POST `/api/items` — 새 항목 추가 (P1-보완, F-ITEM-01, D-100, 사장)

항목 기준표에 정비소가 쓰는 항목을 더한다(chagok-docs#316, 계약 chagok-docs#317 issuecomment-7343768480). 요청에 `code`·`shopId`는 받지 않는다(서버가 정함, X8). DB 변경은 없다(07 3.6 `service_item`에 행 추가).

| 요청 | 타입 | 필수 | 검증 |
|---|---|---|---|
| name | string | ○ | 앞뒤 공백을 뺀 1~30자. 「필수 입력입니다.」·「30자 이하로 입력해 주세요.」 |
| cycleMonths | number | ○ | 정수 1~32767(27과 같음). 「필수 입력입니다.」·「1 이상이어야 합니다.」·「32767 이하여야 합니다.」 |
| cycleKm | number | ○ | 정수 1 이상(27과 같음). 「필수 입력입니다.」·「1 이상이어야 합니다.」. INT 범위 밖·소수·JSON 오류는 400(`fieldErrors` 빈 배열, 0.2) |

```json
{ "name": "냉각수", "cycleMonths": 24, "cycleKm": 40000 }
```

```json
{ "success": true, "data": { "itemId": 7, "code": "CUSTOM_1", "name": "냉각수", "cycleMonths": 24, "cycleKm": 40000, "active": true, "sortOrder": 7 }, "error": null }
```

- 응답 data는 13의 항목 하나. `code` = `CUSTOM_n`(그 정비소의 가장 큰 n + 1), `active` = `true`, `sortOrder` = 그 정비소의 가장 큰 값 + 1(표 맨 뒤)
- **서버가 확인하는 순서**: 형식·범위(400) → 그 정비소 항목 행 잠금 → 항목 수 상한(이미 **12개**면 400 `INVALID_INPUT` + `fieldErrors: [{ "field": "name", "reason": "항목은 12개까지 만들 수 있습니다." }]`, 꺼진 항목 포함) → 같은 이름(앞뒤 공백을 뺀 값, 꺼진 항목 포함)이면 409 `CONFLICT` → 저장
- **동시 요청**: 항목 행을 잠근 뒤 상한·중복·`code`를 정하므로 두 요청이 같은 `code`·같은 이름·상한 초과로 저장되지 않는다. `UNIQUE(shop_id, code)`(07 3.6)는 마지막 보호이고, 잠금 교착 같은 드문 경우에는 500 `INTERNAL_ERROR`가 날 수 있다(화면은 자동으로 다시 보내지 않음, 05 POL-125). `version`은 없다(27과 같음)
- 새 항목은 대상 목록(14)·기록(12)·예약 목적(16·19)·항목 상태(10·17)에 기본 6개와 같이 나오고, S-07 약식 도면에는 찍지 않는다(0.4)
- 에러: `INVALID_INPUT`, `CONFLICT`(같은 이름), `FORBIDDEN`(정비사·서비스 관리자), (공통) `AUTH_REQUIRED`

### 8.9 57 GET `/api/insights/briefing` — 운영 브리핑 (P1-보완, F-STAT-01, 사장)

오늘 확인할 업무를 한 화면(S-13)에 모은다(계약 chagok-docs#317 issuecomment-7344348004·7344703034·7363924743, PM 결정 chagok-docs#315 issuecomment-7365068668·7368697732). 쿼리·본문 없음. **판정은 서버가 하고 화면은 받은 값을 글자로만 보인다**(상태를 프론트에서 계산하지 않음). 연락처는 싣지 않는다(이름·차량번호만, 연락은 기존 화면에서). 이동만 하고 예약·연락을 저절로 하지 않는다.

| 응답 data | 타입 | 설명 |
|---|---|---|
| date | date | 오늘(Asia/Seoul) |
| today | object | (P2-E2 확장) `{ byStatus, contacts }`. `byStatus`는 예약 시각이 오늘인 예약의 상태별 건수, 5개 상태(`RESERVED`·`IN_PROGRESS`·`COMPLETED`·`CANCELED`·`NO_SHOW`) 모두(0 포함, 58 `byStatus`와 같은 방식). `contacts`는 연락 시각이 오늘인 연락 기록 수(결과 무관) |
| tasks[] | array | 업무 7종, **아래 표 순서 고정**(우선순위 순), 0건도 싣는다 |
| tasks[].key, unit | string | 아래 표 |
| tasks[].count | number | 업무 건수(단위는 아래 표) |
| tasks[].targetCount | number | 중복을 뺀 대상 수. `RESERVATION` 단위는 `count`와 같고, `TODAY_RESERVATIONS`만 0(건수만 보이고 목록 없음) |
| tasks[].reason | string | 판정 규칙 문구(서버 고정, 아래 표) |
| tasks[].items[] | array | 대상 목록 최대 20. `{ reservationId(number/null), customerId, customerName, vehicleId(number/null), plateNumber, date }`. `reservationId`는 예약 기준 업무일 때만, 고객 기준 업무(연락 후 미예약)의 `vehicleId`는 그 고객의 첫 활성 차량. `date`는 그 업무의 기준 날짜(예약 날짜·다음 정비일·연락일·취소된 예약의 날짜. `NO_SHOW_NOT_FOLLOWED`이면 노쇼한 예약의 날짜) |
| topTask | string/null | (P2-E2 확장) `tasks` 순서대로 `count` > 0인 첫 업무의 `key`(`TODAY_RESERVATIONS` 제외). 모두 0이면 `null` |
| distinctCustomerCount | number | 도래·임박 미연락, 연락 후 미예약, 취소 후 미재예약, 노쇼 후 미예약 고객의 합집합 수(「오늘 확인할 고객 n명」) |
| inventory | object | (P2-E2 확장) `{ total, out, low }` — 사용 중(active) 부품 품목 수, 그 가운데 75 `stockStatus`가 `OUT`·`LOW`인 수 |
| slots.days[] | array | 내일부터 7일의 `{ date, count, closed }`. `count`는 등록 예약 수(취소 제외). 영업시간·수용량이 없으므로 「예약 가능」이 아니다. `closed`(P2-E2 확장)는 운영시간을 설정한 정비소에서 정기 휴무 요일이나 임시 휴무 날짜면 `true`, 미설정이면 늘 `false`(16·19와 같은 판정) |
| slots.lowest[] | date[] | 휴무(`closed`)가 아닌 날 가운데 가장 적은 날짜들. 7일이 모두 휴무면 빈 배열 |
| slots.hint | string/null | 도래 미연락 차량이 있을 때만 「등록 예약이 적은 날에 재점검 방문을 제안해 볼 수 있습니다. 예약 가능 여부는 정비소 일정으로 확인하세요.」, 없으면 null |

| key | unit | count / targetCount | reason (서버 고정) |
|---|---|---|---|
| `PAST_DUE_RESERVATION` | RESERVATION | 예약 수 / 같음 | 예약 시각이 지났는데 방문 접수·완료·취소·노쇼 처리가 되지 않은 예약 |
| `DUE_NOT_CONTACTED` | CUSTOMER | 차량 수 / 고객 수 | 재점검 기한이 지났는데(도래) 예약이 없고 최근 30일 연락 기록이 없는 차량 |
| `SOON_NOT_CONTACTED` | CUSTOMER | 차량 수 / 고객 수 | 재점검이 다가오는데(임박) 예약이 없고 최근 30일 연락 기록이 없는 차량 |
| `CONTACTED_NO_RESERVATION` | CUSTOMER | 고객 수 / 같음 | 최근 30일 안 마지막 연락이 부재·연락함인데 그 뒤 예약이 생기지 않은 고객 |
| `CANCELED_NOT_REBOOKED` | VEHICLE | 차량 수 / 같음 | 최근 30일 안 예약이 취소됐는데 그 뒤 예약·방문이 확인되지 않은 차량(같은 정비 목적인지는 알 수 없음) |
| `NO_SHOW_NOT_FOLLOWED` (P2-E2 확장) | VEHICLE | 차량 수 / 같음 | 최근 30일 안 노쇼였는데 그 뒤 예약·방문·연락이 확인되지 않은 차량 |
| `TODAY_RESERVATIONS` | RESERVATION | 오늘 예약 수(취소 제외) / 0 | 오늘 예약(취소 제외). `items`는 빈 배열 |

- 「최근 30일」은 오늘 포함 30일(「연락함」 꼬리표 D-59와 같은 길이). 도래·임박은 14 대상 목록의 판정(cycle) 그대로다
- `PAST_DUE_RESERVATION`은 비활성·익명화 고객의 예약도 포함한다(처리해야 할 예약이므로)
- 「취소 후 미재예약」은 취소된 예약의 **예약 시각**이 최근 30일 안인 활성 고객의 활성 차량이다(PM 결정 chagok-docs#315 ②, 취소 처리 시각 기준이 아님)
- 「노쇼 후 미예약」(P2-E2 확장, chagok-docs#335 issuecomment-7406155741 2장)은 같은 판정을 노쇼 예약 기준으로 쓰고, 그 고객의 연락 기록 가운데 기준 노쇼 예약 시각과 같거나 늦은 것이 있으면 뺀다. 목록은 기준 노쇼 예약 시각이 늦은 순
- P2-E2 확장(`today`·`topTask`·`inventory`·`NO_SHOW_NOT_FOLLOWED`·`slots.days[].closed`)은 기존 필드를 바꾸지 않고 더하기만 했다(구현 chagok-backend develop `BriefingResponse`)
- 에러: `FORBIDDEN`(정비사·서비스 관리자), (공통) `AUTH_REQUIRED`

```json
{
  "success": true,
  "data": {
    "date": "2026-12-03",
    "today": { "byStatus": { "RESERVED": 2, "IN_PROGRESS": 1, "COMPLETED": 0, "CANCELED": 1, "NO_SHOW": 0 }, "contacts": 2 },
    "tasks": [
      { "key": "PAST_DUE_RESERVATION", "count": 1, "targetCount": 1, "unit": "RESERVATION",
        "reason": "예약 시각이 지났는데 방문 접수·완료·취소·노쇼 처리가 되지 않은 예약",
        "items": [ { "reservationId": 3, "customerId": 6, "customerName": "정우성", "vehicleId": 6, "plateNumber": "11바0006", "date": "2026-12-02" } ] },
      { "key": "TODAY_RESERVATIONS", "count": 3, "targetCount": 0, "unit": "RESERVATION", "reason": "오늘 예약(취소 제외)", "items": [] }
    ],
    "topTask": "PAST_DUE_RESERVATION",
    "distinctCustomerCount": 4,
    "inventory": { "total": 12, "out": 1, "low": 2 },
    "slots": {
      "days": [ { "date": "2026-12-04", "count": 2, "closed": false }, { "date": "2026-12-05", "count": 0, "closed": false } ],
      "lowest": [ "2026-12-05" ],
      "hint": "등록 예약이 적은 날에 재점검 방문을 제안해 볼 수 있습니다. 예약 가능 여부는 정비소 일정으로 확인하세요."
    }
  },
  "error": null
}
```

위 예시는 `tasks` 7개 중 2개, `slots.days` 7개 중 2개만 적었다.

### 8.10 58 GET `/api/insights/report?from=&to=` — 운영 분석 (P1-보완 + P2-E2·E3, F-STAT-01, 사장)

기간의 운영 숫자를 한 번에 준다(S-12, 계약 chagok-docs#317 issuecomment-7344348004·7363226664·7363924743·7369477665·7371208653, PM 결정 chagok-docs#315 issuecomment-7368697732 ①~④). **산식은 서버 한 곳**이고 화면은 받은 값을 글자·그래프로만 보인다. 전환율(`conversionRate`)과 판단 규칙 R4·R5는 두지 않는다(PM 결정 안 B). (D-21 개정, chagok-docs#315 issuecomment-7467969729) 예약 건수·시간대 집계(`byHour`·`byWeekdayHour`·`reservationsBySlot`·`assigneeLoads` 등)는 여러 칸 예약도 **1건으로 시작 시각에** 센다 — 계약 변경 없음(57 `slots.days`·42 건수도 같다).

아래 표·JSON은 **P1-보완 계약**이다. P2-E2·E3(chagok-docs#335)는 기존 필드를 그대로 두고 **필드를 더하기만** 하며, 최대 기간을 366일로 늘린다 — 더하는 것은 이 절 끝 「P2-E2·E3 확장」에 단계별로 적는다.

| 쿼리 | 타입 | 규칙 |
|---|---|---|
| from, to | date | 선택, 둘 다 포함. 기본값은 `to` = 오늘, `from` = `to` − 29일(30일). 미래 `to`도 그대로 쓴다 |

- **서버가 확인하는 순서**(모두 400 `INVALID_INPUT`): 형식(그 쿼리, 「형식이 올바르지 않습니다.」) → DB 날짜 범위 1000-01-01 ~ 9999-12-30 밖(그 쿼리, 「날짜를 확인해 주세요.」, 0.1 기간 쿼리 날짜와 같음) → `from` > `to`(field `from`, 「시작일은 종료일보다 늦을 수 없습니다.」) → 기간 초과(field `from`): P1-보완 구현은 92일(「기간은 92일 이내로 골라 주세요.」), **P2-E2 1단계부터 366일(「기간은 366일 이내로 골라 주세요.」)**
- **비율**: 모두 0~1(소수 넷째 자리 반올림)이고 **분모가 0이면 `null`**(0%가 아님). 분모가 5 미만이면 화면이 「표본 적음(n건)」을 붙인다(PM 결정 5장 ①). 분모 칸: 상태별 비율·취소율 = `reservations.total`, 노쇼율 = `reservations.pastReservations`, 재방문율 = `visits.visitedCustomers`, 연락 결과 비율 = `contacts.total`, 14일 안 재예약 비율 = `cancellations.withTime`
- 고객 수·차량 수·예약 건수·방문 횟수·기록 건수는 서로 다른 칸이다. 이전 기간 = 같은 길이의 바로 앞 기간

| 응답 data | 설명 |
|---|---|
| period, previousPeriod | `{ from, to, days }` |
| reservations | `total`(기간 안 예약 시각인 예약, 모든 상태) · `byStatus`(5개 상태 → 건수, 0 포함) · `byStatusRate`(상태 → 비율/null) · `cancelRate`(취소 / total) · `noShowRate`(노쇼 / `pastReservations`) · `pastReservations`(예약 시각이 지난 예약 중 취소 아닌 것) · `previousTotal` · `previousCanceled` · `totalChange`(total − previousTotal) |
| byDay[] | 기간의 모든 날짜 `{ date, reservations(취소 제외), canceled }` |
| byWeekday[] | 7개(MONDAY~SUNDAY) `{ weekday, count, days(기간 안 그 요일 날짜 수, 휴무일 포함), average(count / days, days 0이면 null) }` — 영업일만 센 평균은 「P2-E2·E3 확장」의 `businessHours.byWeekday`(E1 연동) |
| byHour[] | 예약이 있는 시(時)만 `{ hour, count }`(취소 제외) |
| byWeekdayHour[] | 0인 칸은 싣지 않음 `{ weekday, hour, count }`(취소 제외) |
| visits | `visits` · `visitedVehicles` · `visitedCustomers` · `returningCustomers` · `returningRate`(재방문 고객 / 방문 고객, 30과 같은 정의) |
| contacts | `total`(기간 안 연락 기록 수) · `byResult`(6개 결과 → 건수, 0 포함) · `byResultRate` · `contactedCustomers`. 연락 → 예약 전환율은 산정하지 않는다(예약함 비율만, PM 결정 5장 ④) |
| canceledNotRebooked | `{ count, items[] }` — 57 `CANCELED_NOT_REBOOKED`와 같은 정의(활성 고객의 활성 차량), `items` 최대 20(최근 취소 예약 순) `{ vehicleId, plateNumber, customerId, customerName, canceledReservationDate }` |
| cancellations | 기간 안 예약 시각의 취소 예약(= `byStatus.CANCELED` 집합) 중 취소 시각(07 `reservation.canceled_at`, V5) 기준 지표. `withTime` · `withoutTime`(취소 시각 기록 전 취소, 아래 두 지표에서 뺌) · `rebookedWithin14Days`(취소 시각부터 14일 안(취소 날짜 ~ +14일 23:59)에 같은 차량에 새로 등록된(등록 시각 ≥ 취소 시각) 취소·노쇼 아닌 예약이 있는 취소 건수) · `rebookedWithin14DaysRate`(분모 `withTime`) · `leadTime` `{ SAME_DAY(0일 이하), D1_2, D3_7, D8_PLUS }`(예약 날짜 − 취소 날짜) |
| byAssignee[] | 담당 배정 건수(평가 아님) `{ staffId, name, reservations(취소 제외), completed }` |
| byItem[] | 기록일이 기간 안인 정비 기록 수(방문 수 아님) `{ itemId, name, total, byType{ REPLACE, INSPECT, EXTERNAL, DECLINE } }`, `sortOrder` 순 |
| suggestions[] | 사실 기반 제안 — P1-보완은 R2·R3만(PM 결정 5장 ⑥), P2-E2 2단계부터 R6·R7·R8·R9·R13을 더한다(「P2-E2·E3 확장」). 조건이 풀리면 다시 조회할 때 사라진다(저장 없음). 아래 표 |

| id | 만드는 조건 | message (서버 고정, n은 근거 수) | evidence | link |
|---|---|---|---|---|
| R2 | `canceledNotRebooked.count` > 0 | 「취소 뒤 예약·방문이 확인되지 않은 차량 n대가 있습니다. 방문 일정을 확인해 보세요.」 | `{ vehicles }` | `CANCELED_LIST` |
| R3 | 57 `CONTACTED_NO_RESERVATION` > 0(오늘 기준 최근 30일, **57 건수와 같다**, PM 결정 ③) | 「최근 30일 안 마지막 연락이 부재·연락함인데 그 뒤 예약이 확인되지 않은 고객 n명이 있습니다.」 | `{ customers }` | `CONTACTED_LIST` |

- 에러: `INVALID_INPUT`, `FORBIDDEN`(정비사·서비스 관리자), (공통) `AUTH_REQUIRED`

```json
{
  "success": true,
  "data": {
    "period": { "from": "2026-11-04", "to": "2026-12-03", "days": 30 },
    "previousPeriod": { "from": "2026-10-05", "to": "2026-11-03", "days": 30 },
    "reservations": {
      "total": 24, "byStatus": { "RESERVED": 4, "IN_PROGRESS": 1, "COMPLETED": 15, "CANCELED": 3, "NO_SHOW": 1 },
      "byStatusRate": { "RESERVED": 0.1667, "IN_PROGRESS": 0.0417, "COMPLETED": 0.625, "CANCELED": 0.125, "NO_SHOW": 0.0417 },
      "cancelRate": 0.125, "noShowRate": 0.0625, "pastReservations": 16, "previousTotal": 20, "previousCanceled": 2, "totalChange": 4
    },
    "byDay": [ { "date": "2026-11-04", "reservations": 1, "canceled": 0 } ],
    "byWeekday": [ { "weekday": "MONDAY", "count": 6, "days": 4, "average": 1.5 } ],
    "byHour": [ { "hour": 10, "count": 6 } ],
    "byWeekdayHour": [ { "weekday": "MONDAY", "hour": 10, "count": 3 } ],
    "visits": { "visits": 16, "visitedVehicles": 12, "visitedCustomers": 10, "returningCustomers": 4, "returningRate": 0.4 },
    "contacts": {
      "total": 9, "byResult": { "RESERVED": 3, "ABSENT": 3, "ALREADY_DONE": 1, "CONTACTED": 2, "WRONG_NUMBER": 0, "REFUSED": 0 },
      "byResultRate": { "RESERVED": 0.3333, "ABSENT": 0.3333, "ALREADY_DONE": 0.1111, "CONTACTED": 0.2222, "WRONG_NUMBER": 0, "REFUSED": 0 },
      "contactedCustomers": 7
    },
    "canceledNotRebooked": { "count": 1, "items": [ { "vehicleId": 3, "plateNumber": "56다0003", "customerId": 3, "customerName": "박지성", "canceledReservationDate": "2026-11-27" } ] },
    "cancellations": { "withTime": 2, "withoutTime": 1, "rebookedWithin14Days": 1, "rebookedWithin14DaysRate": 0.5,
      "leadTime": { "SAME_DAY": 1, "D1_2": 1, "D3_7": 0, "D8_PLUS": 0 } },
    "byAssignee": [ { "staffId": 2, "name": "김정비", "reservations": 15, "completed": 10 } ],
    "byItem": [ { "itemId": 1, "name": "엔진오일", "total": 9, "byType": { "REPLACE": 7, "INSPECT": 0, "EXTERNAL": 1, "DECLINE": 1 } } ],
    "suggestions": [
      { "id": "R2", "message": "취소 뒤 예약·방문이 확인되지 않은 차량 1대가 있습니다. 방문 일정을 확인해 보세요.", "evidence": { "vehicles": 1 }, "link": "CANCELED_LIST" }
    ]
  },
  "error": null
}
```

위 예시의 배열은 일부만 적었다(`byDay`는 실제로 기간의 모든 날짜, `byWeekday`는 7개).

#### P2-E2·E3 확장 (chagok-docs#335)

계약 원본: chagok-docs#335 issuecomment-7372537183(1단계)·7373056467(2단계)·7381693062(E3)·7372422712(문턱 확정값)·7382125904(정정 5건, 재검토 7382570232). 권한·정비소(사장만, 토큰 `shopId`만 — X8·X9·X16)와 위 P1-보완 필드의 정의는 그대로다. 저장 없음(조회 때 계산), 생성형 AI·예측 없음.

**단계별 도입** — 코드는 단계마다 필드를 **더하기만** 한다. 앞 단계 PR은 자기 범위만 이 절과 대조한다.

| 단계 | 코드 PR | 더하는 응답 필드 | `summaries[].chart` | 제안 |
|---|---|---|---|---|
| P1-보완 | (develop) | 위 표 | — | R2·R3 |
| E2 1단계 | chagok-backend#242·chagok-frontend#232 | `includesToday`·`comparison`·`summaries` + 최대 기간 366일 | 9개(TREND·STATUS·WEEKDAY_HOUR·VISITS·CONTACTS·CANCELED_NOT_REBOOKED·CANCELLATIONS·ITEMS·ASSIGNEES) | R2·R3 |
| E2 2단계 | chagok-backend#243·chagok-frontend#233 | `byWeekdayHourOutcome`·`noShows`, `contacts.absentFollowUp`, `cancellations.visitedWithin30Days`·`cancellations.repeatVehicles` | +NO_SHOWS (10개) | +R6·R7·R8·R9·R13 |
| E3 | chagok-backend#244·chagok-frontend#234 | `maintenance`·`assigneeLoads`·`vehicles` | +MAINTENANCE·VEHICLE_MODELS·VEHICLE_BANDS (13개) | — |
| E2 3단계 | chagok-backend#251·chagok-frontend#241 | `cancelReasons`·`contactReservations` (요청: 16 `contactLogId`, 20 `cancelReason`) | — (CANCELLATIONS에 R10 id) | +R10 |
| E1 연동 | chagok-backend#233·chagok-frontend#221 (2026-12-06) | `businessHours` — P2-E1 운영시간(8.14)을 날짜마다 그날 적용된 값으로 | +BUSINESS_HOURS (14개) | — |

**공통 규칙(더함)**
- 익명화·비활성 고객·차량은 집계 건수에는 들고 **업무 목록과 R2·R3·R6에서는 빠진다**(57과 같은 「활성 고객의 활성 차량」). R7·R8·R9·R13·R10은 집계 기반이라 거르지 않는다. 목록에 연락처는 싣지 않는다.
- **`Recovery` `{observed, count, rate, pending}`** — 분모 판정: 사건 날짜 + N일째가 오늘보다 앞이면 관찰 끝(`observed`), 아니면 `pending`(미회복으로 보지 않음). `rate` = `count`/`observed`(0이면 null). 셈 창: 연락·재예약은 **사건 시각 뒤**(같은 날 포함) ~ N일째 날, 방문·교체는 사건 날짜 **다음 날** ~ N일째 날.
- **반복**(취소·노쇼): 예약 시각이 (오늘 − 12개월) 00:00 이후(상한 없음, B2a 노쇼 횟수와 같은 기간)인 그 상태 예약이 같은 차량에 2회 이상.

**더하는 응답 필드**

| 필드 | 뜻 |
|---|---|
| `includesToday` | 기간 끝이 오늘이면 true(진행 중 — 건수 감소를 단정하지 않음) |
| `contacts.absentFollowUp` (Recovery) | 기간 안 「부재」 중 7일 안 같은 고객 다음 연락 |
| `cancellations.visitedWithin30Days` (Recovery)·`cancellations.repeatVehicles` | 취소 날짜 다음 날 ~ 30일째 같은 차량 방문 / 반복 취소 차량 수(공통 규칙). 대상은 `withTime` 취소 |
| `byWeekdayHourOutcome[]` `{weekday, hour, total, canceled, noShow}` | 요일×시 칸별 예약(취소 포함)·취소·노쇼, 0인 칸 없음(#335 issuecomment-7373056467) |
| `noShows` `{count, firstVisitPlanned, repeatVehicles, contactedWithin7Days, rebookedWithin14Days, visitedWithin30Days, slotReused, notRecovered{count, items[≤20]}}` | 취소와 따로. `count` = `byStatus.NO_SHOW`. `firstVisitPlanned` = 예약 날짜 전 그 차량 방문이 없던 노쇼. `repeatVehicles` = 반복 노쇼 차량 수(공통 규칙, 정비소 전체 — R7의 「반복 노쇼 차량」도 같음). 회복 3개(Recovery) = 7일 안 그 고객 연락 / 14일 안 같은 차량에 **노쇼 뒤 등록된** 취소·노쇼 아닌 예약 / 30일 안 방문. `slotReused` = 같은 시각·담당의 다른 방문 완료가 있던 노쇼(손실 시간·금액은 계산하지 않음). **`notRecovered`** = 기간 안 노쇼를 차량마다 가장 최근 1건으로 고른 뒤, 노쇼 날짜 + 14일이 지났고 그 노쇼 시각 뒤 지금까지 재예약(등록)·방문·연락이 하나도 없는 **활성 고객의 활성 차량**. 최근 12개월 안 마지막 연락 결과가 연락 거부·번호 오류인 고객 제외(정정 ①). 최근 노쇼 순 |
| `maintenance` `{byType, previousByType, repeatReplacements{count, vehicles, items[≤20]}, declineFollowUp}` | 구분별 기록 수 이번·직전. 반복 교체 = 기간 안 교체 중 같은 차량·항목의 바로 앞 교체가 1~180일 앞. `declineFollowUp`(Recovery) = 기간 안 거절 중 90일 안 같은 차량·항목 교체. 재점검 예정·경과는 계산하지 않는다(cycle, 14) |
| `assigneeLoads[]` `{staffId, name, reserved, inProgress, completed, noShow, peakDate, peakCount, byWeekday}` | 담당별 예약(취소 제외) 상태·가장 많은 날·요일별 — 평가·순위 아님, 일정 겹침은 판단하지 않음(겹침은 16·19가 막는다, D-21 개정) |
| `vehicles` `{byModel[≤10], otherVisits, yearBands, hiddenYearBands, unknownYear, mileageBands, hiddenMileageBands, unknownMileage, top[≤10], makerFuel}` | 차종 = 입력한 모델명 그대로(앞뒤 공백만 지움, `null` = 미입력), 방문 많은 순 10개, `otherVisits` = 나머지 차종 방문 합. 구간 = 기간 안 교체를 연식 5년(5의 배수 연도부터, 예 2015~2019)·기록 당시 주행거리 5만 km(0부터, 예 0~49,999) 구간으로(양 끝 포함, `unknown…` = 연식·주행거리 미기록 교체 수), **교체 5건 미만 구간은 싣지 않고 `hidden…`에 센다**. `top` = 전체 기간 누적 방문 많은 활성 차량. `makerFuel`은 항상 `"NOT_AVAILABLE"`(차량 기록에 제조사·연료 없음). 공식 교체 주기·고장률이 아니다 |
| `comparison[]` `{key, unit, current, previous, currentBase, previousBase, change, comparable, direction}` | 직전 기간 비교 7개(RESERVATIONS·CANCEL_RATE·NO_SHOW_RATE·VISITS·RETURNING_RATE·CONTACTS·RESERVED_RESULT_RATE). RATE는 두 분모 모두 5 이상일 때만 `comparable`, `direction`은 RATE \|change\| ≥ 0.05 · COUNT \|change\| ≥ 2일 때 UP·DOWN, 아니면 SAME, 비교 불가면 null. 노쇼율 분모는 두 기간 모두 지금 기준 지난 예약 |
| `summaries[]` `{chart, sentences[1~2], suggestionIds}` | 차트별 서버 요약 문장(규칙·문장 틀, 같은 응답이면 같은 문장). 데이터 0건이면 그 차트의 「…없습니다」 한 문장 |
| `cancelReasons` `{canceled, recorded, notRecorded, byReason}` | (3단계) 기간 안 예약 시각인 취소(`byStatus.CANCELED`와 같은 집합)의 취소 사유 구성. `byReason` = 5개 사유 → 건수(0 포함). 사유는 직원이 고른 분류(선택값)라 원인 판정이 아니고, 고르지 않았거나 기능 전 취소는 `notRecorded` |
| `businessHours` `{configured, effectiveFrom, knownDays, unknownDays, openDays, regularClosedDays, closureDays, reservationsBySlot, byWeekday[7], openHours[]}` | (E1 연동) **날짜마다 그날 적용된 운영시간**으로 본다 — 지금 운영시간으로 지난 날짜를 판정하지 않는다. 그날 운영시간 = 요일마다 그날(포함)까지 마지막으로 저장한 값(저장한 날부터 적용, 같은 날 여러 번이면 마지막 값). 서버가 운영시간 변경 이력(07 `shop_change_log`)에서 되살리고, 이력 없이 들어간 값(시드)은 지금 값이다. `effectiveFrom`(69와 같은 값, 처음 저장한 날) 전 날짜와 되살리지 못한 값(이력 값 형식이 다름)은 **모름**(`unknownDays`) — 영업일 칸·평균에서 빼고 지어내지 않는다. 미설정이면 `effectiveFrom` null, `knownDays`·`openDays`·`regularClosedDays`·`closureDays` 0, `unknownDays` = 기간 일수, `reservationsBySlot`은 전부 `UNKNOWN`, `byWeekday` 7개는 `openDays` 0·`count` 0·`average` null, `openHours` 빈 배열. 임시 휴무는 지난 날짜를 지울 수 없어(72 삭제는 오늘 이후만) 표의 날짜가 이력이다. `configured` = `effectiveFrom`이 있음. `knownDays` = 기간 중 아는 날, `openDays`·`regularClosedDays`·`closureDays` = 아는 날 중 영업일·정기 휴무 요일·임시 휴무(임시 휴무가 먼저). **`reservationsBySlot`** = 기간 안 예약 시각인 예약(취소 제외 — 응답 최상위 `byWeekday[].count` 합과 같다. 아래 `businessHours.byWeekday`는 영업일 예약만이라 합이 더 작을 수 있다)을 그날 운영시간으로 판정한 6개 → 건수(0 포함): `IN_HOURS`·`BREAK`·`OUTSIDE_HOURS`·`CLOSED_DAY`·`CLOSURE`·`UNKNOWN`. 판정은 16·19와 같은 한 곳(예약 시작 시각, 임시 휴무 → 정기 휴무 → 영업시간 밖(여는 시각 전·닫는 시각 이후) → 휴게). **`byWeekday`** 7개 `{weekday, openDays, count, average}` = 그 요일 영업일 수, 그 영업일들의 예약(시각 무관), `count / openDays`(소수 둘째 자리, 0이면 null). **`openHours`** = 요일×시 중 영업한 날이 하루라도 있는 칸만 `{weekday, hour, openDays}` — 그 시의 정시·30분 칸 중 하나라도 영업이면 연 것. 예약 가능 수·가동률은 계산하지 않는다(수용량 없음). 기존 칸(`byWeekday`·`byHour`·`byWeekdayHour` 등)의 뜻은 그대로 |
| `contactReservations` `{reservedContacts, linked, linkedRate, visited, pending}` | (3단계) 기간 안 결과 「예약함」 연락 기록(분모) 중 그 연락에서 바로 등록한 예약(16 `contactLogId`)이 있는 것·그 예약이 방문 완료·아직 예약/진행중. **전환율이 아니다** — 연결 기능 전 기록·따로 등록한 예약은 세지 않는다. `linkedRate` 분모 0이면 null. 연결된 예약이 취소·노쇼가 돼도 연락은 연결된 채 남고 다시 연결하지 않는다(새 예약은 연결 없이 등록) — 그래서 `linked − visited − pending` = 연결된 예약이 취소·노쇼로 끝난 수 |

**더하는 하위 모양**

| 이름 | 필드 |
|---|---|
| `Recovery` | `{observed, count, rate, pending}` |
| `OutcomeCell` | `{weekday, hour, total, canceled, noShow}` |
| `NoShowItem` | `{vehicleId, plateNumber, customerId, customerName, noShowDate}` |
| `RepeatItem` | `{vehicleId, plateNumber, itemName, previousDate, date}` |
| `AssigneeLoad` | `{staffId, name, reserved, inProgress, completed, noShow, peakDate, peakCount, byWeekday}` — `peakDate` 예약 없으면 null, `byWeekday` 요일 7개(0 포함) |
| `ModelCount` | `{model, vehicles, visits, records}` |
| `Band` | `{from, to, sample, items[{itemId, name, count}]}` — `items` 많은 순 |
| `TopVehicle` | `{vehicleId, plateNumber, model, visits, records, lastVisit}` — `model` 미입력이면 null, `lastVisit`(날짜) 방문이 없으면 null |
| `Comparison` | `{key, unit, current, previous, currentBase, previousBase, change, comparable, direction}` |
| `Suggestion` | `{id, message, evidence, link}` |
| `ChartSummary` | `{chart, sentences, suggestionIds}` |

**제안 규칙(R2~R13)** — 조건이 풀리면 다음 조회에서 사라진다(저장 없음). 이동만 하고 연락·예약·배정을 자동으로 바꾸지 않는다. 우선순위(1 → 4) 순, **같은 순위는 표 순서**(R2·R3·R6·R7·R8·R9·R13·R10). R6~R13·R10은 `evidence.alternatives`에 대안 2개(R2·R3에는 없음). R2·R3의 조건·문구는 위 P1-보완 표 그대로다.

| id | 우선 | 조건 | `evidence` | link |
|---|---|---|---|---|
| R6 | 1 | `noShows.notRecovered.count` ≥ 1 | `vehicles`, `alternatives` | `NO_SHOW_LIST` |
| R7 | 2 | 지금 ~ 7일 뒤 날의 끝 사이 예약·진행중 예약 중 반복 노쇼 차량 ≥ 1 | `vehicles`, `alternatives` | `UPCOMING` |
| R8 | 3 | 칸 취소+노쇼 ≥ 3, 칸 total ≥ 5, 칸 비율 ≥ 전체 비율 × 2(전체 total ≥ 5) — 가장 높은 칸 하나, 「원인은 기록만으로 알 수 없습니다」 | `weekday`, `hour`, `cellRate`, `allRate`, `alternatives` | `RESERVATIONS_TAB` |
| R9 | 3 | 당일·1~2일 전 취소 비중이 직전 기간보다 10%p 이상 큼(두 기간 `withTime` ≥ 5) | `current`, `previous`, `alternatives` | `RESERVATIONS_TAB` |
| R13 | 3 | 지금 ~ 7일 뒤 예약·진행중 ≥ 5이고 한 담당 비중 ≥ 60% — 「업무 평가가 아니라 일정 조정 참고」 | `staffId`, `share`, `alternatives` | `WORK_TAB` |
| R10 | 4 | (3단계) 사유를 고른 취소(`cancelReasons.recorded`) ≥ 5이고, 그중 한 사유 비중(그 사유 건수 ÷ `recorded`) ≥ 40%(가장 많은 사유 하나, 같으면 사유 순서) — 「사유는 직원이 고른 분류라 원인을 단정하지는 않습니다」 | `reason`, `share`, `recorded`, `alternatives` | `RESERVATIONS_TAB` |

`summaries[].chart` 14개: TREND·STATUS·WEEKDAY_HOUR·VISITS·CONTACTS·CANCELED_NOT_REBOOKED·CANCELLATIONS·ITEMS·ASSIGNEES·NO_SHOWS·MAINTENANCE·VEHICLE_MODELS·VEHICLE_BANDS·BUSINESS_HOURS(순서 고정은 아님 — 화면은 키로 찾는다). BUSINESS_HOURS(E1 연동): 예약(취소 제외)이 0건이면 「이 기간 취소를 뺀 예약이 없습니다.」, 미설정이면 「운영시간이 아직 설정되지 않아 영업일 기준으로 보지 않았습니다.」, 아는 날이 없으면 「이 기간은 운영시간을 알 수 없는 날(처음 저장한 M월 D일 전 등)이라 영업일 기준으로 보지 않았습니다.」 한 문장. 그 밖에는 1문장 = 아는 날이 모두 휴무면 「이 기간 운영시간을 아는 날은 모두 휴무일입니다.」, 영업일 예약 0건이면 「영업일 n일 동안 취소를 뺀 예약이 없습니다.」, 5건 미만이면 「영업일 n일 동안 예약이 m건뿐이라 요일 쏠림은 판단하지 않습니다.」, 그 밖은 「영업일 n일 기준 하루 평균 예약은 X요일이 a건으로 가장 많습니다.」(같으면 앞 요일). 2문장 = 「그날 운영시간 밖에 잡힌 예약이 k건 있습니다(영업시간 밖 a건 · 휴게 b건 · 휴무일 c건).」(0건인 칸은 뺌) → 없으면 「운영시간을 알 수 없는 n일(처음 저장한 M월 D일 전 등)은 영업일 기준에서 뺐습니다.」 → 둘 다 없으면 1문장만.

**JSON 예시**(P2 필드만, 줄임 — 배열·맵 일부만)
```json
{
  "period": { "from": "2026-10-26", "to": "2026-11-24", "days": 30 },
  "includesToday": true,
  "comparison": [
    { "key": "RESERVATIONS", "unit": "COUNT", "current": 24, "previous": 20, "currentBase": 24, "previousBase": 20, "change": 4, "comparable": true, "direction": "UP" },
    { "key": "RETURNING_RATE", "unit": "RATE", "current": 0.4, "previous": 0.5, "currentBase": 10, "previousBase": 4, "change": -0.1, "comparable": false, "direction": null }
  ],
  "noShows": {
    "count": 1, "firstVisitPlanned": 0, "repeatVehicles": 0,
    "contactedWithin7Days": { "observed": 1, "count": 0, "rate": 0.0, "pending": 0 },
    "rebookedWithin14Days": { "observed": 1, "count": 0, "rate": 0.0, "pending": 0 },
    "visitedWithin30Days": { "observed": 0, "count": 0, "rate": null, "pending": 1 },
    "slotReused": 0,
    "notRecovered": { "count": 1, "items": [{ "vehicleId": 4, "plateNumber": "78라0004", "customerId": 4, "customerName": "최지은", "noShowDate": "2026-11-04" }] }
  },
  "vehicles": { "byModel": [{ "model": "아반떼", "vehicles": 4, "visits": 6, "records": 7 }, { "model": null, "vehicles": 2, "visits": 2, "records": 3 }], "otherVisits": 0, "makerFuel": "NOT_AVAILABLE" },
  "suggestions": [
    { "id": "R6", "message": "노쇼 뒤 다시 예약·방문·연락이 없는 차량 1대가 있습니다.", "evidence": { "vehicles": 1, "alternatives": ["일정 확인 연락", "다음 점검 시기까지 메모만 남기기"] }, "link": "NO_SHOW_LIST" }
  ],
  "cancelReasons": { "canceled": 3, "recorded": 2, "notRecorded": 1,
    "byReason": { "CUSTOMER_SCHEDULE": 1, "DONE_ELSEWHERE": 1, "NOT_NEEDED": 0, "SHOP_SCHEDULE": 0, "OTHER": 0 } },
  "contactReservations": { "reservedContacts": 3, "linked": 1, "linkedRate": 0.3333, "visited": 0, "pending": 1 },
  "businessHours": {
    "configured": true, "effectiveFrom": "2026-11-05", "knownDays": 20, "unknownDays": 10,
    "openDays": 16, "regularClosedDays": 3, "closureDays": 1,
    "reservationsBySlot": { "IN_HOURS": 17, "BREAK": 1, "OUTSIDE_HOURS": 1, "CLOSED_DAY": 0, "CLOSURE": 1, "UNKNOWN": 1 },
    "byWeekday": [ { "weekday": "MONDAY", "openDays": 3, "count": 5, "average": 1.67 }, { "weekday": "SUNDAY", "openDays": 0, "count": 0, "average": null } ],
    "openHours": [ { "weekday": "MONDAY", "hour": 9, "openDays": 3 }, { "weekday": "MONDAY", "hour": 13, "openDays": 3 } ]
  },
  "summaries": [
    { "chart": "NO_SHOWS", "sentences": ["노쇼 1건 중 첫 방문 예정이던 예약은 0건입니다.", "노쇼 뒤 30일이 지난 건이 아직 없어 방문 회복은 판단하지 않습니다."], "suggestionIds": ["R6"] }
  ]
}
```
- 에러: 400 `INVALID_INPUT`(위 검증, `fieldErrors[0].field` = `from`/`to`), 401 `AUTH_REQUIRED`, 403 `FORBIDDEN`(정비사·서비스 관리자). 시험: 권한 3종·격리(B 정비소 미포함, 차량 지표 `findVehicleRefs` shop_id 조건 포함)·경계(366/367일, 관찰 7·14·30·90·180일, 분모 4·5, 구간 4·5건).
- ❓ 문서 정리 때 정할 것: 「가장 많은」 동점 문장, 끝이 미래인 기간의 `includesToday`, 직전 기간이 정비소 가입 전일 때 건수 비교 문장, `repeatReplacements.count`의 활성 차량 기준, R6·R7의 연락 미동의 고객 포함 여부(#335 issuecomment-7382570232 — 정해지면 위 R6·R7 행과 `noShows.notRecovered`에 반영).

### 8.11 59·60 공공데이터 조회 — 주소 검색·사업자 상태조회 (P1-보완 02-2 D·E, F-ADM-01, 서비스 관리자)

S-10 정비소 개설(32)·정비소 정보 수정(54) 화면의 입력 도우미다(계약 chagok-docs#317 issuecomment-7362567263·7365726791·7363287029, chagok-docs#315 ② 승인). 기존 32·53·54의 요청·응답·권한은 바뀌지 않는다.

**공통**

| 항목 | 규칙 |
|---|---|
| 호출 위치 | 외부 API는 **서버만** 부른다. 브라우저는 59·60만 부른다 |
| 인증키 | 환경변수 `CHAGOK_JUSO_API_KEY`(59)·`CHAGOK_NTS_SERVICE_KEY`(60). 기본값은 빈 값이라 키가 없어도 기동한다. 커밋·프론트 번들·응답·오류 문구·로그에 넣지 않는다 |
| 키 없음·장애 | 외부 호출 없이(키 없음) 또는 실패·시간 초과·응답 해석 불가·응답 1MB 초과·2xx 아님(3xx는 따라가지 않음) 뒤 **200 `status: "UNAVAILABLE"`**. 새 ErrorCode는 없다. 화면은 자유 입력을 그대로 쓰고, 확인하지 못한 것을 확인된 것처럼 보이지 않는다 |
| 시간·재시도 | 연결 2초·응답 3초 제한. 서버 자동 재시도 없음(화면도 POL-125대로 사람이 다시 누를 때만) |
| 로그·저장 | API 이름·결과 상태·걸린 시간만 남긴다(키가 붙은 URL·검색어·사업자등록번호는 남기지 않음). 외부 응답을 DB에 저장하지 않는다(스키마 변경 없음) |
| 권한 | 서비스 관리자만(`/api/admin/**`). 사장·정비사 403 `FORBIDDEN`(X18), 토큰 없음 401 |

**59 GET `/api/admin/address-search?keyword=&page=`**

| 쿼리 | 타입 | 규칙 |
|---|---|---|
| keyword | string | 필수. 앞뒤 공백을 뺀 2~80자. 없거나 짧으면 400 `INVALID_INPUT`(field `keyword`, 「2자 이상 입력해 주세요.」), 길면 「80자 이하로 입력해 주세요.」. 외부 API가 검색어 자체를 거부하면(특수문자 등) 400(field `keyword`, 「검색어를 바꿔 입력해 주세요.」) |
| page | number | 0부터, 기본 0. 음수면 400(field `page`, 「0 이상이어야 합니다.」), 정수가 아니면 「형식이 올바르지 않습니다.」. 한 쪽 10건 고정 |

```json
{ "success": true, "data": { "status": "OK", "items": [
  { "roadAddress": "서울특별시 중구 세종대로 110", "jibunAddress": "서울특별시 중구 태평로1가 31", "zipCode": "04524" } ],
  "page": 0, "size": 10, "totalElements": 1, "totalPages": 1 }, "error": null }
```

- `status`: `OK`(0건 포함) · `UNAVAILABLE`(`items` 빈 배열, 건수 0). `items[]`의 세 값은 문자열이고 null이 아니다(외부 응답에 없으면 빈 문자열, 도로명주소가 비면 `UNAVAILABLE`)
- 화면: 고르면 도로명주소가 「정비소 주소」 칸에 들어가고, 사람이 화면 전용 「상세주소」 칸에 동·층·호수를 쓴다. 저장할 때 화면이 「주소 + 공백 + 상세주소」로 합쳐 32·54의 `shopAddress` 한 칸으로 보낸다(요청 모양·32·54 검증 그대로, 09 S-10, chagok-frontend#187). 칸은 직접 입력도 된다

**60 POST `/api/admin/business-status`**

요청 `{ "brn": "123-45-67890" }` — 앞뒤 공백을 빼고 하이픈을 뺀 숫자 10자리(32·54와 같은 규칙·문구: 없음·공백 「필수 입력입니다.」, 형식 「사업자등록번호는 숫자 10자리로 입력해 주세요.」). 번호가 URL·접근 로그에 남지 않게 POST로 받는다.

```json
{ "success": true, "data": { "brn": "1234567890", "status": "ACTIVE", "closedDate": null, "checkedAt": "2026-12-03T10:15:00" }, "error": null }
```

| status | 뜻 |
|---|---|
| `ACTIVE` | 계속사업자 |
| `SUSPENDED` | 휴업자 |
| `CLOSED` | 폐업자. `closedDate`(date)가 있으면 함께 |
| `NOT_REGISTERED` | 국세청에 등록되지 않은 번호 |
| `UNAVAILABLE` | 키 없음·장애·시간 초과·응답 해석 불가 — 성공처럼 보이지 않는다 |
| `DEMO_EXCEPTION` | `demo` 프로필 화이트리스트의 시연용 가짜 번호(외부 호출 안 함). 기본·`prod` 프로필에서는 동작하지 않고, `prod`에 화이트리스트가 있으면 기동 실패 |

- `brn`은 정규화한 숫자 10자리, `checkedAt`은 서버가 확인한 서울 시각(0.1 일시 형식). 과세유형·대표자 등 다른 값은 싣지 않는다
- **참고 표시만**: 상태 결과(휴업·폐업 등)와 관계없이 32·54 저장을 막지 않는다(판단은 서비스 관리자). 결과를 저장하지 않는다. 다른 정비소와 같은 번호인지는 이 조회가 아니라 32·54 저장 때 서버가 409로 막는다(D-104)
- (P2-E1) 사장의 68은 사업자등록번호를 바꿀 때 같은 서비스로 조회하고, 휴업·폐업·미등록이면 저장을 막는다(8.14 68). 59도 사장 경로 73으로 같은 서비스를 쓴다

### 8.12 61 GET `/api/vehicle-models` — 우리 정비소 등록 차종 (P1-보완 02-2 A, F-CUS-02·03·06, 사장·정비사)

차종 칸(06 `vehicle.model`·08·23)의 추천 목록 재료다(계약 chagok-docs#317 issuecomment-7364602686, PM 조건 issuecomment-7363945813). 쿼리·본문 없음, 토큰의 정비소만(X8·X22). DB 변경·인덱스 추가는 없다. 공공데이터 차종 추천은 프론트 정적 자료라 API가 없다.

| 항목 | 규칙 |
|---|---|
| 대상 차량 | 그 정비소 차량 중 고객이 익명화(D-56)되지 않은 것. 비활성 고객·비활성 차량은 포함. `model`이 비었거나 공백만이면 제외 |
| 묶기 | DB 콜레이션이 같다고 보는 차종은 한 묶음(예: `K5`·`k5`). 표시 `model` = 그 묶음에서 가장 최근에 등록한 차량(`created_at`)의 값, 같으면 글자(바이너리) 오름차순. 앞뒤 공백은 비교·표시에서 뺀다 |
| 응답 `items[]` | `{ model, vehicleCount, lastRegisteredAt }` 이 세 키만 — `vehicleCount` = 묶음의 차량 수, `lastRegisteredAt` = 묶음의 가장 최근 `created_at`(0.1 일시 형식) |
| 정렬·상한 | `lastRegisteredAt` 내림차순 → 같으면 `model` 바이너리 오름차순. **최대 300개**. `totalModels` = 전체 묶음 수(0행이면 0) |
| 로그 | 차종 목록·대수를 남기지 않는다 |

```json
{ "success": true, "data": { "items": [
  { "model": "쏘렌토", "vehicleCount": 3, "lastRegisteredAt": "2026-12-02T15:20:00" },
  { "model": "K5", "vehicleCount": 2, "lastRegisteredAt": "2026-11-28T09:10:00" } ],
  "totalModels": 2 }, "error": null }
```

- 형식 오류는 없다. 에러: `FORBIDDEN`(서비스 관리자, X16), (공통) `AUTH_REQUIRED`. 계정 상태 규칙(0.6, X19~X21)은 다른 정비소 API와 같다

### 8.13 75~84 부품 재고 — 부품·입출고·이동 이력(75~82)과 정비 사용(12 `parts`·83·84) (P2-E4, 조회 사장·정비사 / 쓰기 사장 / 정비 사용 사장·정비사)

P2 확장 E4(D-101 ①, PM 승인 chagok-docs#315 issuecomment-7371973194·정정 7372049685). 계약은 chagok-docs#335 issuecomment-7396500191(확정값 1~7)과 빈칸 확정 issuecomment-7397530498(8~18)이고, 구현 chagok-backend#247(chagok-backend#235)과 대조해 옮겼다. 04에 기능 ID가 없어 「P2-E4」로 적는다. 표는 07 4.5, 화면(S-14 재고관리)은 09 문서 PR에서 정한다.

- **정비소 내부 재고관리만**: 금액·원가 필드가 없다(매입 단가·재고 자산금액·금액 회전율, D-98·D-101 ②). 외부 공급업체 주문·결제·자동 발주·자동 재고 조정도 없다 — 현재고는 사람이 남긴 등록(77)·입출고(81)와 정비 사용(12·84)으로만 바뀌고, 바뀔 때마다 이동 이력(`Movement`) 한 줄이 남는다.
- **권한**: 75·76·82는 사장·정비사, 77~81은 사장만 — 정비사는 403 `FORBIDDEN`(`SecurityConfig` 한 곳). 서비스 관리자는 모두 403 `FORBIDDEN`(X16). 정비소는 토큰의 `shopId`만 쓰고 요청 본문의 `shopId`는 읽지 않는다(X8).
- **삭제 API는 없다.** 쓰지 않는 부품은 사용 안 함(79)으로 둔다.
- 정비 사용(12의 `parts`·83·84, `MAINTENANCE_OUT`·`MAINTENANCE_CORRECTION`)은 이 절의 「정비 사용 부품 공통 모양」 아래에 정했다. 75~82의 `Part`·`Movement`는 그대로 쓴다.

**`Part`** (75·76·77~81 응답)

| 필드 | 타입 | 설명 |
|---|---|---|
| partId | number | |
| partNo | string | 품번(앞뒤 공백을 지운 값) |
| name | string | 부품 이름 |
| category | string | 부품 분류(0.4) |
| manufacturer, spec, location, supplierName | string/null | 제조사·규격·보관 위치·공급업체. 값이 없으면 `null` |
| unit | string | `EA`·`L`(0.4) |
| currentQuantity, safetyQuantity | number | 현재고·안전재고. **JSON 숫자**(`12`, `3.5`. 문자열 `"12.00"`이 아니고 끝의 0을 붙이지 않음, 계약 확정값 7) |
| stockStatus | string | `OUT`·`LOW`·`OK`(0.4). **서버가 판정**하고 화면은 계산하지 않는다 |
| lastInAt | string(datetime)/null | 마지막 입고 시각(0.1 일시). 구매 입고·반품 입고(81) 때만 바뀐다. 최초 재고가 0보다 크면 등록 시각, 0이면 `null`. 실사 조정으로 늘어도 바뀌지 않는다 |
| lastUsedAt | string(datetime)/null | 마지막 정비 사용 시각. 12·84의 `STOCK` 사용으로 재고가 **줄 때만** 바뀐다(되돌림은 그대로). 정비 사용이 없으면 `null` |
| active | boolean | `false` = 사용 안 함(79) |
| version | number | 78~81 요청에 그대로 보낸다. **사람이 바꾸는 것(78~81)에만 1씩 오른다**(계약 확정값 4. 12·84의 정비 차감·보정은 올리지 않는다) |

**`Movement`** (81·82 응답)

| 필드 | 타입 | 설명 |
|---|---|---|
| movementId | number | |
| type | string | 재고 이동 유형(0.4) |
| delta | number | 증감 = `afterQuantity` − `beforeQuantity`. 줄면 음수, 현재고와 같은 실사 조정은 0 |
| beforeQuantity, afterQuantity | number | 바뀌기 전·뒤 현재고 |
| staffName | string | 기록한 계정 이름(비활성 정비사 포함) |
| vehicleId, plateNumber, visitKey | number/string/null | 정비 사용(12·84)이 만든 이동에서만 채운다. 75~82에서 사람이 만든 이동은 모두 `null` |
| memo | string/null | |
| createdAt | string(datetime) | 기록 시각(0.1 일시) |

**수량 규칙** (77 `initialQuantity`·`safetyQuantity`, 78 `safetyQuantity`, 81 `quantity`, 12·84 `parts[].quantity`): JSON 숫자, 0 ~ 99,999.99(문자열 `"12"`로 보낸 경우의 처리는 정하지 않는다 — 받아질 수 있다. 엄격히 막으려면 18·22 등 전역 JSON 설정이 걸린 별도 이슈로, chagok-docs#352 ❓6). 단위가 `EA`면 정수만(어기면 「0 이상의 정수로 입력해 주세요.」), `L`이면 소수 둘째 자리까지(「0 이상, 소수 둘째 자리까지 입력해 주세요.」). 음수도 같은 문구, 99,999.99를 넘으면 「99,999.99 이하로 입력해 주세요.」, 빠지면 「필수 입력입니다.」. 단위를 아직 모를 때(77의 `unit`이 잘못됐거나, 78·81의 `partId`가 없거나 다른 정비소 것)는 단위와 무관한 검사만 하고 404를 먼저 드러내지 않는다(0.1 형식 → 소유).

**글자 칸 규칙**: 앞뒤 공백을 지운 뒤 길이를 잰다. 넘으면 「{n}자 이하로 입력해 주세요.」, 필수 칸이 비면 「필수 입력입니다.」. 선택 칸은 비우면(빈 값·공백만) `null`로 저장한다. 칸 오류는 모아서 한 번에 400 `INVALID_INPUT` + `fieldErrors`로 돌려준다.

| 칸 | 필수 | 규칙 |
|---|---|---|
| partNo | ○ | 1~40자. 정비소 안에서 **대소문자 무시** 중복이면 409 `CONFLICT`(동시에 같은 품번이 들어와 DB 유일 제약에 걸려도 409 `CONFLICT`) |
| name | ○ | 1~50자 |
| category | ○ | 0.4 부품 분류 중 하나(글자 그대로, 대소문자 구분). 없거나 목록 밖이면 「분류를 골라 주세요.」 |
| manufacturer, location, supplierName | | 0~50자 |
| spec | | 0~100자 |
| unit | ○(77만) | `EA`·`L`. 없거나 목록 밖이면 「단위를 골라 주세요.」. 만든 뒤 바꿀 수 없다 |
| memo (81) | | 0~200자 |

#### 75 GET `/api/parts?q=&category=&stock=&active=&page=&size=` — 부품 목록 (사장·정비사)

| 요청 쿼리 | 설명 |
|---|---|
| q | 품번·이름·제조사 부분 일치, 대소문자 무시(`%`·`_`도 글자 그대로 찾음). 앞뒤 공백을 지운 뒤 **비면(생략·빈 값·공백만) 거르지 않는다.** 지운 뒤 51자 이상이면 400 `INVALID_INPUT` `field: q` 「50자 이하로 입력해 주세요.」(D-84와 같은 상한) |
| category | 부품 분류 하나(0.4). 생략·빈 값이면 전체. 목록 밖 값은 400 `field: category` 「분류를 골라 주세요.」 |
| stock | `OUT`·`LOW`·`OK` 하나(0.4 재고 상태와 같은 경계). 생략·빈 값이면 전체. 목록 밖 값은 400 `field: stock` 「재고 상태를 골라 주세요.」 |
| active | 기본 `true` = 쓰는 부품만. `false` = 사용 안 함 부품만(둘을 섞어 보는 값은 없다). 불리언으로 읽을 수 없는 값은 400 |
| page, size | 쪽 나누기(0.1). **P2-E5 공통 목록 규약(0.1 「목록 검색·정렬·마지막 쪽」)은 1단계에서 따르지 않는다**: 마지막 쪽보다 큰 쪽은 빈 `items`이고 응답 `page`는 요청 값 그대로, `sort`·`totalAll`은 없다(chagok-docs#335 issuecomment-7397530498) |

- 정렬: 이름 오름차순 → `partId` 오름차순(고정).
- 응답: 0.2 목록 모양 `{ items: [Part], page, size, totalElements, totalPages }`.

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "partId": 5,
        "partNo": "EO-5W30",
        "name": "엔진오일 5W-30",
        "category": "OIL",
        "manufacturer": null,
        "spec": "합성유 4L 기준",
        "unit": "L",
        "currentQuantity": 12.5,
        "safetyQuantity": 5,
        "stockStatus": "OK",
        "location": "창고 A-1",
        "supplierName": null,
        "lastInAt": "2026-11-24T10:00:00",
        "lastUsedAt": null,
        "active": true,
        "version": 0
      },
      {
        "partId": 6,
        "partNo": "OF-2",
        "name": "오일필터",
        "category": "FILTER",
        "manufacturer": null,
        "spec": null,
        "unit": "EA",
        "currentQuantity": 2,
        "safetyQuantity": 2,
        "stockStatus": "LOW",
        "location": null,
        "supplierName": null,
        "lastInAt": "2026-11-24T10:05:00",
        "lastUsedAt": null,
        "active": true,
        "version": 1
      }
    ],
    "page": 0,
    "size": 20,
    "totalElements": 2,
    "totalPages": 1
  },
  "error": null
}
```

예시 값은 모양을 보이는 가상 값이다.

- 에러: `INVALID_INPUT`(`q` 51자 이상, 목록 밖 `category`·`stock`, `active` 형식, 쪽 나누기 값 0.1), `FORBIDDEN`(서비스 관리자, X16). 다른 정비소 부품은 섞이지 않는다(같은 품번이 두 정비소에 있어도, X7)

#### 76 GET `/api/parts/{partId}` — 부품 상세 (사장·정비사)

- 응답: `Part`(75 `items[]` 한 건과 같은 모양). 사용 안 함 부품도 본다.
- 에러: `NOT_FOUND`(없음·다른 정비소 부품, X15), `INVALID_INPUT`(경로 형식), `FORBIDDEN`(서비스 관리자)

#### 77 POST `/api/parts` — 부품 등록 (사장)

| 요청 | 타입 | 필수 | 설명 |
|---|---|---|---|
| partNo, name, category | string | ○ | 위 글자 칸 규칙 |
| manufacturer, spec, location, supplierName | string | | 〃 |
| unit | string | ○ | `EA`·`L`. 바꿀 수 없다 |
| initialQuantity | number | ○ | 최초 재고(수량 규칙) |
| safetyQuantity | number | ○ | 안전재고(수량 규칙). 0이면 「부족」 판정이 없다 |

- 저장: 부품과 함께 **`INITIAL` 이동 한 줄**(0 → 최초 재고, 기록한 계정 = 토큰의 계정)을 남긴다. 최초 재고가 0이어도 남긴다(이력의 시작). `lastInAt`은 최초 재고가 0보다 크면 등록 시각, 0이면 `null`. 응답 `Part`의 `version`은 0.
- 확인 순서: 형식 400 → 품번 중복 409 `CONFLICT` → 저장.

```json
{
  "partNo": "  EO-5W30  ",
  "name": "엔진오일 5W-30",
  "category": "OIL",
  "spec": "합성유 4L 기준",
  "unit": "L",
  "initialQuantity": 12.5,
  "safetyQuantity": 5,
  "location": "창고 A-1"
}
```

응답 `data`는 75 예시의 `partId: 5` 항목과 같은 모양이다(`partNo`는 공백을 지운 `"EO-5W30"`).

- 에러: `INVALID_INPUT`, `CONFLICT`(품번 중복), `FORBIDDEN`(정비사·서비스 관리자)

#### 78 PATCH `/api/parts/{partId}` — 부품 정보 수정 (사장)

- 요청: 77의 칸 중 `unit`·`initialQuantity`를 뺀 것(`partNo`·`name`·`category`·`manufacturer`·`spec`·`safetyQuantity`·`location`·`supplierName`) 중 **보낸 것만** 바꾼다 + `version`(number, 필수).
- 보내지 않거나 `null`이면 그대로. 선택 칸(`manufacturer`·`spec`·`location`·`supplierName`)의 `""`(공백만 포함)는 **비움**(`null` 저장) — 19 `purpose.memo`·37·40과 같은 PATCH 관례(빈칸 확정 8). 필수 칸(`partNo`·`name`)의 `""`는 400 「필수 입력입니다.」.
- `unit`·`initialQuantity`가 본문에 값으로 오면 400 `INVALID_INPUT` + 그 칸 「바꿀 수 없는 칸입니다.」(조용히 무시하지 않음, 빈칸 확정 11). 현재고는 이 API로 바꾸지 않는다(입출고는 81).
- 사용 안 함 부품도 고칠 수 있다(빈칸 확정 17).
- `version`이 빠지면 400 `field: version` 「필수 입력입니다.」, 숫자가 아니면 본문을 읽을 수 없는 400(`fieldErrors` 빈 배열, 0.2 — 18·22와 같음).
- 바꿀 칸이 하나도 없으면(`version`만 보냄) 400 `INVALID_INPUT` + `fieldErrors: [{ "field": "body", "reason": "바꿀 값을 하나 이상 보내야 합니다." }]` — 27과 같은 문구, 19 R14와 같은 취지. 보낸 값이 모두 지금과 같으면 200이고 저장할 것이 없어 `version`은 오르지 않는다(chagok-docs#352 ❓1 결정).
- 확인 순서: 형식 400(빈 수정 포함) → 404 → `version` 다름 409 `CONCURRENT_MODIFICATION` → 품번 중복 409 `CONFLICT` → 저장. 바뀌면 `version` 1 증가.
- 응답: `Part`.

```json
{ "location": "창고 B-2", "supplierName": "", "safetyQuantity": 8, "version": 0 }
```

- 에러: `INVALID_INPUT`, `NOT_FOUND`(X15), `CONCURRENT_MODIFICATION`, `CONFLICT`, `FORBIDDEN`(정비사·서비스 관리자)

#### 79·80 POST `/api/parts/{partId}/deactivate`·`/activate` — 사용 안 함·다시 쓰기 (사장)

- 요청 `{ "version": 0 }`(필수, 78과 같은 400 규칙). 응답 `Part`(`active` 바뀜, `version` 1 증가).
- 이미 그 상태면 409 `INVALID_STATUS_TRANSITION`(43~47·50 선례, 빈칸 확정 9).
- 확인 순서: 형식 400 → 404 → 409 `CONCURRENT_MODIFICATION` → 409 `INVALID_STATUS_TRANSITION`.
- 사용 안 함 부품: 75 기본 목록에서 빠지고(`active=false`로 본다) 76·78·82는 그대로 된다. 81은 **줄이는 쪽만**(폐기·공급업체 반품·실사 조정) 되고 구매 입고·반품 입고는 409 `INVALID_STATUS_TRANSITION` — 다시 들이려면 80 뒤에(계약 확정값 5). 남은 이력은 그대로 둔다.
- 에러: `INVALID_INPUT`, `NOT_FOUND`(X15), `CONCURRENT_MODIFICATION`, `INVALID_STATUS_TRANSITION`, `FORBIDDEN`(정비사·서비스 관리자)

#### 81 POST `/api/parts/{partId}/movements` — 입출고·실사 조정 (사장)

| 요청 | 타입 | 필수 | 설명 |
|---|---|---|---|
| type | string | ○ | `PURCHASE_IN`·`RETURN_IN`(늘림) · `DISPOSE`·`SUPPLIER_RETURN`(줄임) · `STOCKTAKE`(센 수량으로 맞춤). 없거나 그 밖의 값(`INITIAL`·`MAINTENANCE_*` 포함)이면 400 `field: type` 「입출고 유형을 골라 주세요.」 |
| quantity | number | ○ | 늘림·줄임은 **증감의 크기**(0보다 큰 값, 0이면 「0보다 큰 수량을 입력해 주세요.」). `STOCKTAKE`는 **센 수량**(0 이상)이고 차이는 서버가 계산한다. 부호는 `type`이 정한다. 수량 규칙(그 부품의 단위) |
| memo | string | | 0~200자 |
| version | number | ○ | 그 부품의 `version`(78과 같은 400 규칙) |

- 서버는 **부품 행을 잠그고(행 잠금) 현재고를 바꾼다.** 동시에 두 출고가 와도 현재고가 음수가 되지 않고, 같은 `version`으로 온 두 번째 요청은 409 `CONCURRENT_MODIFICATION`이다.
- 확인 순서: 형식 400(다른 정비소 `partId`여도 형식이 먼저) → 404 → 409 `CONCURRENT_MODIFICATION` → 409 `INVALID_STATUS_TRANSITION`(사용 안 함 부품에 구매 입고·반품 입고) → 409 `INSUFFICIENT_STOCK`(현재고가 0 아래가 됨) → 400 `INVALID_INPUT` `field: quantity` 「현재고와 합쳐 99,999.99를 넘을 수 없습니다.」(입고 뒤 상한 초과) → 저장. 마지막 두 가지는 현재고를 알아야 판정할 수 있어 **0.1 「형식 → 소유 → 상태」 순서의 예외**로 상태 확인 뒤에 본다(계약 확정값 6).
- **재고 부족**: 409 `INSUFFICIENT_STOCK` + `details { partId, available }`(`available` = 지금 현재고, 수량 규칙의 숫자). 음수 재고는 허용하지 않는다(계약 확정값 1).
- 실사 조정이 현재고와 같아도 **증감 0 이동 한 줄을 남기고 `version`을 올린다**(실사 확인 기록, 빈칸 확정 14). 그래서 같은 요청을 다시 보내면 409 `CONCURRENT_MODIFICATION`이다.
- 성공하면 `version` 1 증가, 구매 입고·반품 입고는 `lastInAt`을 그 시각으로 바꾼다. 실패하면 현재고·이력·`version`은 그대로다.
- 응답: `{ part: Part, movement: Movement }` — 바뀐 부품과 남긴 이동 한 줄.

```json
{ "type": "PURCHASE_IN", "quantity": 20, "memo": "11월 정기 입고", "version": 1 }
```

```json
{
  "success": true,
  "data": {
    "part": {
      "partId": 5, "partNo": "EO-5W30", "name": "엔진오일 5W-30", "category": "OIL",
      "manufacturer": null, "spec": "합성유 4L 기준", "unit": "L",
      "currentQuantity": 32.5, "safetyQuantity": 8, "stockStatus": "OK",
      "location": "창고 B-2", "supplierName": null,
      "lastInAt": "2026-11-24T11:00:00", "lastUsedAt": null, "active": true, "version": 2
    },
    "movement": {
      "movementId": 12, "type": "PURCHASE_IN", "delta": 20,
      "beforeQuantity": 12.5, "afterQuantity": 32.5, "staffName": "박사장",
      "vehicleId": null, "plateNumber": null, "visitKey": null,
      "memo": "11월 정기 입고", "createdAt": "2026-11-24T11:00:00"
    }
  },
  "error": null
}
```

재고 부족 (현재고 2인 부품 6에 `{ "type": "DISPOSE", "quantity": 3, "version": 1 }`):

```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "INSUFFICIENT_STOCK",
    "message": "재고가 부족합니다. 현재고를 확인해 주세요.",
    "fieldErrors": [],
    "details": { "partId": 6, "available": 2 }
  }
}
```

- 에러: `INVALID_INPUT`, `NOT_FOUND`(X15), `CONCURRENT_MODIFICATION`, `INVALID_STATUS_TRANSITION`, `INSUFFICIENT_STOCK`, `FORBIDDEN`(정비사·서비스 관리자)

#### 82 GET `/api/parts/{partId}/movements?from=&to=&page=&size=` — 재고 이동 이력 (사장·정비사)

| 요청 쿼리 | 설명 |
|---|---|
| from, to | 날짜(0.1, `YYYY-MM-DD`). 이동을 **기록한 날짜**(`createdAt`) 기준, 양 끝 포함. 생략하면 그쪽 끝은 제한 없음. 형식이 틀리면 400, 1000-01-01 ~ 9999-12-30 밖이면 400 그 필드 「날짜를 확인해 주세요.」(0.1 기간 쿼리 날짜), `from > to`면 400 `field: from` 「시작일은 종료일보다 늦을 수 없습니다.」. 기간 상한은 없다(빈칸 확정 13) |
| page, size | 쪽 나누기(0.1). 75와 같이 E5 공통 목록 규약은 따르지 않는다 |

- 정렬: 최신순(`createdAt` 내림차순) → `movementId` 내림차순(고정). 사용 안 함 부품의 이력도 본다.
- 확인 순서: 형식 400 → 404.
- 응답: `{ items: [Movement], page, size, totalElements, totalPages }`.

```json
{
  "success": true,
  "data": {
    "items": [
      { "movementId": 12, "type": "PURCHASE_IN", "delta": 20, "beforeQuantity": 12.5, "afterQuantity": 32.5,
        "staffName": "박사장", "vehicleId": null, "plateNumber": null, "visitKey": null,
        "memo": "11월 정기 입고", "createdAt": "2026-11-24T11:00:00" },
      { "movementId": 9, "type": "INITIAL", "delta": 12.5, "beforeQuantity": 0, "afterQuantity": 12.5,
        "staffName": "박사장", "vehicleId": null, "plateNumber": null, "visitKey": null,
        "memo": null, "createdAt": "2026-11-24T10:00:00" }
    ],
    "page": 0,
    "size": 20,
    "totalElements": 2,
    "totalPages": 1
  },
  "error": null
}
```

- 에러: `INVALID_INPUT`(날짜·쪽 나누기 값), `NOT_FOUND`(X15), `FORBIDDEN`(서비스 관리자)

#### 정비 사용 부품 공통 모양 (P2-E4 정비 사용 — 12 `parts[]`·83·84)

정비 사용은 계약 chagok-docs#335 issuecomment-7396500191(확정)과 구현 chagok-backend#255·chagok-frontend#247을 대조해 옮겼다. **방문 하나에 쓴 부품**을 `maintenance_part_usage`(07 4.5)에 두고, 재고를 줄이는 쪽(`STOCK`)은 `stock_movement` 한 줄을 함께 남긴다.

**`UsageInput`** `{ partId, quantity, source }` · **`Usage`** = `UsageInput` + `{ partNo, name, unit }`

| 필드 | 타입 | 필수 | 설명 |
|---|---|---|---|
| partId | number | ○ | 그 정비소의 부품. 없거나 다른 정비소 것이면 404(X15) |
| quantity | number | ○ | 수량 규칙(위). **0보다 큼**, 0 ~ 99,999.99, 단위 `EA`는 정수·`L`은 소수 둘째 자리까지. JSON 숫자. 오류 문구: 0이면 「0보다 큰 수량을 입력해 주세요.」, `EA` 정수가 아니면 「0 이상의 정수로 입력해 주세요.」, `L`이 소수 셋째 자리 이상이거나 음수면 「0 이상, 소수 둘째 자리까지 입력해 주세요.」, 상한 초과 「99,999.99 이하로 입력해 주세요.」, 빠지면 「필수 입력입니다.」(`EA` 정수 검사는 부품을 읽은 뒤라 404 다음이다) |
| source | string | ○ | 0.4 `source` 중 하나. 없거나 목록 밖이면 400 `parts[i].source` 「출처를 골라 주세요.」 |

- 한 방문에서 같은 `partId`는 한 줄이다(07 `uk_maintenance_part_usage_shop_id_visit_key_part_id`). 중복이면 400 `parts[i].partId` 「같은 부품을 두 번 넣을 수 없습니다.」 `parts`는 **0~20개**(D-84)이고 넘으면 400 `parts` 「20개 이하로 넣어 주세요.」
- **`STOCK`만 현재고를 줄인다.** `EXTERNAL`·`CUSTOMER`는 사용 기록만 남기고 재고·이동을 건드리지 않는다. 12는 `MAINTENANCE_OUT`, 84는 지금 목록과의 차이를 `MAINTENANCE_CORRECTION`(± 부호)으로 이동 한 줄씩 남기며, `vehicleId`·`visitKey`를 채운다. `lastUsedAt`은 `STOCK`으로 재고가 **줄 때만** 갱신하고 되돌림은 바꾸지 않는다. 정비 차감·보정은 `Part.version`을 올리지 않는다(행 잠금으로 순서를 지킨다, 계약 확정값 4).
- **부품 행은 `partId` 오름차순으로 잠근다**(새 목록과 지금 목록의 부품을 합쳐서). 여러 부품이 부족해도 **`partId` 오름차순으로 처음 부족한 부품 하나**만 409 `INSUFFICIENT_STOCK`(`details { partId, available }`)으로 알린다.
- **사용 안 함 부품**: 새 줄이거나 수량·출처가 바뀐 줄이면 400 `parts[i].partId` 「사용 안 함 부품은 새로 쓸 수 없습니다.」 이미 남은 줄을 그대로 두거나 지우는 것은 된다(`source`와 관계없이 같다).
- 되돌려 현재고가 99,999.99를 넘게 되면 400 `parts` 「현재고와 합쳐 99,999.99를 넘을 수 없습니다.」(칸 이름은 줄 번호 없는 `parts` — 현행, 칸 이름을 `parts[i].quantity`로 바꿀지는 후속 결정).
- 실패하면 사용 목록·재고·이동 이력이 모두 그대로다.

#### 12 POST `/api/vehicles/{vehicleId}/visits` — `parts[]` 추가 (사장·정비사, P2-E4)

요청에 `parts`(선택, `UsageInput` 0~20개)를 더한다. **응답은 지금 그대로**(`{ vehicleId, visitKey, savedCount }`)이고 사용 부품 개수 같은 필드는 없다.

- 정비 기록 저장과 **같은 트랜잭션**에서 `STOCK` 수량만큼 `MAINTENANCE_OUT`을 남기고 현재고를 줄인다. 하나라도 실패하면 전체를 저장하지 않는다(부분 저장 없음).
- 에러: 12의 기존 에러에 더해 `INVALID_INPUT`(`parts[i].partId`·`quantity`·`source`, 20개 초과, 같은 부품 중복, 사용 안 함 부품), `NOT_FOUND`(없는 부품·다른 정비소 부품, X15), `INSUFFICIENT_STOCK`(409).
- `parts`의 출처·수량·중복 형식 오류는 기록 저장 뒤에 보고 롤백한다(현행). 그래서 `itemId`(X11)·`mechanicId`(X13) 오류와 함께 있으면 후자가 먼저 나온다. 84는 형식 400을 소유 404·권한 403보다 먼저 본다(후속에서 12를 같게 맞출지 정한다).
- 요청마다 서버가 `visitKey`를 새로 만들어 **비멱등**이다. 응답을 받지 못하고 다시 보내면 `STOCK` 사용이 한 번 더 차감될 수 있다(화면은 방문 이력에서 저장 여부를 확인하게 안내한다).

요청 예시(엔진오일 4.5L를 정비소 재고로, 오일필터 1개를 외부 구매로):

```json
{
  "visitDate": "2026-11-24",
  "mileage": 55000,
  "records": [
    { "itemId": 1, "type": "REPLACE", "memo": null }
  ],
  "parts": [
    { "partId": 5, "quantity": 4.5, "source": "STOCK" },
    { "partId": 6, "quantity": 1, "source": "EXTERNAL" }
  ]
}
```

#### 83 GET `/api/vehicles/{vehicleId}/visits/{visitKey}/parts` — 방문 사용 부품 (사장·정비사)

- 확인 순서: `visitKey` 형식 400(`field: visitKey` 「방문 식별자 형식이 올바르지 않습니다.」) → 차량 소유 404(X2) → 그 차량에 그 방문이 없으면 404(같은 정비소 다른 차량의 방문 포함).
- 응답 `data`: `{ visitKey, parts: [Usage] }`, `partId` 오름차순. 사용 부품이 없으면 `parts: []`. 수량은 JSON 숫자.
- 에러: `INVALID_INPUT`(`visitKey`·경로 형식), `NOT_FOUND`(X2·X14), `FORBIDDEN`(서비스 관리자, X16)

```json
{
  "success": true,
  "data": {
    "visitKey": "3f1c2b9e-0000-4000-8000-000000000012",
    "parts": [
      { "partId": 5, "partNo": "EO-5W30", "name": "엔진오일 5W-30", "unit": "L", "quantity": 4.5, "source": "STOCK" },
      { "partId": 6, "partNo": "OF-2", "name": "오일필터", "unit": "EA", "quantity": 1, "source": "EXTERNAL" }
    ]
  },
  "error": null
}
```

#### 84 PUT `/api/vehicles/{vehicleId}/visits/{visitKey}/parts` — 방문 사용 부품 교체 (사장·정비사)

요청 `{ "parts": [UsageInput] }` = 그 방문의 사용 부품 **전체**(바뀐 뒤 목록). `parts`를 빼면 400, 빈 배열이면 모두 지운다(`STOCK` 분은 재고로 돌아온다).

- 서버가 지금 목록과 비교해 `STOCK` 수량 **차이만** `MAINTENANCE_CORRECTION`으로 남긴다(더 쓰면 −, 줄거나 사라지면 +, 같으면 이동 없음). 같은 요청을 다시 보내면 차이가 0이라 이동이 생기지 않는다(멱등).
- **권한**: 사장은 모두. 정비사는 그 방문의 기록 중 하나라도 본인 담당이고 방문일 기준 3일 이내일 때만(37과 같은 규칙, 403 `FORBIDDEN`·`EDIT_PERIOD_EXPIRED`). 서비스 관리자 403(X16).
- **확인 순서**: 형식 400(`visitKey`, `parts[i]`의 출처·수량·중복, 20개) → 차량 소유 404 + 익명화 고객 차량 409 `INVALID_STATUS_TRANSITION`(K22와 같음) → 방문 404 → 권한 403 → 부품 소유 404(X15) → 400 `parts[i].quantity`(`EA` 정수) → 400 `parts[i].partId`(사용 안 함 부품의 새 줄) → 409 `INSUFFICIENT_STOCK` 또는 400 `parts`(되돌려 상한 초과): 두 가지는 `partId` 오름차순으로 처음 어긋난 부품 하나로 판정한다.
- 응답: 83과 같은 모양.
- 에러: `INVALID_INPUT`, `NOT_FOUND`(X2·X14·X15), `FORBIDDEN`·`EDIT_PERIOD_EXPIRED`, `INVALID_STATUS_TRANSITION`(익명화 고객 차량), `INSUFFICIENT_STOCK`(409)
- 같은 방문의 84 두 건은 방문 기록 행의 잠금으로 순서를 맞춘다. 정비 기록 삭제 API가 없어 사용 부품의 보정은 84 하나로만 한다.

요청 예시(오일필터 3개를 정비소 재고로 바꾸고 엔진오일 수량을 줄임):

```json
{
  "parts": [
    { "partId": 5, "quantity": 4, "source": "STOCK" },
    { "partId": 6, "quantity": 3, "source": "STOCK" }
  ]
}
```

재고 부족 (오일필터 현재고 2일 때 위 요청. 첫 부족 부품 하나만 알린다):

```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "INSUFFICIENT_STOCK",
    "message": "재고가 부족합니다. 현재고를 확인해 주세요.",
    "fieldErrors": [],
    "details": { "partId": 6, "available": 2 }
  }
}
```

### 8.14 67~73 사업장정보·운영시간·임시 휴무 (P2-E1, 조회 사장·정비사 / 쓰기 사장)

P2 확장 E1(D-101 ③④⑤, PM 승인 chagok-docs#315 정정 issuecomment-7372049685). 계약은 chagok-docs#335 issuecomment-7382745373(E1 계약 확정)·issuecomment-7396755488(제안 기본값)·issuecomment-7399583991(❓1·❓2 정리)과 그 뒤 사용자 결정(2026-12-04, chagok-docs#335 issuecomment-7403963857: 67 `today.closedType`, 70·71 걸린 예약 범위, 변경 이력의 대표자 연락처·사업자등록번호 가림, 16·19 판정 위치)이고, 구현 chagok-backend#249(67~73·03)·#250(0.6 5번)·#252(16·19)와 대조해 옮겼다. 04에 기능 ID가 없어 「P2-E1」로 적는다. 표는 07 4.6, 화면은 09 문서 PR에서 정한다.

- **권한**: 67·69는 사장·정비사, 68·70~73은 사장만 — 정비사는 403 `FORBIDDEN`(`SecurityConfig` 한 곳). 서비스 관리자는 모두 403 `FORBIDDEN`(X16). 정비소는 토큰의 `shopId`만 쓰고 경로·본문에 정비소 id를 받지 않는다(X8).
- **0.6 5번**: 사업장정보를 마치지 않은 사장은 03·67·68·69·70·73만 쓸 수 있다. 임시 휴무 71·72는 완료 뒤에 쓴다.
- **저장 뒤 다시 읽기**: 68·70 성공 응답이 최신 값이다. 화면은 응답으로 바꾸고 홈(67 `today`)·캘린더(69)를 다시 읽는다. 다른 곳에서 먼저 바꿨으면 409 `CONCURRENT_MODIFICATION` — 입력값을 둔 채 다시 불러오게 하고 자동으로 다시 보내지 않는다(0.2, 05 POL-129).
- **동시 요청**: 68·70·71·72는 `shop` 행을 잠근 뒤(`FOR UPDATE`) 비교·저장하고, 16·19는 같은 행을 공유 잠금한다(`FOR SHARE`). 그래서 운영시간 저장과 예약 등록·변경이 겹쳐도 차례로 처리된다.
- **변경 이력**: 68·70·71·72가 바꾼 칸마다 `shop_change_log` 한 줄(07 4.6). 이력 조회 API는 없다. 관리자 53·54는 같은 `shop` 행을 읽고 고치며(단일 기준 데이터), 54의 한계는 8.1 54.
- **걸린 예약은 안내만**: 70·71은 저장 뒤 걸리는 예약을 돌려줄 뿐 자동으로 취소·변경하지 않는다.

**`ShopProfile`** (67·68 응답)

| 필드 | 타입 | 설명 |
|---|---|---|
| shopId | number | |
| name, phone | string | 정비소 이름·연락처(32·54와 같은 칸) |
| ownerName, ownerPhone | string/null | 대표자 성명·전화번호. 아직 넣지 않았으면 `null`. **정비사에게는 `null`** |
| brn | string/null | 사업자등록번호, 저장 형식(하이픈 없는 숫자 10자리). V2 이전 정비소는 `""`(누락). 정비사에게는 `null` |
| shopAddress | string/null | 정비소 주소. V2 이전 정비소는 `""`(누락). 정비사에게는 `null` |
| profileCompleted | boolean | 필수정보 완료(07 4.6 `profile_completed_at`). 정비사에게도 준다 |
| missingFields | string[]/null | 비어 있는 필수 칸 이름, 이 순서: `ownerName`·`ownerPhone`·`brn`·`shopAddress`·`businessHours`. `null`·`""`는 누락이다(값을 지어내지 않음). 정비사에게는 `null` |
| version | number | 사업장정보 `version`(07 `profile_version`). 68 요청에 그대로 보낸다 |
| today | object/null | 오늘(서울) 운영시간. 운영시간 미설정이면 `null` |

`today` = `{ date, closed, closedType, closedReason, openTime, closeTime, breakStart, breakEnd }` — **서버가 오늘의 요일·임시 휴무로 판정**하고 화면은 계산하지 않는다.

| 필드 | 타입 | 설명 |
|---|---|---|
| date | string(date) | 오늘(서울) |
| closed | boolean | 오늘 쉬는가 |
| closedType | string/null | `REGULAR` 정기 휴무 · `CLOSURE` 임시 휴무 · 영업일이면 `null`(0.4). 둘 다면 임시 휴무(사용자 결정 2026-12-04, chagok-docs#335 issuecomment-7403963857) |
| closedReason | string/null | 임시 휴무의 사유(없으면 `null`). 정기 휴무면 `null`(화면이 「정기 휴무」로 표시, 제안 기본값 6) |
| openTime, closeTime, breakStart, breakEnd | string/null | `"HH:mm"`. 휴무면 모두 `null`, 휴게가 없으면 휴게 두 칸 `null` |

**`BusinessHours`** (69·70 응답)

| 필드 | 타입 | 설명 |
|---|---|---|
| configured | boolean | 7개 요일이 저장되어 있는가 |
| weekdays | object[] | 월요일부터 일요일까지 7개 `{ weekday, closed, openTime, closeTime, breakStart, breakEnd }`. 미설정이면 `[]` |
| weekdays[].weekday | string | `MONDAY`~`SUNDAY`(0.4) |
| weekdays[].closed | boolean | 정기 휴무 |
| weekdays[].openTime, closeTime, breakStart, breakEnd | string/null | `"HH:mm"`, 30분 단위, 00:00~23:30. 휴무면 모두 `null`, 휴게가 없으면 휴게 두 칸 `null`(「없음」은 명시 값) |
| closures | object[] | 오늘 포함 이후의 임시 휴무 `{ date, reason }`, 날짜순. `reason`이 없으면 `null`. 지난 휴무는 싣지 않는다 |
| version | number | 운영시간 `version`(07 `hours_version`, 미설정이면 0). 70 요청에 그대로 보낸다. 71·72는 올리지 않는다 |
| effectiveFrom | string(date)/null | 운영시간을 처음 저장한 날(과거 소급 없음). 미설정이면 `null` |

**`conflicts[]`** (70·71 응답) — 새 운영시간·임시 휴무에 걸린 예약

| 필드 | 타입 | 설명 |
|---|---|---|
| reservationId | number | |
| reservedAt | string(datetime) | |
| vehicleId | number | |
| plateNumber, customerName | string/null | 차량번호·고객 이름(차량을 찾지 못하면 `null`) |
| assigneeName | string/null | 담당 이름 |
| reason | string | 0.4 운영시간 충돌 이유(`OUTSIDE_HOURS`·`CLOSED_DAY`·`BREAK`·`CLOSURE`) |

- 대상은 **상태 `RESERVED`** 인 예약 중 걸리는 것. 범위는 70이 **지금 시각부터** 끝까지, 71이 그날 하루(오늘이면 지금 시각부터)다 — 오늘 이미 지난 시각의 예약은 손댈 수 없어 안내하지 않는다(사용자 결정 2026-12-04, chagok-docs#335 issuecomment-7403963857). 판정은 16·19와 같은 한 곳이다(여러 칸 예약은 차지하는 칸마다, 0.4 — D-21 개정). 「지금 시각부터」는 **예약 시작 시각(`reservedAt`) 기준**이다 — 이미 시작한 여러 칸 예약(예: 10:00 3칸, 지금 10:40)은 남은 칸이 걸려도 안내하지 않는다(위 사용자 결정과 같은 이유, D-21 개정).
- 정렬은 `reservedAt` → `reservationId` 오름차순, **앞 50건**만 싣고 `conflictCount`가 전체 수다(제안 기본값 3). 운영시간 미설정이면 `[]`·0.

#### 67 GET `/api/shop/profile` — 사업장정보 (사장·정비사)

- 응답: `ShopProfile`. 정비사에게는 대표자·사업자·주소 칸과 `missingFields`가 `null`이다(대표자 연락처·사업자 정보는 사장만).
- 0.6 5번 허용 API다(사장이 미완료여도 부른다).

```json
{
  "success": true,
  "data": {
    "shopId": 1, "name": "차곡카센터", "phone": "02-0000-0001",
    "ownerName": "박차곡", "ownerPhone": "010-0000-0099", "brn": "0000000001",
    "shopAddress": "서울특별시 시연구 차곡로 1",
    "profileCompleted": true, "missingFields": [], "version": 1,
    "today": {
      "date": "2026-11-24", "closed": false, "closedType": null, "closedReason": null,
      "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00"
    }
  },
  "error": null
}
```

V8 이전에 만든 정비소의 사장이 처음 부를 때(대표자 칸·운영시간 없음): `"ownerName": null, "ownerPhone": null, "profileCompleted": false, "missingFields": ["ownerName", "ownerPhone", "businessHours"], "version": 0, "today": null`. 정비사 응답은 `"ownerName": null, "ownerPhone": null, "brn": null, "shopAddress": null, "missingFields": null`이고 나머지는 같다. 오늘이 임시 휴무면 `"today": { "date": "2026-11-26", "closed": true, "closedType": "CLOSURE", "closedReason": "설비 점검", "openTime": null, "closeTime": null, "breakStart": null, "breakEnd": null }`. 예시 값은 모양을 보이는 가상 값이다.

- 에러: `FORBIDDEN`(서비스 관리자, X16)

#### 68 PUT `/api/shop/profile` — 사업장정보 저장 (사장)

| 요청 | 타입 | 필수 | 규칙 (앞뒤 공백을 지운 뒤) |
|---|---|---|---|
| name | string | ○ | 1~50자(32와 같음). 넘으면 「1~50자로 입력해 주세요.」 |
| phone | string | ○ | 숫자·하이픈 9~20자(32와 같음). 「숫자와 하이픈만 9~20자로 입력해 주세요.」 |
| ownerName | string | ○ | 1~30자. 「대표자 성명은 30자 이하로 입력해 주세요.」 |
| ownerPhone | string | ○ | `phone`과 같은 규칙·문구(32 공용 문구, 제안 기본값 8) |
| brn | string | ○ | 하이픈을 뺀 숫자 10자리, 체크섬 없음, 하이픈을 지우고 저장(32와 같음). 「사업자등록번호는 숫자 10자리로 입력해 주세요.」 |
| shopAddress | string | ○ | 1~200자(32와 같음). 「200자 이하로 입력해 주세요.」 |
| version | number | ○ | 67이 준 `version`. 빠지면 「필수 입력입니다.」, 숫자가 아니면 본문을 읽을 수 없는 400(`fieldErrors` 빈 배열, 0.2) |

- 빈 칸·공백만은 「필수 입력입니다.」. 한 칸에 문구 하나, 칸 오류는 모아서 400 `INVALID_INPUT` + `fieldErrors`. 위 일곱 칸 밖의 필드(`shopId`·`status` 등)는 무시한다(X8).
- **확인 순서**: 형식 400 → 409 `CONCURRENT_MODIFICATION`(`version` 다름) → 409 `CONFLICT`(다른 정비소에 같은 사업자등록번호 — `fieldErrors` `brn`, 숫자로 비교, 빈 값 `''`은 비교 안 함, 자기 정비소의 지금 번호를 그대로 두는 저장은 허용, 32·54와 같은 검사 한 곳, D-104) → **사업자등록번호를 바꿀 때만** 60과 같은 상태조회 → `shop` 행 잠금 뒤 `version`·중복 다시 확인(같은 409) → 상태조회와 잠금 사이에 다른 곳(관리자 54)이 사업자등록번호를 바꿨으면 409 `CONCURRENT_MODIFICATION`(D-104로 54도 `version`을 올리므로 보통은 앞의 `version` 재확인에서 걸린다) → 저장·이력.
- **상태조회** (8.11 60과 같은 서비스, 키·시간 제한·로그 규칙 그대로):
  - `SUSPENDED`·`CLOSED`·`NOT_REGISTERED` → 400 `INVALID_INPUT` field `brn` 「휴업·폐업했거나 등록되지 않은 사업자입니다.」, 저장하지 않는다.
  - `ACTIVE`·`DEMO_EXCEPTION` → 저장, 응답 `brnCheck = { "status": "ACTIVE", "checkedAt": 확인 시각 }`.
  - `UNAVAILABLE`(조회 실패·키 없음) → **저장하고** `brnCheck = { "status": "UNCHECKED", "checkedAt": null }`, 이력에 `brnCheck` `UNCHECKED`를 남긴다(❓2 결정 (가), issuecomment-7399583991). 화면은 확인하지 못했다고 안내한다(#277 「확인하지 못한 것을 성공으로 보이지 않음」).
  - 사업자등록번호를 바꾸지 않았으면 조회하지 않고 `brnCheck`는 `null`(제안 기본값 4).
- 저장은 세 단계다(D-107 ④): ① 짧은 읽기 트랜잭션에서 `version`·중복 확인 → ② **트랜잭션 밖에서** 외부 상태조회(8.11 연결 2초·응답 3초 제한) → ③ 쓰기 트랜잭션에서 행을 잠그고 다시 확인한 뒤 저장. 외부 조회를 기다리는 동안 행을 잠그지도, DB 커넥션을 쥐지도 않는다. 응답은 바뀌지 않는다. ③은 READ COMMITTED라 잠근 뒤의 완료 판정·`today`·중복 재확인이 그 사이에 커밋된 70 등을 본다.
- 사업자등록번호 중복은 **서버 검사(앱 검사)가 먼저** 돌고, 다른 정비소 행은 잠그지 않는다. 두 정비소가 같은 번호를 동시에 저장해 검사를 함께 통과하면 DB UNIQUE(`uk_shop_brn_key`, D-107 V11, 07 3.2)가 둘째를 막아 같은 409 `CONFLICT` + `fieldErrors` `brn`이 된다. 서버 로그에는 번호를 남기지 않는다. 관리자 32·54도 같은 검사다(D-104). 종사업장·사업자단위과세 예외는 없고, 화면은 서비스 관리자에게 문의하라고 안내한다(💡 문구는 chagok-frontend#302 — 09 사업장정보 절은 최종 문서에서 반영).
- 성공하면 `version` 1 증가(보낸 값이 모두 같아도 오르고, 이력은 남지 않는다). 22·54의 「바뀐 칸이 없으면 변경 없음」과 다른 것은 의도다: 68·70은 화면이 칸 전체를 보내는 PUT 저장이고, 저장할 때마다 완료 판정·`today`를 다시 계산해 돌려주므로 같은 값인지 비교하지 않는다. 필수 6칸과 운영시간이 모두 차면 완료 시각을 남겨 0.6 5번이 풀린다.
- 응답: `ShopProfile` + `brnCheck`(`{ status, checkedAt }` 또는 `null`).

```json
{
  "name": "차곡카센터", "phone": "02-0000-0001",
  "ownerName": "박차곡", "ownerPhone": "010-0000-0099",
  "brn": "123-45-67890", "shopAddress": "서울특별시 시연구 차곡로 1",
  "version": 0
}
```

```json
{
  "success": true,
  "data": {
    "shopId": 1, "name": "차곡카센터", "phone": "02-0000-0001",
    "ownerName": "박차곡", "ownerPhone": "010-0000-0099", "brn": "1234567890",
    "shopAddress": "서울특별시 시연구 차곡로 1",
    "profileCompleted": false, "missingFields": ["businessHours"], "version": 1, "today": null,
    "brnCheck": { "status": "ACTIVE", "checkedAt": "2026-11-24T09:20:00" }
  },
  "error": null
}
```

휴업·폐업 사업자로 바꾸려 할 때:

```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "INVALID_INPUT",
    "message": "입력값을 확인해 주세요.",
    "fieldErrors": [ { "field": "brn", "reason": "휴업·폐업했거나 등록되지 않은 사업자입니다." } ],
    "details": null
  }
}
```

- 에러: `INVALID_INPUT`, `CONCURRENT_MODIFICATION`, `CONFLICT`(다른 정비소와 같은 사업자등록번호, 메시지는 0.3 기본 문구), `FORBIDDEN`(정비사·서비스 관리자)

#### 69 GET `/api/shop/business-hours` — 운영시간 (사장·정비사)

- 응답: `BusinessHours`. 정비사도 같은 값을 본다(캘린더·예약 화면에서 쓴다). 0.6 5번 허용 API다.

```json
{
  "success": true,
  "data": {
    "configured": true,
    "weekdays": [
      { "weekday": "MONDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
      { "weekday": "TUESDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
      { "weekday": "WEDNESDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
      { "weekday": "THURSDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
      { "weekday": "FRIDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
      { "weekday": "SATURDAY", "closed": false, "openTime": "09:00", "closeTime": "13:00", "breakStart": null, "breakEnd": null },
      { "weekday": "SUNDAY", "closed": true, "openTime": null, "closeTime": null, "breakStart": null, "breakEnd": null }
    ],
    "closures": [ { "date": "2026-11-26", "reason": "설비 점검" } ],
    "version": 1,
    "effectiveFrom": "2026-11-24"
  },
  "error": null
}
```

미설정이면 `{ "configured": false, "weekdays": [], "closures": [], "version": 0, "effectiveFrom": null }`.

- 에러: `FORBIDDEN`(서비스 관리자, X16)

#### 70 PUT `/api/shop/business-hours` — 운영시간 저장 (사장)

| 요청 | 타입 | 필수 | 규칙 |
|---|---|---|---|
| weekdays | object[] | ○ | **정확히 7개, `MONDAY`부터 `SUNDAY`까지 이 순서**. 아니면 400 field `weekdays` 「7개 요일을 모두 정해 주세요.」(이때 요일 칸은 보지 않음) |
| weekdays[i].weekday | string | ○ | 그 자리의 요일 이름(위 순서) |
| weekdays[i].closed | boolean | ○ | 없으면 「필수 입력입니다.」. `true`면 시각 칸은 보지 않고 모두 비워 저장 |
| weekdays[i].openTime, closeTime | string | 영업일 ○ | `"HH:mm"`, 00:00~23:30, 30분 단위. 없으면(`null`·`""`) 「필수 입력입니다.」, 형식·단위가 틀리면(24:00 포함) 「30분 단위로 골라 주세요.」, `openTime ≥ closeTime`이면 `closeTime`에 「종료 시각은 시작 시각보다 늦어야 합니다.」(자정 넘김 없음, 제안 기본값 1) |
| weekdays[i].breakStart, breakEnd | string | | 같은 형식. 둘 다 있거나 둘 다 없음 — 한쪽만 있으면 빈 칸에 「필수 입력입니다.」. `breakStart ≥ breakEnd`면 `breakEnd`에 「휴게 종료는 휴게 시작보다 늦어야 합니다.」, 영업시간 밖이면 `breakStart`에 「휴게시간은 영업시간 안에 있어야 합니다.」(영업시간 자체가 틀린 요일은 이 검사를 하지 않음) |
| version | number | ○ | 69가 준 `version`. 빠지면 field `version` 「필수 입력입니다.」, 숫자가 아니면 본문을 읽을 수 없는 400 |

- `fieldErrors[].field`는 `weekdays[0].closeTime`처럼 자리 번호(0 = 월요일)와 칸 이름이다. 한 칸에 문구 하나, 칸 오류는 모아서 한 번에.
- **확인 순서**: 형식 400(`version` 누락과 `weekdays` 오류가 함께 있으면 `fieldErrors`에 모두 담아 한 번에) → `shop` 행 잠금 → 409 `CONCURRENT_MODIFICATION`(`version` 다름) → 7개 요일 저장(있으면 고침)과 바뀐 요일마다 이력 → `version` 1 증가(값이 모두 같아도 — 68과 같은 이유, 전체를 보내는 PUT 저장), 처음 저장이면 `effectiveFrom` = 오늘 → 필수정보가 다 찼으면 완료 시각(0.6 5번 해제) → 걸린 예약 찾기. 한 트랜잭션이다.
- 응답: `BusinessHours` + `conflicts`(앞 50건) + `conflictCount`.

```json
{
  "weekdays": [
    { "weekday": "MONDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
    { "weekday": "TUESDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
    { "weekday": "WEDNESDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
    { "weekday": "THURSDAY", "closed": true, "openTime": null, "closeTime": null, "breakStart": null, "breakEnd": null },
    { "weekday": "FRIDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
    { "weekday": "SATURDAY", "closed": false, "openTime": "09:00", "closeTime": "13:00", "breakStart": null, "breakEnd": null },
    { "weekday": "SUNDAY", "closed": true, "openTime": null, "closeTime": null, "breakStart": null, "breakEnd": null }
  ],
  "version": 1
}
```

임시 휴무가 없는 정비소에서 목요일을 정기 휴무로 바꾸면 목요일(2026-11-26) 10:00의 예약 3이 걸린다:

```json
{
  "success": true,
  "data": {
    "configured": true,
    "weekdays": [
      { "weekday": "MONDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
      { "weekday": "TUESDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
      { "weekday": "WEDNESDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
      { "weekday": "THURSDAY", "closed": true, "openTime": null, "closeTime": null, "breakStart": null, "breakEnd": null },
      { "weekday": "FRIDAY", "closed": false, "openTime": "09:00", "closeTime": "18:00", "breakStart": "12:00", "breakEnd": "13:00" },
      { "weekday": "SATURDAY", "closed": false, "openTime": "09:00", "closeTime": "13:00", "breakStart": null, "breakEnd": null },
      { "weekday": "SUNDAY", "closed": true, "openTime": null, "closeTime": null, "breakStart": null, "breakEnd": null }
    ],
    "closures": [],
    "version": 2,
    "effectiveFrom": "2026-11-24",
    "conflicts": [
      { "reservationId": 3, "reservedAt": "2026-11-26T10:00:00", "vehicleId": 2, "plateNumber": "34나0002",
        "customerName": "이영희", "assigneeName": "김정비", "reason": "CLOSED_DAY" }
    ],
    "conflictCount": 1
  },
  "error": null
}
```

- 에러: `INVALID_INPUT`, `CONCURRENT_MODIFICATION`, `FORBIDDEN`(정비사·서비스 관리자)

#### 71 POST `/api/shop/closures` — 임시 휴무 추가 (사장)

| 요청 | 타입 | 필수 | 규칙 |
|---|---|---|---|
| date | string(date) | ○ | **오늘 포함** 이후 ~ 9999-12-30. 없으면 「필수 입력입니다.」, 오늘 전이면 「오늘 이후 날짜를 골라 주세요.」, 9999-12-31이면 「날짜를 확인해 주세요.」(그날 끝 = 다음 날 00:00으로 예약을 찾아서, 0.1 기간 쿼리 날짜와 같은 상한·문구). 날짜 형식이 틀리면 본문을 읽을 수 없는 400 |
| reason | string | | 앞뒤 공백을 지운 뒤 0~50자. 넘으면 「50자 이하로 입력해 주세요.」. 비면 `null` |

- `version`은 없다(운영시간 `version`도 올리지 않는다).
- **확인 순서**: 형식 400 → `shop` 행 잠금 → 같은 날짜가 이미 있으면 409 `CONFLICT` → 저장·이력 → 그날 걸린 예약 찾기(오늘이면 지금 시각부터).
- 응답: `{ date, reason, conflicts, conflictCount }`(70과 같은 `conflicts[]`, 제안 기본값 3).
- 운영시간을 설정하지 않은 정비소는 예약 시각 제한이 없으므로 `conflicts`도 `[]`다(0.6 5번 때문에 사장이 71을 부를 때는 이미 설정되어 있다).

69 예시의 요일 운영시간(목요일 영업)인 정비소에서 2026-11-26(목)을 임시 휴무로 정하면 그날 10:00의 예약 3이 걸린다(69 예시의 `closures`가 이 저장 뒤 모습이다):

```json
{ "date": "2026-11-26", "reason": "설비 점검" }
```

```json
{
  "success": true,
  "data": {
    "date": "2026-11-26", "reason": "설비 점검",
    "conflicts": [
      { "reservationId": 3, "reservedAt": "2026-11-26T10:00:00", "vehicleId": 2, "plateNumber": "34나0002",
        "customerName": "이영희", "assigneeName": "김정비", "reason": "CLOSURE" }
    ],
    "conflictCount": 1
  },
  "error": null
}
```

- 에러: `INVALID_INPUT`, `CONFLICT`(같은 날짜), `FORBIDDEN`(정비사·서비스 관리자)

#### 72 DELETE `/api/shop/closures/{date}` — 임시 휴무 삭제 (사장)

- 경로 `date`는 `YYYY-MM-DD`. 형식이 틀리면 400.
- **확인 순서**: 형식 400 → `shop` 행 잠금 → 그 날짜의 임시 휴무가 없거나 **지난 날짜**면 404 `NOT_FOUND`(지난 휴무는 기록으로 남긴다 — 69에 보이지 않는 것과 같은 기준) → 삭제·이력.
- 응답: `{ date }`. `version`은 없다.

```json
{ "success": true, "data": { "date": "2026-11-26" }, "error": null }
```

- 에러: `INVALID_INPUT`(경로 형식 — `fieldErrors`는 `[{ "field": "date", … }]`), `NOT_FOUND`, `FORBIDDEN`(정비사·서비스 관리자)

#### 73 GET `/api/shop/address-search?keyword=&page=` — 사장용 주소 검색 (사장)

- 8.11 59와 **같은 서비스**(키·시간 제한·로그·`UNAVAILABLE` 처리·쿼리 검증·응답 모양 그대로)를 사장 경로로 연 것이다. 관리자 경로 59의 권한은 바뀌지 않는다.
- 사장만 — 정비사·서비스 관리자 403 `FORBIDDEN`. 0.6 5번 허용 API다(사업장 주소를 처음 넣을 때 쓴다).
- 화면은 고른 도로명주소에 상세주소를 이어 68 `shopAddress` 한 칸으로 보낸다(59와 같은 방식).
- 에러: `INVALID_INPUT`(`keyword`·`page`, 59와 같은 문구), `FORBIDDEN`(정비사·서비스 관리자)

### 8.15 62~65 문자 템플릿 (P2-A2, F-CON-01 확장, 사장)

P2-A·B의 A2(D-96, 계약 chagok-docs#323). 구현 chagok-backend develop의 `MessageTemplateController`·`MessageTemplatePreviewController`와 대조해 옮겼다. **사장 전용**이며 정비사·서비스 관리자는 403 `FORBIDDEN`(`SecurityConfig`의 `/api/message-templates/**` 규칙). 정비소·계정은 토큰에서만 온다.

- **유형**은 지금 `CYCLE`(주기 도래·임박 안내, 28 문자 초안이 쓰는 본문) 하나다(0.4). P2-A1(다른 안내 유형)은 제외됐다.
- **행이 없으면 기본 문장**이다. 기본 문장은 서버 기본 문장이고(04 F-CON-01은 「고정 템플릿 1종」만 정하고 문구는 정하지 않는다) 서버 코드 한 곳에만 있다 — 고치지 않은 정비소는 기본 문장이 바뀌면 따라간다.
- **수신거부 안내 줄은 본문에 없다.** 28·65는 서버가 항상 맨 끝에 붙이고 사장이 고칠 수 없다(D-81, POL-115).
- **본문 규칙**(63·65 같음): 앞뒤 공백을 뺀 뒤 1~500자, `{차량목록}` 필수, 쓸 수 있는 변수는 `{정비소명}`·`{고객명}`·`{정비소연락처}`·`{차량목록}` 넷뿐(그 밖의 `{…}`는 400). 어기면 400 `INVALID_INPUT`, `fieldErrors[].field = body`. 사유 문장에는 사장이 쓴 본문을 담지 않는다.

**`MessageTemplateItem`** (62 `items[]`·63·64 응답)

| 필드 | 타입 | 설명 |
|---|---|---|
| type | string | `CYCLE` |
| body | string | 저장된 본문, 없으면 기본 문장 |
| isDefault | boolean | 저장된 행이 없으면 `true` |
| version | number | 63 요청에 그대로 보낸다. 행이 없으면 `0` |
| updatedAt | string(datetime)/null | 행이 없으면 `null` |

#### 62 GET `/api/message-templates` — 템플릿 목록

응답 `{ variables: [{ key, label }], items: [MessageTemplateItem] }`. `variables`는 화면에 보여 줄 순서이고 `key`는 본문에 쓰는 글자 그대로(`{고객명}`)다. `items`는 유형마다 한 줄이다. 아래는 저장한 적 없는 정비소(기본 문장)의 예시다.

```json
{
  "success": true,
  "data": {
    "variables": [
      { "key": "{정비소명}", "label": "정비소명" },
      { "key": "{고객명}", "label": "고객명" },
      { "key": "{정비소연락처}", "label": "정비소 연락처" },
      { "key": "{차량목록}", "label": "차량 목록(차량번호·항목·상태·마지막 기록일)" }
    ],
    "items": [
      { "type": "CYCLE", "body": "[{정비소명}] {고객명}님, 안녕하세요.\n차량 정비 시기를 안내드립니다.\n{차량목록}\n문의: {정비소연락처}", "isDefault": true, "version": 0, "updatedAt": null }
    ]
  },
  "error": null
}
```

#### 63 PUT `/api/message-templates/{type}` — 템플릿 저장

- 요청 `{ body, version }` (둘 다 필수). 첫 저장(행 없음)은 `version = 0`을 보낸다.
- 확인 순서: `body`·`version`이 없으면 400(`@Valid`, 유형 확인보다 먼저) → 유형 400 → 본문 400 → `version` 409 `CONCURRENT_MODIFICATION`. 400은 모두 `INVALID_INPUT`이고 `fieldErrors` 순서만 다르다. 첫 저장 두 건이 동시에 와도 하나만 저장되고 다른 하나는 409다.
- 응답: 저장된 `MessageTemplateItem`(`isDefault = false`).

#### 64 DELETE `/api/message-templates/{type}` — 기본 문장으로 되돌리기

행을 지워 기본 문장으로 돌아간다. 이미 기본이어도 같은 응답이다(멱등). 응답: 기본 `MessageTemplateItem`(`isDefault = true`, `version = 0`, `updatedAt = null`).

#### 65 POST `/api/message-templates/preview` — 미리보기

- 요청 `{ type, body }` (둘 다 필수). 저장하지 않은 본문으로 미리 본다. 규칙은 63과 같다(`type`·`body`가 없으면 400(`@Valid`, 유형 확인보다 먼저) → 유형 400 → 본문 400). 본문은 어디에도 저장하거나 남기지 않는다.
- 응답 `{ text }`: 정비소명·연락처는 그 정비소의 실제 값, 고객·차량은 고정 예시로 채운 문자. 수신거부 줄이 맨 끝에 붙어 있다.

예시 — 차곡카센터(02-0000-0001)가 기본 문장을 그대로 미리 볼 때. 요청:

```json
{ "type": "CYCLE", "body": "[{정비소명}] {고객명}님, 안녕하세요.\n차량 정비 시기를 안내드립니다.\n{차량목록}\n문의: {정비소연락처}" }
```

응답 `data` (고객·차량은 고정 예시 — 홍길동, 12가3456, 마지막 기록일 2026-01-15):

```json
{ "text": "[차곡카센터] 홍길동님, 안녕하세요.\n차량 정비 시기를 안내드립니다.\n\n12가3456\n- 엔진오일: 정비 시기가 되었습니다 (마지막 기록일 2026-01-15)\n- 타이어: 정비 시기가 다가오고 있습니다 (마지막 기록일 2026-01-15)\n\n문의: 02-0000-0001\n\n수신을 원하지 않으시면 02-0000-0001로 알려 주세요" }
```

- 에러(62~65): `INVALID_INPUT`, `CONCURRENT_MODIFICATION`(63), `FORBIDDEN`(정비사·서비스 관리자)

### 8.16 66 GET `/api/customers/{customerId}/consent-history` — 고객 동의 이력 (P2-B5, 사장·정비사)

P2-A·B의 B5(D-96, 계약 chagok-docs#323). 구현 `ConsentHistoryController`와 대조해 옮겼다. 04에 기능 ID가 없다(D-3 결정 대기).

- 정비소는 토큰의 `shopId`로만 정한다. 다른 정비소·없는 고객은 404 `NOT_FOUND`. 서비스 관리자는 403.
- 응답 `data`는 배열, **최신순**(바뀐 시각 내림차순). 이력이 없으면 빈 배열이다.

| 항목 필드 | 타입 | 설명 |
|---|---|---|
| consent | boolean | 바뀐 **뒤**의 동의 값 |
| changedAt | string(datetime) | 바뀐 시각 |
| source | string | 계기 `REGISTER`·`UPDATE`·`ANONYMIZE`(0.4) |
| changedByStaffId | number | 바꾼 직원 |
| changedByName | string | 바꾼 직원 이름(비활성 직원도 보인다) |

```json
{
  "success": true,
  "data": [
    { "consent": true, "changedAt": "2026-11-20T10:30:00", "source": "UPDATE", "changedByStaffId": 1, "changedByName": "박사장" },
    { "consent": false, "changedAt": "2026-11-01T09:10:00", "source": "REGISTER", "changedByStaffId": 2, "changedByName": "김정비" }
  ],
  "error": null
}
```

- 에러: `NOT_FOUND`, `FORBIDDEN`(서비스 관리자)

## 9. 격리·인증 테스트 (X-xx)

시드: A 정비소 사장 토큰으로 B 정비소 데이터 요청 (07 7.4). **B 정비소 예약**(X3·X12·X14)은 시연 시드에 넣지 않고 테스트 픽스처로 그 테스트 안에서 만든다(D-63 B12, 07 7.4).

| ID | 요청 | 기대 |
|---|---|---|
| X1 | A 토큰으로 07 `GET /api/customers/{B 고객}` | 404 `NOT_FOUND` |
| X2 | A 토큰으로 09·10·11 `{B 차량}`, (P1-보완) 55 `{B 차량}/visits/{B 방문}` | 404 |
| X3 | A 토큰으로 17 `{B 예약}` | 404 |
| X4 | A 토큰으로 16 `vehicleId = B 차량` | 404 |
| X5 | A 토큰으로 12 `{B 차량}` 기록 저장 | 404, 저장 안 됨 |
| X6 | A 토큰으로 10 미리보기 `{B 차량}?mileage=` | 404 |
| X7 | A 토큰으로 05 `q=12가0001`, 14, 04, 15, 13, (P2-E5) 74, (P2-E4) 75 | B 데이터가 섞이지 않음 (A의 김민수만, 13은 A 정비소 항목만 — D-63 B06) |
| X8 | A 토큰 요청 본문·쿼리에 `shopId=2`를 넣음 | 무시하고 A 기준으로 처리 |
| X9 | 서비스 관리자 토큰으로 05 고객 목록 | 403 `FORBIDDEN` |
| X10 | 토큰 없이 / 만료 토큰으로 04 | 401 `AUTH_REQUIRED` |
| X11 | A 토큰으로 12 `records[].itemId`, 16·19 `purpose.itemIds`, (P0-나머지) 37 `itemId`에 B 정비소 항목 id | 400 `INVALID_INPUT` (없는 id와 같은 응답), 저장·변경 안 됨 (P0-핵심) |
| X12 | A 토큰으로 18·19 `{B 예약}` (P0-핵심), 20·21 `{B 예약}`, 22 `{B 고객}`, 23 `{B 차량}` (P0-나머지) | 404, B 데이터 그대로 |
| X13 | 다른 정비소 정비사 id를 `assigneeId`·`mechanicId`로 보냄 (16·19·12·37) (P0-나머지) | 400 `INVALID_INPUT` (없는 id와 같은 응답), 저장·변경 안 됨 |
| X14 | 다른 정비소 기록 수정·이력 (37·38), 다른 정비소 예약 방문 접수·정정·이력 (39·40·41) (P0-나머지). (P1-보완) 55에서 A 차량 경로에 그 차량에 없는 방문(같은 정비소 다른 차량의 방문·B 정비소 방문). (P2-E4) 83·84에서 같은 경우 | 404, B 데이터 그대로 |
| X15 | 다른 정비소 고객·차량 비활성화·활성화·삭제·익명화 (43~47·49), 정비사 비활성화 (50)·임시 비밀번호 재발급 (51), 다른 정비소 고객의 문자 초안 (28)·연락 결과 기록 (29 `customerId`), 다른 정비소 항목의 기준표 수정 (27) (P1). 48 목록과 25 정비사 목록은 X7처럼 B 데이터가 섞이지 않음. (P2-E4) B 정비소 부품의 76·78·79·80·81·82, 12·84의 `parts`에 B 정비소 `partId` | 404, B 데이터 그대로 |
| X16 | 서비스 관리자 토큰으로 36~42 (P0-나머지), 43~52 (P1), 55~58·61 (P1-보완), (P2-A2·B5) 62~66, (P2-E5) 74, (P2-E1) 67~73, (P2-E4) 75~84 | 403 `FORBIDDEN` |
| X17 | A 토큰으로 08 `POST /api/customers/{B 고객}/vehicles` (P0-핵심, D-63 B11) | 404 `NOT_FOUND`, B 고객에 차량이 생기지 않음 |
| X18 | 사장·정비사 토큰으로 `/api/admin/**` (P0-핵심 경로 규칙, P1의 31~35·53·54, P1-보완의 59·60 포함, D-63 B10) | 403 `FORBIDDEN` |
| X19 | 비활성화(50) 전에 받은 정비사 토큰으로 정비소 API (03 포함) (P1, D-62) | 403 `ACCOUNT_INACTIVE`, 같은 정비소의 다른 계정은 영향 없음 |
| X20 | `password_change_required = true` 계정 토큰으로 03·24 밖의 정비소 API (P1, D-60) | 403 `PASSWORD_CHANGE_REQUIRED`. 03·24는 성공, 24 성공 뒤 같은 토큰으로 정상 이용 |
| X21 | 약관 동의 전 사장 토큰으로 03·24·52 밖의 정비소 API (P1, D-61) | 403 `TERMS_AGREEMENT_REQUIRED`. 52 성공 뒤 같은 토큰으로 정상 이용. 같은 정비소 정비사는 영향 없음 |
| X22 | A 토큰으로 61 (P1-보완, chagok-docs#317 issuecomment-7364602686) | B 정비소에만 있는 차종은 나오지 않고, A·B 모두 있는 차종은 A의 대수·등록 시각만. B 데이터가 섞이지 않음 |
| X23 | 사업장 필수정보 미완료 정비소의 사장 토큰으로 0.6 5번 허용 6개(03·67·68·69·70·73 — 메서드 + 경로 정확히 일치) 밖의 정비소 API, 경로 변형(끝 `/`·`/api/` 뒤 대소문자·인코딩) 포함 (P2-E1, chagok-backend#250) | 403 `SHOP_PROFILE_REQUIRED`. `/API/…`처럼 접두 `/api`부터 대소문자가 다르면 정비소 API 경로가 아니라 Security가 403 `FORBIDDEN`이다(상태와 관계없이 막히는 것은 같음, chagok-backend#293). 같은 정비소의 정비사 토큰은 막히지 않음. 허용 6개는 200 |

- 정지된 정비소의 이미 받은 토큰 차단(0.6 1b, D-97 S6)은 별도 X 번호를 두지 않고 **04·TEST의 L15가 머지 조건 시험**이다: 재개(34) 뒤 같은 토큰 200, 정지 정비소의 비활성 정비사도 `SHOP_SUSPENDED`(정지가 먼저), 다른 정비소·서비스 관리자 토큰은 영향 없음(PM 결정 2026-12-03, chagok-docs#325)

X4·X5·X11·X17의 DB 쪽 방어(복합 FK)는 07 6.3 V1-3~V1-5로 따로 확인한다. X17·X12·X14·X15는 경로 id로 B 행을 찾는 경우라 서버의 `getOwned`(07 I-4)로 막는다. X13의 DB 쪽 방어(담당 복합 FK)는 07 6.3 V1-4로 확인한다. X18은 B-1 `EndpointGuardTest` E4로 경로 규칙을 이미 확인한다(chagok-backend#11). X19~X21은 계정 상태 확인(0.6)이고 정비소 격리가 아니다. X와 07 I-xx는 1:1이 아니다(07 5장 I-xx 「지키는 곳」).

(P2-E1) 67~73은 경로·본문에 정비소 id가 없고 토큰의 `shopId`만 쓴다(X8) — 다른 정비소의 사업장정보·운영시간을 가리킬 길이 없다. 72의 경로 `date`는 그 정비소 임시 휴무에서만 찾는다(B 정비소에 같은 날짜가 있어도 A에 없으면 404, B 행은 그대로). 0.6 5번(사업장정보 미완료 사장)은 X19~X21과 같은 계정 상태 확인이라 X23으로 두고 `AccountStatusFilterTest`가 확인한다(chagok-backend#250). 67~73의 역할별 허용·거부(정비사 403, 서비스 관리자 403, 토큰 없음 401)는 `EndpointGuardTest`가 확인한다.

## 10. 결정 필요 (❓)

P1 착수 때 정하기로 했던 항목(연락 결과 값, "연락함" 유지 기간, 알림 저장 위치, 재방문 정의, 새 항목 추가)은 D-59로 확정했다(8장 27·29·30, F-NTF-01은 브라우저 저장이라 API 없음). 그중 새 항목 추가는 D-100(chagok-docs#316)으로 P1-보완에 넣도록 고쳤다(8.8 56).

P0-핵심 API 계약 점검(chagok-docs#56)에서 남긴 ❓ 6건과 chagok-docs#50(API 24 역할, 사장·정비사 → 서비스 관리자 API 403, 격리 시험 범위·B 정비소 예약 데이터)은 **D-63(2026-11-23 팀 회의, chagok-docs#65)으로 확정**했다. 그 반영에서 새로 생긴 ❓는 7번 하나였다. D-73(chagok-docs#128)에서 남긴 8번(사업자등록번호·정비소 주소의 요청 필드·검증·목록 표시)은 chagok-docs#126 PM 채택(2026-11-29)으로 8.1 32·09 S-10에 정하고 지웠다. **지금 남은 ❓는 없다.**

| 옛 ❓ | 위치 | 확정 (D-63) | 반영 |
|---|---|---|---|
| 1 | 07 `dueCount`·`soonCount` | 오늘 기준 사용하는 항목 중 `DUE`·`SOON` 수 (B01) | 07 표 |
| 2 | 17 `itemStatuses` | `sortOrder` 순, `highlighted`는 강조만 (B02) | 17 표 |
| 3 | 주행거리 상한 | 정수 0~2,000,000 (B03) | 0.1 |
| 4 | `modelYear` | 1980 ~ 현재 연도 + 1 (B04) | 0.1 |
| 5 | 04 `todayReservations` | 취소 포함, 건수는 취소 제외 (B05) | 04 표 |
| 6 | API 13 격리 | X7에 13 추가 (B06) | 9장 |
| #50 1 | API 24 역할 | 사장·정비사 (B09 = D-60 A05) | 1장·8.1 |
| #50 2 | 서비스 관리자 API 역방향 403 | X18 (B10) | 0.1·0.3·9장 |
| #50 3a | API 08 격리 | X17 (B11) | 08·9장 |
| #50 3b | B 정비소 예약 | 테스트 픽스처 (B12) | 9장, 07 7.4 |

7번(51 비활성 정비사 대상)과 P1 착수 문서 보완(chagok-docs#216 8·9번)에서 나온 10~13번은 chagok-docs#216 PM 답(2026-11-30 25·51 제안, 2026-12-01 ❓10~13 답)으로 정해 지웠다. 결정 ID는 없다(빈칸 채우기).

| 옛 ❓ | 위치 | 정한 것 |
|---|---|---|
| 7 | 8.1 51 | 비활성 정비사 대상은 400 `INVALID_INPUT`(`fieldErrors` `staffId`) |
| 10 | 8.1 50 | ① 이미 비활성이면 409 `INVALID_STATUS_TRANSITION` ② `HAS_ACTIVE_RESERVATION`의 `details` = `{ reservationId }`(가장 이른 예약, 0.2) ③ 형식 → 소유 404 → 사장 대상 400 → 이미 비활성 409 → 유효 예약 409 ④ 지난 「처리 필요」 예약의 19·39는 막지 않고 사장이 19로 재배정 |
| 11 | 8장 25 | `active`를 더하지 않음. 25는 활성 계정만, `staffId` 오름차순 |
| 12 | 8.4 48 | `vehicles[]` = `{ vehicleId, plateNumber }`, `lastVisitDate`는 null 허용(`baseDate`는 항상 값). 48 정렬·포함 범위: `baseDate`·`customerId` 오름차순, 비활성 고객 포함·익명화 고객 제외(#281 PM 리뷰) |
| 13 | 8.4 49 | ① 이미 익명화면 409 `INVALID_STATUS_TRANSITION` ② 저장 때 낙관적 락 충돌은 409 `CONCURRENT_MODIFICATION`(요청에 `version` 없음) |

D-56 칼럼 이후의 29·45 규칙(옛 ❓9, chagok-docs#263 PR 리뷰에서 나옴)은 chagok-backend#138 PM 답(2026-11-30)과 chagok-backend#154 설계 확정으로 정해 지웠다(chagok-docs#282): 익명화 고객의 29는 409 `INVALID_STATUS_TRANSITION`, 비활성 고객의 29는 허용(8.3), 연락 기록은 이력이라 있으면 45는 409 `HAS_HISTORY`(8.5). 익명화 때 메모 처리는 PM 답(chagok-backend#155, 2026-12-01)으로 정했다: `contact_log.memo`는 비우고(8.4 49), 정비·예약의 자유 입력 메모는 보존한다.

D-19(화면 세부)는 그 후속(00 D-19)에서 정한다.
