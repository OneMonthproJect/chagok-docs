# 후속 개발 항목

> 이번 릴리스(M4 기능 동결 2026-12-08 13:00, 코드 동결 2026-12-08 17:43)에 넣지 않고 후속으로 넘기는 개발·안정화·문서·설정 항목을 한곳에 모은다. 자세한 과정은 각 「근거」 링크를 본다. 이 문서는 **목록**이다. 착수 승인이 아니다.

상태: 작성 중 — 2026-12-08 첫 정리(chagok-docs#336), 코드 동결 뒤 잔여 항목 통합(chagok-docs#410, FU-12~FU-17). 항목을 시작하거나 끝내면 그 PR에서 이 표의 「상태」를 고친다.
기준 시점: develop — chagok-docs `2efb582` · chagok-backend `bd2a2b5` · chagok-frontend `15ce8b5` (2026-12-08 12시 무렵). FU-12~FU-17은 **코드 동결 SHA** chagok-backend `4fcb0ee` · chagok-frontend `309519c` · chagok-docs `ea2a12b` 기준([동결 선언](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7511309005)).
승인: 동결 뒤 진행 원칙 1~12는 PM이 승인했다([chagok-docs#315 PM 승인](https://github.com/OneMonthproJect/chagok-docs/issues/315), 2026-12-08 11:54 KST). 동결 뒤에는 새 기능·기능 확장 없이 정식 통합검증 → 결함 수정 → 재검증 → 전체 회귀만 한다.

## 0. 읽는 법

- 범위는 00이 정한다. P2·Non-goal 항목은 00·13에 결정이 있어야 착수한다(D-70).
- 기능 동결 뒤에는 **결함 수정·안정화만** `fix/` 브랜치로 한다. 새 기능·기능 확장은 이 문서에 남겨 두고 다음 개발 단계에서 정한다.
- 등급(L0~L3)은 `ai-rules.md` 「작업 등급」 기준의 예상치다. 착수할 때 다시 판정한다.
- 「승인 대기」 항목의 PR은 임의로 닫지 않는다. 반영할지는 PM과 형상관리자가 정하고, 동결 뒤 반영 예외(CONTRIBUTING 9장 「동결 뒤 `fix/`·`docs/`만」과 `chore/` 브랜치) 여부를 함께 적는다(#315 PM 승인).
- 「후속」은 이번 안정화 단계에서 하지 않는다는 뜻이 아니다. 정식 통합검증·독립 코드 리뷰에서 결함으로 확인되면 승인을 받아 이번 단계에서 `fix/`로 고칠 수 있다.

## 1. 요약

| ID | 항목 | 레포 | 예상 등급 | 상태 |
|---|---|---|---|---|
| FU-01 | P2-E4 재고 2단계(호환 부품·신청·발주·수량 분석) | backend·frontend·docs | L2~L3 | 후속 이관 확정 (D-108) |
| FU-02 | 로그인 01·02 BCrypt가 DB 커넥션을 쥔 채 실행됨 | backend | L3 | 착수 조건 미충족 |
| FU-03 | E4 사후 리뷰 minor 4건과 참고 2건 | backend | L2 | 후속 |
| FU-04 | 요청 중 입력 잠금 남은 곳·포커스 복귀 | frontend | L1 | 후속 |
| FU-05 | chagok-frontend#163 CodeRabbit 미룸 16건·재확인 미검증 1건 | frontend | L1 | 수정함 2 / 이미 반영 1 / 미룸 16 / 재확인 미검증 1 — 스레드 20건 답글·Resolve 끝(형상관리자, 2026-12-09). 미검증 1건은 화면에서 확인 |
| FU-06 | 08 8.3 API 28 응답 예시 `text` 형식 | docs | L1 | 후속 |
| FU-07 | 프론트 개선 2회차 문서 반영, D-91 ⑤ 결정 | docs | L2 | 진행 중 (열어 둠) |
| FU-08 | 01~12 문서·구현 전수 대조 문서 PR 4건 | docs | L1~L2 | 2건 머지(#396·#399), 2건 최종 문서 단계까지 열어 둠 |
| FU-09 | labeler 워크플로 복구 | 세 레포 | L3 | **완료** — develop 머지(docs `46b7788` · backend `eb48ed0` · frontend `26024ea`) |
| FU-10 | `settings.json` PowerShell 도구용 deny·ask | 세 레포 | L3 | **완료** — develop 머지(docs `d8b7ee1` · backend `5a3418e` · frontend `7aa6d4d`). 남은 훅 검토는 FU-11 |
| FU-11 | `settings.json` 남은 우회 위험·PreToolUse 훅 검토 (chagok-docs#177·#178 잔여 통합) | 세 레포 | L3 | 후속 — 릴리스 차단 아님. 이슈 #177·#178은 이관 기록 뒤 닫음 |
| FU-12 | API 12 요청 키(`requestKey`)·V13 `visit_request_key`·프론트 연동 (D11) | backend·frontend·docs | L3 | **후속 이관 — [PM 승인 #7513190916](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7513190916)**(기존 「동결 예외로 포함」을 이관으로 바꿈). 설계 확정, 코드 0. 운영 배포 전 필수 |
| FU-13 | 토큰 shopId·role과 DB 대조 (B2-2 F1) | backend·docs | L3 | **후속 이관 — [PM 승인 #7513190916](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7513190916)**(기존 「이번 릴리스 포함」을 이관으로 바꿈). 설계 확정, 코드 0. 운영 배포 전 필수 |
| FU-14 | 운영 배포 전 보안·인프라 (F3 토큰 무효화, SEC-1 B, SEC-2·SEC-3, HTTPS, Flyway 미래 버전 차단, F2) | backend·infra·docs | L3 | 후속 — 결정된 것은 D-106 ⑦·#410 PM 결정 그대로. **운영 배포 전 필수**(SEC-1 B·SEC-2·F2는 권장) |
| FU-15 | 동시성 심화 검증 (전체 규모·혼합 부하·변이 검출력·재현 안 된 교착 후보) | backend | — (검증) | 동결 뒤 RC SHA 기준 실행 승인됨(#410 #7509023649) — 미실행 |
| FU-16 | 교착 1213·잠금 대기 초과 1205 응답 500 → 409 | backend·docs | L2 | 후속 결정 — 이번 릴리스는 500 유지(PM 9(a7) 안 A) |
| FU-17 | 릴리스 후보 확정·형상관리 잔여 (CodeRabbit·D6·SHA 고정·BE#316 독립 리뷰·성능 D) | 세 레포 | L3 | 릴리스 전 필수 — 형상관리자 담당 |
| FU-18 | 릴리스 PR chagok-frontend#163 추가 검토 minor·확인 사항 4건 (errorReporter 출처 검사·필수 검사 목록·labeler Dependabot·`Retry-After`) | frontend·형상관리·docs | L1 | 후속 — 릴리스 차단 아님, 코드 수정은 동결 해제 뒤 |

## 2. 기능 (범위 이관)

### FU-01 P2-E4 재고 2단계

| 항목 | 내용 |
|---|---|
| 내용 | 호환 부품, 부품 신청, 발주, 수량 분석 |
| 이번 릴리스에 들어간 것 | 재고 1단계(API 75~82)와 정비 사용 차감(12 `parts`·83·84). 08·07 반영은 chagok-docs#400·#407 |
| 결정 | **D-108** (PM 승인 2026-12-08 11:29 KST, chagok-docs#397 「결정 결과」). 이번 릴리스와 M4 동결 범위에서 뺀다. 85 이후 API 번호·표·V번호·화면은 지금 예약하거나 만들지 않는다. 1~5번 선택지는 정하지 않은 채 후속 착수 때 다시 결정하고, 외부 주문·결제·자동 발주·금액 제외(D-98·D-101 ②)는 그대로다. 00 반영: develop 00 P2-E4 행, 문서 PR chagok-docs#408 |
| 남은 확인 | chagok-backend#235·chagok-frontend#223: 1단계와 정비 사용 차감 완료, 2단계 후속 이관을 이슈에 기록한 뒤 형상관리자와 합의해 닫는다 |
| 착수 조건 | 다음 개발 단계에서 chagok-docs#397 결정 1~n을 다시 연다 |
| 근거 | chagok-docs#397 · chagok-backend#235 · chagok-frontend#223 · chagok-docs#336(dyk816 E4 사후 리뷰) |

## 3. 결함·안정화 후보

### FU-02 로그인 BCrypt와 DB 커넥션 (chagok-backend#289 (b))

| 항목 | 내용 |
|---|---|
| 증상 | 01·02 로그인에서 BCrypt 비교가 DB 커넥션을 쥔 채 실행된다. 동시 로그인이 몰리면 커넥션 풀이 고갈될 수 있다 |
| 해결된 부분 | (a) 68 사업장정보 저장은 chagok-backend#306(D-107 ④, `bd2a2b5`)이 국세청 상태조회를 트랜잭션 밖으로 옮겨 해결했다. 다른 사용자 응답이 1,558ms에서 11ms로 줄었다 |
| 착수 조건 | 이슈 본문의 조건(풀 고갈이 실제로 문제가 될 때). 인증이 걸린 L3라 `fix/` 브랜치에서 L3 계획을 먼저 승인받는다 |
| 시작점 | chagok-backend#289의 dyk816 조사 메모 |

### FU-03 E4 사후 리뷰 minor (dyk816, 2026-12-08)

대상 PR은 chagok-backend#247·#254·#255·#263·#286이다. 리뷰 결론은 blocker 0이다. 아래는 모두 선택 후속이다.

| # | 내용 | 위치 |
|---|---|---|
| 1 | 12는 `parts` 형식 400을 84처럼 먼저 검사하지 않는다. 데이터는 롤백되어 안전하다 | `MaintenanceService.java` 141~144행과 492행 비교 |
| 2 | `oppositeOrderParts_noDeadlock`은 시작 시각만 맞춰서 결과가 비결정적이다. 잠금 순서 자체는 `PartUsageServiceTest`와 `OrderByIdAsc` 쿼리가 증명한다 | backend 시험 |
| 3 | chagok-backend#286의 「반드시 겹침」 시험은 1초 대기 방식이다. 대기 중인지 확인하는 단언이 없고, 잠금을 빼 보는 변이 확인을 하지 못했다 | backend 시험 |
| 4 | 12·84에서 99,999.99를 넘으면 나오는 오류의 칸 이름 `parts`가 계약에 없다 | 08 12·84 |
| 참고 | 12는 요청마다 새 `visitKey`를 만들어 비멱등이다. 응답을 받지 못하고 재시도하면 `STOCK`이 두 번 차감될 수 있다(프론트는 S-07 확인을 안내함). 락 타임아웃·교착은 전용 처리가 없어 500으로 나간다 → 요청 키는 **FU-12**, 교착 응답은 **FU-16**으로 옮겨 관리한다 | 12, 공통 오류 처리 |

근거: chagok-docs#336 dyk816 「E4 재고 사후 리뷰」 댓글.

### FU-04 요청 중 입력 잠금 — 남은 곳

chagok-frontend#312(정비소 개설·정비사 재발급 입력 잠금) 리뷰의 비차단 지적이다(dyk816).

| # | 내용 |
|---|---|
| 1 | 「정비사 추가」 폼(API 26)도 요청 중에 칸이 잠기지 않는다. 같은 방식(`disabled={pending}`)과 회귀 시험으로 고친다 |
| 2 | 정비소 개설 폼에서 입력 칸에 커서를 둔 채 Enter로 제출하면, 그 칸이 잠기면서 포커스가 `body`로 빠진다. 실패해 칸이 다시 열려도 포커스가 돌아오지 않는다(키보드 사용자 불편) |

### FU-05 chagok-frontend#163 CodeRabbit 미해결 지적

20건 모두 Minor이고 머지를 막는 것은 0건이다(D-47). 2026-12-08 릴리스 PR에서 CodeRabbit 전체 리뷰를 다시 부르면 PR 파일 수 한도(300개)로 실행되지 않는다(backend 548·frontend 518개). 미실행을 통과로 적지 않고, 독립 전체 코드 리뷰·정식 통합검증·사람의 교차 승인으로 보완한다. 아래 미룸·재확인 항목도 그 리뷰에서 다시 본다. 분류는 수정함 2(chagok-frontend#312), 이미 반영 1(chagok-frontend#295), 미룸 16, 재확인 미검증 1, 반영 안 함 0이다(2026-12-09 갱신: 재확인 5건 중 4건을 develop 코드로 다시 보고 미룸으로 옮겼다). 스레드별 답글은 형상관리자가 달았고 `HomePage.jsx` 1건만 「재확인 못 함(미검증)」으로 남긴다. 처리 기록은 [CodeRabbit 리뷰 기록](DEV_REVIEW_CodeRabbit.md)에 남긴다.

**미룸 16건** (파일 경로는 chagok-frontend 루트 기준, 번호는 분류표 번호)

| # | 파일 | 지적 요약 | 미룬 이유 |
|---|---|---|---|
| 1 | `src/app/RequireAuth.jsx` | 최초 인증 확인 중(`status === 'loading'`)에는 안내 없이 빈 화면 | 표시만의 문제, 업무 화면은 숨겨짐(#7 `RequireRole`과 같은 이유). 오류·재시도 화면(`MeLoadError`)은 있다 |
| 2 | `src/features/contact/components/MessageDraftDialog.jsx` | 모달이 열린 채 고객이 바뀌면 이전 초안이 남음 | 같은 차량의 고객이 서버에서 바뀌는 드문 경우 |
| 3 | `src/features/customer/useLifecycleAction.ts` | 삭제 성공 콜백이 이미 떠난 화면을 목록으로 되돌림 | 요청 중 이동하는 경계 사례 |
| 4 | `src/features/home/components/CustomerStatsCard.jsx` | 자정이 지나도 「이번 달」 기간이 바뀌지 않음 | 홈을 켜 둔 채 월이 바뀌는 경우(#288 자정 갱신 계열) |
| 5 | `src/features/home/components/CustomerStatsCard.jsx` | 같은 기간으로 다시 조회해도 요청이 가지 않음(`apply`가 `setPeriod`만 호출) | 조회 실패 안내의 [다시 시도](`onRetry`)로 우회할 수 있는 경계 사례 |
| 6 | `src/pages/S10/ShopAdminPage.jsx` | 결과를 알 수 없다는 안내에 재조회 버튼이 없음 | 문구 안내가 있고 새로고침으로 확인 가능 |
| 7 | `src/app/RequireRole.jsx` | 권한 조회 중 빈 화면 | 표시만의 문제, 업무 화면은 숨겨짐 |
| 9 | `src/features/admin/components/ShopInfoEditDialog.jsx` | 조회 뒤 Modal이 새로 생겨 닫을 때 초점이 원래 수정 버튼으로 돌아가지 않음 | 접근성만의 문제, 기능·데이터 영향 없음 |
| 10 | `src/features/auth/components/PasswordChangeStep.jsx` | 다시 짧게 입력하면 오류 문구가 나오지 않음 | 제출할 때 서버 검증(08)이 막음 |
| 11 | `src/features/customer/lifecycleFlow.ts` | 차량 상태 변경 실패 때 서버 사유가 가려짐 | 고정 문구가 표시되고 동작은 막힘 |
| 12 | `src/features/home/components/MorningAlertSettings.jsx` | 저장 실패 뒤 시각을 바꾸면 켜짐이 꺼질 수 있음 | 브라우저 저장소 쓰기 실패라는 드문 경우 |
| 13 | `src/features/maintenance/components/ItemCycleSettings.jsx` | 이전 요청의 칸 오류가 고친 입력에 표시됨 | 요청 중 수정하는 경계 사례(FU-04와 같은 계열) |
| 14 | `src/features/maintenance/mocks/index.ts` | Mock에서 연속 PATCH가 이전 값을 되돌림 | Mock만 해당, 실서버 영향 없음 |
| 16 | `src/pages/S02/HomePage.jsx` | 월 보기에서 오늘 예약을 저장해도 오늘 목록 패널이 열리지 않음 | 저장은 성공하고 캘린더·요약은 다시 불러온다. 화면에서 직접 확인하지는 않았다 |
| 18 | `src/pages/S07/VehicleDetailPage.jsx` | 차량이 바뀌어도 이전 수명주기 안내가 남음 | 표시만의 문제 |
| 20 | `src/shared/ui/minFontSize.test.js` | `!important`가 붙은 글자 크기를 검사하지 않음 | 시험 보강, 동작 영향 없음 |

**재확인 미검증 1건**(#17 `src/pages/S02/HomePage.jsx`, 오늘 목록이 열린 채 날짜를 이동하면 키보드 초점이 사라짐): 지적 뒤 `selectMonthDate`가 바뀌었으나 초점이 유지되는지 코드로도 화면으로도 확인하지 못했다. **수정했다고 보지 않는다.** 스레드는 「재확인 못 함(미검증)」 답글을 달고 닫았다. 키보드로 월 보기 패널에서 날짜를 이동해 초점이 남는지 화면에서 확인한다. 이전 「재확인 5건」 중 나머지 4건(#1·#5·#9·#16)은 develop(`375180c`) 코드에서 지적이 그대로임을 확인해 위 미룸으로 옮겼다.

## 4. 문서

### FU-06 08 8.3 API 28 응답 예시

28 응답 예시의 `text`가 지금 기본 문장 형식(62·65 예시)과 다르다. chagok-docs#407에서는 범위 밖이라 고치지 않았다(같은 PR 본문, pr-reviewer minor-3). 최종 문서 단계에서 코드 기준으로 맞춘다.

### FU-07 프론트 개선 2회차 문서 반영·D-91 ⑤

- chagok-docs#374: chagok-frontend#298에서 바뀐 것(CI 예외 D 번호, 11 기술스택, 09 오류 화면, GUIDE CI)을 문서에 반영한다.
- chagok-docs#364: 조회 결과를 화면 사이에 다시 쓰고 같은 GET을 합칠지 정한다(D-91 ⑤, CONVENTIONS 7장). 결정 결과는 chagok-docs#374가 CONVENTIONS 7장에 옮긴다.
- 두 이슈는 실제로 끝날 때까지 열어 둔다.

### FU-08 01~12 문서 전수 대조 (chagok-docs#195)

chagok-docs#396(공식 문서 완결성 1차)·#399(ai-rules P2 예외 원문 위치)는 2026-12-08 develop에 머지됐다(PM). #394(08 도메인별 하위 명세 분리)·#398(STARTER 재작성)과 chagok-docs#195는 최종 문서 단계까지 열어 둔다. main 병합 뒤 최종 문서를 고칠 때 함께 정리한다.

## 5. 설정·CI

### FU-09 labeler 복구

| 항목 | 내용 |
|---|---|
| 증상 | 세 레포 `labeler` 워크플로가 `startup_failure`다. `pull_request_target`이 기본으로 막힌 뒤(2026-12-02~) 생긴 문제다. 필수 검사는 아니다 |
| PR | chagok-docs#403 · chagok-backend#308 · chagok-frontend#308 (모두 develop 머지) |
| 이슈 | chagok-docs#402 · chagok-backend#307 · chagok-frontend#307 |
| 상태 | **완료**(2026-12-08). 형상관리자가 세 PR을 develop에 머지했다: chagok-docs#403 `46b7788` · chagok-backend#308 `eb48ed0` · chagok-frontend#308 `26024ea`. 이슈 chagok-docs#402 · chagok-backend#307 · chagok-frontend#307 닫힘 |

### FU-10 PowerShell 도구용 deny·ask

| 항목 | 내용 |
|---|---|
| 내용 | `.claude/settings.json`에 PowerShell 도구용 deny·ask 패턴을 추가하고, GUIDE 19.1을 실제 동작에 맞춘다 |
| PR | chagok-docs#404 · chagok-backend#309 · chagok-frontend#310 (모두 develop 머지) |
| 이슈 | chagok-docs#178 |
| 상태 | **완료**(2026-12-08). chagok-docs#404 `d8b7ee1` · chagok-backend#309 `5a3418e` · chagok-frontend#310 `7aa6d4d` develop 머지. chagok-docs#178은 열려 있고, 남은 훅 검토는 FU-11(chagok-docs#177)에서 본다 |

### FU-11 PreToolUse 훅 검토

| 칸 | 내용 |
|---|---|
| 1. ID·제목 | FU-11 · `settings.json`(deny·ask)으로 막지 못하는 우회 위험과 PreToolUse 훅 검토 |
| 2. 관련 이슈·PR | chagok-docs#177(#145 안 B) · chagok-docs#178(안 A, FU-10) · 시험 기록 #178 #7501439326·#7501978070(eunjung01230), #177 [#7508138605](https://github.com/OneMonthproJect/chagok-docs/issues/177#issuecomment-7508138605)(dyk816 2026-12-08 잔여 위험 정리) · PM D2(CFG-5 이관, #410) · D6(#410 PM 결정 3장) |
| 3. 현재 상태 | FU-10(PowerShell deny·ask)은 세 레포 develop에 머지됐다. 훅은 만들지 않았다. 비파괴 시험 결과: `cmd /c`·`Start-Process`·`bash -c` 우회는 막히지 않고 **사람 확인(ask)** 에서 걸린다 |
| 4. 이관 사유 | 코드 동결·프로젝트 종료를 우선한다. 클라이언트 쪽 AI 실수 방지 규칙이라 앱 기능·데이터에 영향이 없다. 근본 방어는 서버 쪽 develop 보호(D6)이고, PM이 RC SHA 확정 뒤 적용으로 결정했다(FU-17 ④) |
| 5. 영향·잔여 위험 | ① 간접 실행(`cmd /c`·`Start-Process`·`bash -c`·개인 래퍼)은 확인을 누르면 실행된다 ② `gh api -f/-F/--input` POST(`-X` 없음)는 막지 않는다(CFG-5) ③ `git -C <경로> push`는 deny가 아니다 ④ PowerShell 쓰기(`Set-Content` 등)가 코드 레포 `.claude/rules·skills·agents`의 `Edit` deny를 우회하는지, PowerShell `Get-Content .env`가 막히는지 **미검증**(시험 하네스의 경로 검사가 먼저 막음) ⑤ 구버전 CLI의 `PowerShell(…)` 규칙 처리 미확인 ⑥ PR 본문 AI 표기를 pr-check 밖 경로로 우회하는 경우 미시험 ⑦ develop 서버 보호가 없어 로컬 규칙을 우회하면 그대로 push된다(D6 적용 전까지) |
| 6. 우선순위·심각도 | 우선순위 중간 · 심각도 낮음(사람 확인·리뷰·CI가 함께 막음, ⑦은 D6로 해소) |
| 7. 구현 방향 | ① PreToolUse 훅으로 git 앞 옵션을 벗긴 판정, push 대상(인자 없는 push·refspec), `gh api` 메서드·mutation 판정, Bash 비밀 파일 토큰 deny ② 훅 실패는 「결정 없음」으로 두고 훅 스크립트 자체를 보호 대상으로 ③ 위 ④를 허용 작업 폴더 안 격리 저장소에서 재시험 ④ CFG-5 결정 ⑤ 간접 실행 한계는 문서화 |
| 8. 승인·담당 | 형상관리 dyk816(L3), 남는 위험 수용은 PM |
| 9. 완료 기준 | 정상 명령(`git -C x log·status·fetch`, `git switch -c`, 읽기 `gh api`·graphql, `git config user.name` 읽기)이 막히지 않음 · 위 ①~⑥ 각각 차단·확인·한계 문서화 중 하나로 판정 · 비파괴 시험 표 |
| 10. 운영 배포 전 필수 | 아니오(⑦ D6 적용은 FU-17에서 릴리스 전 필수) |

- #178의 남은 일 중 A-0(팀원 환경 확인)은 5명 중 4명이 응답했고 softy20은 응답하지 않았다. 응답한 환경에서 PowerShell 도구 사용이 확인돼 FU-10을 만들었으므로 결과는 바뀌지 않는다. 13 changelog는 settings 변경을 기록하지 않는 관행(기록 없음)이라 대상이 아니다.
- main 릴리스 뒤 `update-workspace.sh` 재실행과 팀 공지는 FU-17 ⑧이다.

## 6. 코드 동결 뒤 잔여 항목 (2026-12-08 통합)

M4 코드 동결(2026-12-08 17:43) 뒤 남은 개발·검증·운영 준비 항목을 한곳에 모았다. **이미 완료한 것은 여기에 다시 적지 않는다.** 완료분은 [동결 선언](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7511309005)에 있다.
- 2회차 결함 수정: chagok-backend#317·#318, chagok-frontend#316·#317, chagok-docs#411·#412
- 3회차 회귀 0건
- DL-1 교착 수정(잠금 순서)

새 이슈를 미리 만들지 않는다. 착수할 때 이 절을 근거로 이슈를 만든다.

### FU-12 API 12 요청 키·V13·프론트 연동 (D11)

| 칸 | 내용 |
|---|---|
| 1. ID·제목 | FU-12 · 정비 저장(12) 멱등 요청 키 `requestKey` + 새 표 `visit_request_key`(V13) + 프론트 같은 키 재사용 |
| 2. 관련 이슈·PR | 계약 요청 chagok-docs#410 [#7508043123 1장](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7508043123)(12개 항목) · 계약 확정 [PM 결정 #7508926347 2장 1번](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7508926347)·조건 #7507119507 · 결함 FE3-3(2회차) · 프론트 완화 chagok-frontend#316 · FU-03 참고 행 · 대표 이슈 chagok-backend#312·chagok-frontend#315 |
| 3. 현재 상태 | **계약은 PM이 확정했다(12개 항목). 코드·문서 변경은 0이다.** 2026-12-08 설계 조사까지 하고 멈췄다. 커밋·PR은 없다. 빈 브랜치는 지웠다 |
| 4. 이관 사유 | 새 표(V13)와 docs·BE·FE 세 PR이 함께 바뀌고 L3 DB 리뷰·빈 DB 설치·동시성 시험이 필요하다. 프로젝트 종료(코드 동결·최종 릴리스)를 우선해 이번 릴리스에서 뺀다 — [PM 승인 #7513190916](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7513190916)(요청 [#7513145200](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7513145200)) |
| 5. 영향·잔여 위험 | 12는 요청마다 새 `visitKey`를 만든다(비멱등). 저장이 서버에서 끝난 뒤 응답만 끊긴 상태에서 사용자가 확인 대화상자의 「그래도 저장」을 고르면 `STOCK` 재고가 두 번 빠질 수 있다(FE3-3 알려진 한계, 3회차에서 27→26 재현). 이때 같은 방문 기록도 두 번 생긴다.<br>FE#316으로 자동 재전송은 없다. 응답이 없으면 11로 저장 여부를 먼저 보여 주고, 다시 저장하려면 확인 대화상자를 거친다. 잘못 빠진 재고는 81 입고로 바로잡을 수 있다.<br>**방문 기록 중복·재고 이중 차감(데이터 정합성)은 남는다.** 다른 정비소 노출은 없다 |
| 6. 우선순위·심각도 | 우선순위 **높음** · 심각도 **중간**(데이터 정합성, 사용자가 확인한 뒤에만 생김) |
| 7. 구현 방향 | PM 확정 12개 항목 그대로 구현한다.<br>• 처리 순서(`saveVisit` 트랜잭션 안): 차량 소유 404 → 키 형식 400(서비스에서 확인, DTO `@Pattern`을 쓰면 404보다 먼저 나와 순서가 어긋남) → `(shop_id, request_key)` 조회 → 해시가 같으면 처음 결과 200, 다르면 409 `CONFLICT`(`fieldErrors` `requestKey`) → 키가 없으면 지금 흐름 + 기록 저장 직전에 키 행 `saveAndFlush`<br>• 동시 요청: 트랜잭션 없는 얇은 빈이 UNIQUE 위반(V13 제약 이름)을 잡아 새 읽기 트랜잭션에서 다시 조회한다. 판정 방식은 `MessageTemplateService.isFirstSaveRace`와 같다. `saveVisit`에 `NOT_SUPPORTED`는 쓰지 않는다(바깥 트랜잭션 시험이 깨짐)<br>• 해시: 경로 `vehicleId` + `requestKey`를 뺀 DTO를 Jackson으로 직렬화한 값의 SHA-256<br>• 영향 파일: `VisitSaveRequest`·`VisitSaveController`·`MaintenanceService` 생성자. 직접 생성하는 시험 4개(`MaintenanceEditServiceTest`·`MaintenanceSaveServiceTest`·`MaintenanceServiceTest`·`VisitPartsServiceTest`)도 함께 고친다<br>• 문서: 08-04 12(요청·오류, 「`visitKey`는 요청마다 새로」 문장), 08-07 「비멱등」 문장, 07 새 표·격리 I-xx·V13, 13<br>• 프론트: 저장 시도마다 UUID 1개를 만들고, 응답 없음 뒤 다시 저장하면 같은 키를 쓴다. `types.ts`·`api.ts`·mocks는 08과 같게 |
| ❓ 착수 전 결정 | ① 고객·차량이 비활성이 된 뒤 같은 키로 다시 보내면 처음 결과 200인가, 409 `INVALID_STATUS_TRANSITION`인가 ② 해시를 서버가 읽은 값 기준으로 낸다는 것(`4.5`와 `4.50`을 같은 값으로 봄)을 08에 적을지 ③ 07 격리 I-xx 번호 |
| 8. 승인·담당 | 계약은 PM 승인됨. V13은 **softy20 L3(DB) 리뷰**, 형상관리 dyk816. 구현은 eunjung01230(대표 이슈 담당) |
| 9. 완료 기준 | 같은 키 재시도에서 방문 1건·재고 1회 차감(28→27) · 같은 키 + 다른 내용 409, 저장 0 · 다른 정비소 같은 키 무관 · 동시 2요청에서 하나만 저장 · 400·404·409 실패 뒤 키 없음 · 키 생략 시 지금과 같음 · 400과 404 순서 · 빈 DB V1~V13 설치와 재실행 validate · `DbStudyMigrationTest`·`V1InitMigrationTest` 반영 · FE 같은 키 재사용 시험 · 2회차 FE3-3 재현 시나리오 PASS |
| 10. 운영 배포 전 필수 | **예** |

### FU-13 토큰 shopId·role과 DB 대조 (B2-2 F1)

| 칸 | 내용 |
|---|---|
| 1. ID·제목 | FU-13 · 인증 필터에서 토큰의 shopId·role을 staff 행과 비교해, 다르면 401 `AUTH_REQUIRED` |
| 2. 관련 이슈·PR | 요청 chagok-docs#410 #7507336466·[#7508043123 2장](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7508043123) · [PM 결정 #7508926347 2장 2번](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7508926347)(이번 릴리스 포함 승인 → 이관 요청) · 결함 B2-3 · 대표 이슈 chagok-backend#312 |
| 3. 현재 상태 | **설계는 끝났고 코드·문서 변경은 0이다.** 2026-12-08 조사까지 하고 멈췄다. 커밋·PR은 없다 |
| 4. 이관 사유 | 인증 L3 변경이라 401·403·EndpointGuardTest·A4 권한·격리 전체 재실행이 필요하다. 프로젝트 종료를 우선해 이번 릴리스에서 뺀다 — [PM 승인 #7513190916](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7513190916)(요청 [#7513145200](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7513145200)) |
| 5. 영향·잔여 위험 | 정상 운영에서는 토큰 값과 DB 값이 언제나 같아 영향이 없다.<br>위험이 생기는 조건: ① DB 복원·롤백 뒤 같은 staff id가 다른 정비소·역할의 직원에게 다시 쓰임 ② 역할 강등·소속 변경이 옛 토큰에 반영되지 않음(B2-3).<br>①은 GUIDE 06(chagok-docs#411)의 「복원 뒤 `JWT_SECRET` 교체」가 옛 토큰을 모두 401로 만들어 막는다. ②는 지금 역할·소속을 바꾸는 API가 없어 생기지 않는다.<br>3회차 A4: 권한 336칸 우회 0, 위조·만료·`alg:none` 토큰 401 |
| 6. 우선순위·심각도 | 우선순위 **높음** · 심각도 **중간**(조건부, 인증) |
| 7. 구현 방향 | 추가 쿼리 없음.<br>• `AccountStatusService.read`가 이미 읽는 staff 행으로 비교한다. 인자를 `AccountStatusReader.read(long)`에서 `read(LoginStaff)`로 바꾸고, `AccountStatusFilter`도 그에 맞춘다<br>• `AccountStatusService`: 행 없음 확인 직후, 정비소 조회 전에 `shopId`·`role`이 다르면 `NOT_FOUND`(→ 401 `AUTH_REQUIRED`). 정지 → 비활성 → 임시 비밀번호 → 약관 → 사업장정보 순서는 그대로다<br>• 새 ErrorCode는 만들지 않는다. 로그에 토큰을 남기지 않는다<br>• 문서: 08 0.6 1번, 11 3.3.1, 13 |
| ❓ 착수 전 결정 | ① 불일치 401의 감사 로그를 `STATUS_BLOCKED/AUTH_REQUIRED`로 묶을지(추천: 묶음, 새 값 없음) ② 11 3.3.1 `AccountStatus` 목록에 빠진 `SHOP_SUSPENDED`·`SHOP_PROFILE_REQUIRED`(B2-10)를 함께 고칠지 |
| 8. 승인·담당 | PM 승인됨(포함 → 이관도 [PM 승인 #7513190916](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7513190916)). **인증 L3 리뷰**(작성자가 아닌 사람), 형상관리 dyk816 |
| 9. 완료 기준 | `AccountStatusServiceTest`(shopId·role 불일치 → `NOT_FOUND`, 정지·비활성보다 먼저) · `AccountStatusFilterTest` · `AccountStatusDbTest` · `AccountFlowDbTest`(정상 200, 다른 정비소 토큰 401, 역할 바꾼 토큰 401, staff id 재사용 뒤 03·04·05 401) · EndpointGuardTest · A4 t1·t3·t5·t6 재실행 회귀 0 |
| 10. 운영 배포 전 필수 | **예** |

### FU-14 운영 배포 전 보안·인프라

| 칸 | 내용 |
|---|---|
| 1. ID·제목 | FU-14 · 운영 배포 전 보안·인프라 묶음 |
| 2. 관련 이슈·PR | D-106 ⑦ · chagok-docs#410 [PM 결정 #7508926347 2장 2·3·8번](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7508926347) · 통합검증 B2(B2-1·B2-10)·A4(SEC-1·SEC-2·SEC-3) · GUIDE 06(chagok-docs#411) |
| 3. 현재 상태 | 모두 미구현. 각 항목의 이번 릴리스 처리는 결정돼 있다(아래) |
| 4. 이관 사유 | F3은 D-106 ⑦, SEC-1 B·Flyway 차단은 #410 PM 결정(3·8번)으로 이미 운영 배포 전 후속이다. F2는 PM이 「하지 않음」으로만 정했고, 운영 전 권장은 작성자 판단이다. SEC-2·SEC-3·HTTPS는 통합검증의 개선 권장·미검증 항목이다 |
| 5. 영향·잔여 위험 | 다음 칸에 항목별로 적는다 |
| 6. 우선순위·심각도 | F3·HTTPS·요청 제한·Flyway 차단: 높음/중간 · SEC-1 B·SEC-2·F2: 낮음 |
| 7. 구현 방향 | 아래 표 |
| 8. 승인·담당 | 인증·보안 L3 리뷰, V(n)는 DB관리, 인프라는 형상관리 |
| 9. 완료 기준 | 항목별 표의 「확인」 |
| 10. 운영 배포 전 필수 | F3·HTTPS·요청 제한(인프라)·Flyway 차단: **예** / SEC-1 B·SEC-2·F2: 권장 |

| 항목 | 지금 영향 | 방향 | 확인 |
|---|---|---|---|
| F3 토큰 무효화(D-106 ⑦, B2-1) | 비밀번호 변경(24)·재발급(51·35) 뒤에도 옛 토큰이 만료까지 유효하다. 51·35 뒤 본인이 새 비밀번호를 정하면 옛 토큰이 다시 통한다 | `staff.token_version`(새 V(n)) + `tv` 클레임. 24·35·51(·50)에서 +1, 필터에서 비교(추가 쿼리 0) | J3~J5 재실행: 옛 토큰 401 |
| SEC-1 B | Tomcat 연결 단계 거부(헤더 8KB 초과·`%2F`·`%00` 등)가 공통 JSON이 아닌 HTML 400으로 나간다. 이번 릴리스는 안 A(08 0.3에 한계 기록) | `ErrorReportValve`로 JSON 400 | A4 t4·t6 SEC-1 행 6건 PASS |
| SEC-2 | 서명 키가 새면 모든 정비소·역할을 위조할 수 있다. 개선 권장 3건 | 키 보관·교체 절차를 운영에 적용(GUIDE 06 키 교체 재사용). FU-13이 들어가면 사칭 범위가 줄어든다 | 키 교체 리허설 |
| SEC-3 요청 제한 | 로그인(01·02) 밖에는 요청 수 제한이 없다(300/300 200) | 인프라(리버스 프록시·WAF)에서 제한 | 부하 시험에서 429 |
| HTTPS·HSTS | 로컬 HTTP만 검증했다 | 배포 환경에서 TLS·HSTS | 운영 Smoke |
| Flyway 미래 버전 차단(PM 8번 보류 승인) | 코드보다 높은 버전이 적용된 DB로 옛 jar를 띄울 수 있다 | 운영 배포 전까지는 chagok-docs#411의 롤백 사전 점검 스크립트로 대신하고, 이후 설정·검사를 추가 | 롤백 리허설 |
| F2 관리자 행 확인 | 관리자 API는 DB의 관리자 행을 확인하지 않는다(시드 1명, 계정 관리 API 없음) | `/api/admin/**`에서 `platform_admin` 확인(+1쿼리), 08 0.6·11 3.3.1 변경. PM은 이번 릴리스에서 「하지 않음」으로 정함(#7508926347 2장 2번) | X18 |

### FU-15 동시성 심화 검증

| 칸 | 내용 |
|---|---|
| 1. ID·제목 | FU-15 · 데드락·동시성 심화 검증 나머지 |
| 2. 관련 이슈·PR | chagok-docs#410 [#7509023649](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7509023649)(동결 뒤 RC SHA로 실행, PM 사전 승인 #7508926347 4장) · DL-1 수정 chagok-backend#318 |
| 3. 현재 상태 | **미실행.** 동결 전에 한 것은 약 1,000요청·17개 시나리오(교착은 RSV_3WAY에서만 → DL-1)와, DL-1 수정 jar로 2,085요청 재검증(500·교착 0)이다. 도구(`dlh.py`·`scen.py`·`run.py`·`stack.sh`)는 개인 로컬(`.local-run/dl`)에 있다 |
| 4. 이관 사유 | 성능 C·D와 같은 PC라 겹치면 측정이 오염된다. 실행에 약 2시간 걸린다 |
| 5. 영향·잔여 위험 | 재현되지 않은 교착 후보 세 가지가 남았다: 56 항목 추가 ↔ 16·12, UNIQUE 3중 INSERT, 풀 10 대 대기 50초. 교착이 나도 데이터는 롤백되고 응답은 500이다(08-06 56은 500을 허용) |
| 6. 우선순위·심각도 | 우선순위 중간 · 심각도 중간 |
| 7. 구현 방향 | ① 950라운드·7,750요청(2~100명 7단계, 50·100은 스트레스 구간으로 따로 판정) ② 20~30분 지속 혼합 부하(읽기 70 : 쓰기 30) ③ 변이 검출력(잠금을 빼거나 순서를 바꾼 임시 브랜치로 동시성 dbTest가 실패하는지 확인, 커밋·push 하지 않고 폐기) ④ 재현되지 않은 후보 집중 |
| 8. 승인·담당 | PM 사전 승인됨. 실행은 eunjung01230, 결과는 #410에 기록 |
| 9. 완료 기준 | 응답 5xx·1213·1205 0 또는 원인 분류. 공통 불변식 7종 PASS. 변이 시 동시성 dbTest 실패 확인. **치명 결함이 재현되면 동결 예외로 따로 요청** |
| 10. 운영 배포 전 필수 | ①② **예**(운영 부하 근거), ③④ 권장 |

### FU-16 교착·잠금 대기 초과 응답 500 → 409

| 칸 | 내용 |
|---|---|
| 1. ID·제목 | FU-16 · MySQL 1213·1205를 409 `CONCURRENT_MODIFICATION`으로 |
| 2. 관련 이슈·PR | chagok-docs#410 [#7508576406 9번](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7508576406) · PM 9(a7) 안 A · BE#159 major 1 · BE#184·#277·#287 「별도 결정」 · 위 FU-03 참고 행. PM 원문(9(a7))과 동결 선언 6장은 「FU-03 후속」이라 적었고, 이 문서에서 FU-16으로 분리했다 |
| 3. 현재 상태 | 이번 릴리스는 500을 유지한다(안 A). DL-1의 원인은 잠금 순서로 없앴다 |
| 4. 이관 사유 | 모든 쓰기 API에서 409의 의미가 넓어진다. 08 0.3 변경과 계약 결정이 필요하다 |
| 5. 영향·잔여 위험 | 다른 경로에서 교착이 나면 사용자는 500 「일시적 오류」를 본다. 데이터는 롤백되고 자동 재시도는 없다(POL-125) |
| 6. 우선순위·심각도 | 우선순위 중간 · 심각도 낮음 |
| 7. 구현 방향 | 안 B: `GlobalExceptionHandler` 한 곳에서 1213·1205 → 409 `CONCURRENT_MODIFICATION`(새 코드 없음) + 08 0.3 문장 + 시험. 자동 재시도는 넣지 않는다 |
| 8. 승인·담당 | `결정` 이슈로 PM 결정(계약). 08 CODEOWNER |
| 9. 완료 기준 | 1213·1205를 일으키는 시험에서 409, 다른 500은 그대로. 프론트 「새로 불러와 다시」 안내 확인 |
| 10. 운영 배포 전 필수 | 아니오(권장) |

### FU-17 릴리스 후보 확정·형상관리 잔여

| 칸 | 내용 |
|---|---|
| 1. ID·제목 | FU-17 · 릴리스 후보(RC) SHA 확정 전후 형상관리 일 |
| 2. 관련 이슈·PR | chagok-docs#410 [PM 결정 #7508926347 3장](https://github.com/OneMonthproJect/chagok-docs/issues/410#issuecomment-7508926347) · 릴리스 PR chagok-docs#369 · chagok-backend#128 · chagok-frontend#163 |
| 3. 현재 상태 | 코드 동결 완료(2026-12-08 17:43). 아래는 미완료다 |
| 4. 이관 사유 | 형상관리자 담당이고 RC SHA 확정 뒤에 하기로 결정돼 있다 |
| 5. 영향·잔여 위험 | 끝내기 전에는 `main` 병합을 할 수 없다 |
| 6. 우선순위·심각도 | **높음**(릴리스 전 필수) |
| 7. 구현 방향 | ① SEC-1 안 A 08 0.3 문장(이 PR에 포함) ② Actions SHA 고정 `chore/` 3건(`uses:` 23곳) → develop CI 통과 ③ RC SHA 확정 → CodeRabbit 재시도(한도에 걸리면 독립 코드 리뷰를 별개 증적으로) ④ D6 develop 보호(PR 필수·force push·삭제 금지·승인 1명·새 커밋 시 승인 무효·관리자 적용) → `sha_pinning_required` 켬(PM 권장 순서 #7508926347 3장) ⑤ BE#316 동결 예외: softy20이 아닌 1명의 독립 리뷰 기록(영향 재검증은 3회차 PASS, 동결 선언 #7511309005 3장) ⑥ 성능 D 결과를 #410에 기록(C 회귀 의심 Q11·Q12·/login FCP 재확인) ⑦ `main` 병합은 D-71(레포·PR 번호를 지정한 지시) ⑧ `main` 릴리스 뒤 `update-workspace.sh`(또는 `sync-claude.sh`) 재실행과 `.claude/settings.json` 변경 팀 공지(FU-10 반영이 팀원 PC에 가도록, chagok-docs#178) |
| 8. 승인·담당 | 형상관리 dyk816, PM |
| 9. 완료 기준 | 릴리스 PR 3건의 점검(`chagok-release-check`) 통과, 위 ①~⑥이 #410에 기록됨 |
| 10. 운영 배포 전 필수 | **예**(릴리스 전) |

### FU-18 릴리스 PR chagok-frontend#163 추가 검토 minor·확인 사항

| 칸 | 내용 |
|---|---|
| 1. ID·제목 | FU-18 · frontend 릴리스 PR 추가 검토(계약 점검·1차 리뷰)에서 나온 minor 3건과 확인 1건 |
| 2. 관련 이슈·PR | chagok-docs#418 · chagok-frontend#163 [검토 댓글](https://github.com/OneMonthproJect/chagok-frontend/pull/163#issuecomment-7515641327) · chagok-frontend#320(이 항목으로 이관, 닫음) |
| 3. 현재 상태 | 대상 develop `375180c`. 둘 다 읽기 전용 점검(`chagok-contract-checker` ❌0·❓1, `chagok-pr-reviewer` blocker 0·major 0). 아래 4건은 코드·설정을 바꾸지 않았다 |
| 4. 이관 사유 | 코드 동결(2026-12-08 17:43) 중이라 RC SHA를 바꾸는 수정은 하지 않는다. 머지를 막는 것은 없다(minor·확인) |
| 5. 영향·잔여 위험 | 아래 표 |
| 6. 우선순위·심각도 | 우선순위 낮음~중간 · 심각도 낮음 |
| 7. 구현 방향 | 아래 표 |
| 8. 승인·담당 | ①은 frontend(L1, 동결 해제 뒤 `fix/`), ②③은 형상관리 dyk816, ④는 PM·문서(09 S-01 확인) |
| 9. 완료 기준 | 항목마다 아래 표의 「끝나는 조건」 |
| 10. 운영 배포 전 필수 | 아니오 (① 보안 헤더 배포 확인은 FU-14가 맡는다) |

| # | 내용 | 영향·잔여 위험 | 끝나는 조건 |
|---|---|---|---|
| ① | `chagok-frontend/src/shared/lib/errorReporter.ts`의 `navigator.sendBeacon`이 `VITE_REPORT_URL`의 출처를 검사하지 않는다. 파일 주석은 「같은 출처만」이지만 막는 것은 `vite preview`에만 붙는 CSP(`connect-src 'self'`) 하나뿐이다(D-97). 보내는 `message`(앞 200자)에 서버 응답 문구나 입력 일부가 섞일 수 있다 | `VITE_REPORT_URL`을 다른 출처로 두면 오류·지표(이름·메시지 앞부분·경로·시각)가 그 주소로 간다. 기본값은 주소 없음(콘솔 기록)이라 현재 배포에는 영향 없음 | 현재 출처와 같을 때만 `sendBeacon`(아니면 콘솔 기록, 해석 못 하는 주소도 예외 없이), 출처 검사와 전송 필드 허용 목록(`kind·name·message·value·rating·path·at`)을 `errorReporter.test.ts`로 고정 |
| ② | `frontend-ci`의 `e2e`·`dependency-audit` 작업이 main 보호 규칙의 필수 검사에 들어 있는지 확인하지 못했다(보호 규칙 조회 API 404). 필수가 아니면 실패해도 병합을 막지 못한다 | 필수 검사가 아니면 ❌인 PR을 사람이 보고 막아야 한다 | 형상관리자가 필수 검사 목록을 확인하고 결과를 #410(FU-17 ④ D6)에 기록. 필요하면 목록에 더함 |
| ③ | labeler(`pull_request` 트리거, FU-09)가 Dependabot PR에서 읽기 전용 토큰을 받아 `pull-requests: write`가 필요한 라벨 부착이 실패할 수 있다(추정, 확인 못 함) | 라벨이 안 붙을 뿐 필수 검사가 아니다 | 실제 Dependabot PR 하나에서 `label` 작업 결과 확인. 실패하면 Dependabot 건너뛰기 또는 별도 처리 결정 |
| ④ | 429 `LOGIN_TOO_MANY_ATTEMPTS`의 `Retry-After` 헤더(남은 초)를 프론트가 읽지 않는다. 08은 서버가 헤더를 보낸다고만 쓴다 | 09 S-01이 남은 시간 표시를 요구하지 않으면 문제 아님 | 09 S-01을 확인해 요구가 없으면 「해당 없음」으로 닫고, 있으면 frontend 이슈로 연다 |

- Actions를 태그(`@v4`)가 아닌 커밋 SHA로 고정하는 일은 FU-17 ⑦②에 이미 있어 여기에 다시 적지 않는다.
- 이 점검의 한계: 로컬 빌드·테스트 미실행(CI 결과에 의존), 변경 525개 중 L3 파일과 grep·대조 범위 밖은 읽지 않았고, DTO·`ErrorCode`·`mocks/` 값·필드별 타입과 필수 여부·08의 표↔JSON 정합은 보지 않았다. 화면 검증·연결 이슈 완료 조건·`chagok-release-check`는 작성자 쪽 기록에 의존한다.

### 그 밖의 기존 기록 (중복 등록하지 않음)

- 04 문서 불일치 STAT-1~3(「최대 92일」·「업무 6종」), DB-6 Entity 참고 3건: 최종 문서 단계에서 FU-08(chagok-docs#195)과 함께 반영한다.
- FE3-3 「그래도 저장」 한계: FU-12가 해결한다.
- 성능 C 결과: 통합검증 증적(로컬)이고 GitHub에 올리지 않는다. 범위 확정(2026-12-08 15시)에 따랐다.
