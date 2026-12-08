# 08 API 명세서

> 엔드포인트·요청·응답·에러 코드·격리 테스트 — **API 번호, 요청·응답, 에러 코드, X-xx, JSON 예시의 원본**

상태: 작성됨 (2026-11-22 · 최은정(eunjung01230)) — M1 설계 확정(2026-11-23, chagok-docs#46), 2026-11-23 D-60~D-63 반영(chagok-docs#65·#66), 2026-12-03 P1-보완 일괄 반영(55~61·11 필터·0.4 `CUSTOM_n`, chagok-docs#317·#314·#316·#315 ⑩). 확정 후 바꾸려면 `결정` 이슈 → 이 문서(표 + JSON 예시) + 13 changelog → 코드 PR
근거: 04 기능 명세, 07 ERD, 06 권한, M1 결정 A~D (13 changelog, chagok-docs#12), D-51~D-59 (13 changelog, 결정 이슈 `chagok-docs#20·#21·#22`), D-60~D-63 (계정·온보딩·약관·비활성 정비사 토큰·세부 정책, `chagok-docs#65`). 💡 = 제안값(M1 설계 확정 chagok-docs#46에서 P0-핵심 15건 확정, 💡 해제). ❓ = 결정 필요(문서 끝 목록)
계약 수준 (M1 결정 D): **P0-핵심(01~19)** 은 요청·응답·오류까지 구현 가능한 수준으로 확정. **P0-나머지(20~23, 36~42, 기존 API의 P0-나머지 확장)** 는 경로·메서드·책임·역할·격리·상태 전환·선행 DB 변경까지 확정하고 세부 JSON은 그 기능 착수 PR에서 확정(7장 첫 표). **P1(43~52 포함)** 은 8장 큰 모양만. **P1-보완(55~61, D-96)** 은 8.7~8.12에 요청·응답·오류·JSON까지. 단 계정·온보딩(03의 P1 필드, 24·26·32·35·51·52)과 계정 상태 확인(0.6)은 D-60~D-62로 요청·응답·오류·JSON까지 정했다(8.1).
담당 정비사(D-51) 단계 구분: **P0-핵심**은 DB 스키마(`reservation.assignee_staff_id`)만 있고 요청에 담당 필드가 없다. 서버가 토큰의 계정을 담당으로 채운다. **P0-나머지**부터 16·19 요청의 `assigneeId`, 12 요청의 `mechanicId`, API 36, 409 `MECHANIC_SLOT_CONFLICT`, X13이 생긴다. 응답의 `assignee`도 P0-나머지부터다(아래 예시 중 `assignee`가 있는 것은 P0-나머지 응답 기준). 04·15·17 예시는 P0-나머지 모양이다(`assignee` 포함, 목록 `phone`은 0.5대로 마스킹, chagok-docs#410). P0-핵심 구현과 프론트 Mock은 15·17에서 `assignee`를 뺀 모양을 썼다(`phone`은 마스킹 전). P0-나머지가 구현된 뒤(2026-11-27 develop)의 구현과 Mock은 `assignee`가 있고 목록 `phone`을 마스킹한 P0-나머지 모양이다(Mock 불일치는 chagok-frontend#106). 담당 정비사 입력(12·16·19·37)과 36의 "활성 사장·정비사" 중 **비활성 제외는 `staff.active`가 생기는 P1(V3)부터**다(07 4장·5.1, D-57). P0-나머지에서는 그 정비소의 사장·정비사이면 된다(X13).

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
| 목록 쪽 나누기 | `?page=0&size=20` (M1 설계 확정). 생략하면 page 0·size 20. size 최대 50 — 50을 넘으면 서버가 50으로 줄인다(`PageLimit`, 응답 `size`도 50). page 음수, size 0 이하, 숫자가 아닌 값은 400 `INVALID_INPUT`. 쪽 나누기를 쓰는 API는 05·11과 (P1) 48, (P2-E5) 74, (P2-E4) 75·82뿐 (예외: (P1-보완) 59·(P2-E1) 73 주소 검색은 응답에 같은 이름의 `page`·`size`·`totalElements`·`totalPages`를 쓰지만 `size`를 받지 않고 한 쪽 10건 고정이다, 8.11. 14는 전부, 15는 기간, 13·25는 `data`가 배열, 36은 `data.items`) |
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

`fieldErrors`는 `INVALID_INPUT`일 때만 채우고(예외: 사업자등록번호 중복 409 `CONFLICT`, 아래 D-104), 그 밖에는 빈 배열. 요청 본문을 읽을 수 없을 때(JSON 형식이 깨졌거나 값의 타입이 맞지 않음. 예: `reservedAt` 형식 오류, `version`이 숫자가 아님)는 400 `INVALID_INPUT`이고 어느 필드인지 알려 주지 않으므로 `fieldErrors`도 빈 배열이다. 「타입이 맞지 않음」에는 숫자·불리언 칸의 문자열(`"0"`, `"true"`, `""`), 문자열 칸의 숫자·불리언, 값 목록(0.4) 칸의 순번 숫자가 들어가며 서버는 바꿔 받지 않는다(chagok-backend#312 API-1). 날짜·일시·시각 칸의 빈 문자열 `""`은 값이 없는 것으로 보아 필수 칸이면 「필수 입력입니다.」 칸 오류다. `details`는 화면이 다음 행동을 안내하는 데 필요한 값만 담는다(`RESERVATION_ACTIVE_EXISTS`·`MECHANIC_SLOT_CONFLICT`, P1 50의 `HAS_ACTIVE_RESERVATION`의 `{ "reservationId": 3 }`, (P2-E4) `INSUFFICIENT_STOCK`의 `{ "partId": 5, "available": 2 }`). 그 밖에는 `null`(43·46·49의 `HAS_ACTIVE_RESERVATION`도 `null`).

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

`message`는 화면에 그대로 보여 줄 수 있는 한국어 문장. 405·406·415 같은 표준 예외와 요청 본문 상한 초과(0.1, D-97)도 `INVALID_INPUT`으로 감싸고, HTTP 상태도 원래 상태(405·406·413·415)가 아니라 **400**으로 보낸다(`GlobalExceptionHandler`가 코드의 상태를 쓰는 지금 동작, PM 확인 2026-12-03, chagok-docs#320 사후 리뷰). 406은 요청의 `Accept`로 응답 형식을 맞출 수 없을 때이며, 오류 응답은 `Accept`와 관계없이 JSON 공통 응답으로 나간다. 코드가 던진 `ResponseStatusException`은 상태를 지켜 401·403·404는 각각 `AUTH_REQUIRED`·`FORBIDDEN`·`NOT_FOUND`, 그 밖 4xx는 `INVALID_INPUT`, 5xx는 `INTERNAL_ERROR`로 감싼다. 서블릿 컨테이너가 `/error`로 넘기는 오류(보안 방화벽이 거부한 잘못된 경로 400, 431 등)도 같은 규칙으로 감싸고 `fieldErrors`는 빈 배열이다(이슈 chagok-backend#17, 구현 chagok-backend#130). 단, Tomcat이 `/error`로 넘기기 전에 거부하는 연결 단계 오류는 아래 「연결 단계 거부」의 예외다.

연결 단계 거부 (SEC-1, chagok-docs#410 PM 결정 3번 안 A): 요청 헤더 8KB 초과, 경로의 잘못된 문자(`%2F`·`%00` 등)처럼 Tomcat이 애플리케이션에 넘기기 전에 거부하는 요청은 공통 JSON이 아니라 **HTML 본문의 400**으로 나간다. 이 형식은 이번 릴리스의 알려진 한계이고, JSON으로 바꾸는 일(`ErrorReportValve`)은 운영 배포 전 후속이다(`docs/records/FOLLOWUP_후속개발항목.md` FU-14).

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

목록 응답(04·05·14·15)의 `phone`은 P0-나머지부터 서버가 마스킹한 값(`010-****-0001`, F-CUS-07). 상세 응답(07·09·17)과 문자 초안(28)의 `phone`은 전체 번호(D-40). 아래 목록 예시 중 14는 P0-핵심 기준(마스킹 전)이고, 04·05·15 예시는 P0-나머지 모양(마스킹 후)이다.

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

### 1.1 API별 상세 명세 파일 (`docs/08_api/`)

1장 목록의 API마다 요청·응답·권한·확인 순서·오류·JSON은 아래 하위 상세 명세에 있다. 하위 명세는 이 문서와 함께 공식 API 계약이고, 절 번호(2장~8장의 `8.13` 같은 번호)는 옮기기 전과 같다. 이 본문에는 모든 API 공통 규칙(0장), 전체 목록(1장), 단계 범위 요약(7.0), 요청·응답 요약(8장), 격리·인증 테스트(9장), 결정 필요(10장)를 둔다.

| 파일 | 영역 | 담는 API |
|---|---|---|
| [08-01_인증_계정_정비소관리.md](08_api/08-01_인증_계정_정비소관리.md) | 인증·계정·정비사·정비소 관리 | 로그인(01·02), 내 계정(03), 비밀번호·이용약관 동의(24·52), 정비사 계정(25·26·36·50·51), 서비스 관리자의 정비소 개설·조회·수정·정지·재개(31~35·53·54), 공공데이터 주소 검색·사업자 상태조회(59·60) |
| [08-02_홈_브리핑_운영분석.md](08_api/08-02_홈_브리핑_운영분석.md) | 홈·운영 브리핑·운영 분석 | 홈(04), 신규·재방문 고객 집계(30), 운영 브리핑(57), 운영 분석(58, P2-E2·E3 확장 포함) |
| [08-03_고객_차량.md](08_api/08-03_고객_차량.md) | 고객·차량 | 고객 검색·등록·상세·수정(05~07·22), 차량 추가·정보·수정·목록(08·09·23·74), 비활성화·삭제(43~47), 보관 기간 경과·익명화(48·49), 차종 추천(61), 동의 이력(66) |
| [08-04_정비기록_항목.md](08_api/08-04_정비기록_항목.md) | 정비 기록·항목 | 항목 상태·저장 전 미리보기(10), 방문 단위 이력·방문 한 건(11·55), 방문·정비 기록 저장(12), 정비 기록 수정·이력(37·38), 정비 항목 조회·수정·추가(13·27·56) |
| [08-05_재점검_연락_문자템플릿.md](08_api/08-05_재점검_연락_문자템플릿.md) | 재점검 대상·연락·문자 템플릿 | 재점검 대상 목록(14), 문자 초안·연락 결과 기록(28·29), 문자 템플릿(62~65) |
| [08-06_예약.md](08_api/08-06_예약.md) | 예약 | 예약 기간 조회·등록·상세 패널·방문 완료·변경·취소·노쇼(15~21), 방문 접수·지난 예약 정정·예약 이력·월 요약(39~42), 예약 상태 변경 요약 |
| [08-07_부품재고.md](08_api/08-07_부품재고.md) | 부품 재고 (P2-E4) | 부품 목록·상세·등록·수정·사용 안 함·다시 쓰기·입출고·이동 이력(75~82), 정비 사용 부품(12 `parts`·83·84) |
| [08-08_사업장정보_운영시간.md](08_api/08-08_사업장정보_운영시간.md) | 사업장정보·운영시간 (P2-E1) | 사업장정보 조회·저장(67·68), 운영시간 조회·저장(69·70), 임시 휴무 추가·삭제(71·72), 사장용 주소 검색(73) |

옛 절 번호 → 파일: 2장 → 08-01 · 3장 → 08-02 · 4장(05~09·74) → 08-03, 4장(10~13) → 08-04 · 5장 → 08-05 · 6장 → 08-06 · 7장 22·23 → 08-03 · 7.1 36 → 08-01, 37·38 → 08-04, 39~42 → 08-06 · 8.1·8.11 → 08-01 · 8.2·8.9·8.10 → 08-02 · 8.3·8.15 → 08-05 · 8.4·8.5·8.12·8.16 → 08-03 · 8.6~8.8 → 08-04 · 8.13 → 08-07 · 8.14 → 08-08 (2026-12-08 분리).

---

## 7. P0-나머지 확정 범위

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

### 7.1 신규 API 36~42 요약 (D-51~D-55, 상세 JSON은 각 기능 착수 PR)


공통: 정비소 API라 토큰의 `shop_id`만 쓰고, 서비스 관리자 토큰은 403(X16). 남의 정비소 id는 404(X14).

36은 [08-01](08_api/08-01_인증_계정_정비소관리.md), 37·38은 [08-04](08_api/08-04_정비기록_항목.md), 39~42는 [08-06](08_api/08-06_예약.md)에 있다. 22·23은 [08-03](08_api/08-03_고객_차량.md).

## 8. P1 이후 API 요청·응답 요약 (P1·P1-보완·P2)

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
| 53 | — | `{ shopId, name, phone, brn, shopAddress, version }` | 정비소 정보 조회 (F-ADM-01, 서비스 관리자). 상세 8.1 |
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
