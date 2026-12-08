# 후속 개발 항목

> 이번 릴리스(M4 기능 동결, 2026-12-08 13:00)에 넣지 않고 후속으로 넘기는 개발·안정화·문서·설정 항목을 한곳에 모은다. 자세한 과정은 각 「근거」 링크를 본다. 이 문서는 **목록**이다. 착수 승인이 아니다.

상태: 작성 중 — 2026-12-08 첫 정리(chagok-docs#336). 항목을 시작하거나 끝내면 그 PR에서 이 표의 「상태」를 고친다.
기준 시점: develop — chagok-docs `2efb582` · chagok-backend `bd2a2b5` · chagok-frontend `15ce8b5` (2026-12-08 12시 무렵).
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
| FU-05 | chagok-frontend#163 CodeRabbit 미룸 12건·재확인 5건 | frontend | L1 | 미룸 12 / 재확인 5 (형상관리자 답글), 독립 코드 리뷰에서 다시 봄 |
| FU-06 | 08 8.3 API 28 응답 예시 `text` 형식 | docs | L1 | 후속 |
| FU-07 | 프론트 개선 2회차 문서 반영, D-91 ⑤ 결정 | docs | L2 | 진행 중 (열어 둠) |
| FU-08 | 01~12 문서·구현 전수 대조 문서 PR 4건 | docs | L1~L2 | 2건 머지(#396·#399), 2건 최종 문서 단계까지 열어 둠 |
| FU-09 | labeler 워크플로 복구 | 세 레포 | L3 | 승인 대기 — 이번 안정화 단계에서 검토·해결 목표 |
| FU-10 | `settings.json` PowerShell 도구용 deny·ask | 세 레포 | L3 | 승인 대기 — 이번 안정화 단계에서 검토·해결 목표 |
| FU-11 | `settings.json` PreToolUse 훅 검토 | docs | L3 | 보류 — FU-10 검토 때 남은 작업 함께 확인 |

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
| 참고 | 12는 요청마다 새 `visitKey`를 만들어 비멱등이다. 응답을 받지 못하고 재시도하면 `STOCK`이 두 번 차감될 수 있다(프론트는 S-07 확인을 안내함). 락 타임아웃·교착은 전용 처리가 없어 500으로 나간다 | 12, 공통 오류 처리 |

근거: chagok-docs#336 dyk816 「E4 재고 사후 리뷰」 댓글.

### FU-04 요청 중 입력 잠금 — 남은 곳

chagok-frontend#312(정비소 개설·정비사 재발급 입력 잠금) 리뷰의 비차단 지적이다(dyk816).

| # | 내용 |
|---|---|
| 1 | 「정비사 추가」 폼(API 26)도 요청 중에 칸이 잠기지 않는다. 같은 방식(`disabled={pending}`)과 회귀 시험으로 고친다 |
| 2 | 정비소 개설 폼에서 입력 칸에 커서를 둔 채 Enter로 제출하면, 그 칸이 잠기면서 포커스가 `body`로 빠진다. 실패해 칸이 다시 열려도 포커스가 돌아오지 않는다(키보드 사용자 불편) |

### FU-05 chagok-frontend#163 CodeRabbit 미해결 지적

20건 모두 Minor이고 머지를 막는 것은 0건이다(D-47). 2026-12-08 릴리스 PR에서 CodeRabbit 전체 리뷰를 다시 부르면 PR 파일 수 한도(300개)로 실행되지 않는다(backend 548·frontend 518개). 미실행을 통과로 적지 않고, 독립 전체 코드 리뷰·정식 통합검증·사람의 교차 승인으로 보완한다. 아래 미룸·재확인 항목도 그 리뷰에서 다시 본다. 분류는 수정함 2(chagok-frontend#312), 이미 반영 1(chagok-frontend#295), 재확인 5, 미룸 12, 반영 안 함 0이다. 스레드별 답글은 형상관리자가 단다. 처리 기록은 [CodeRabbit 리뷰 기록](DEV_REVIEW_CodeRabbit.md)에 남긴다.

**미룸 12건** (파일 경로는 chagok-frontend 루트 기준, 번호는 분류표 번호)

| # | 파일 | 지적 요약 | 미룬 이유 |
|---|---|---|---|
| 2 | `src/features/contact/components/MessageDraftDialog.jsx` | 모달이 열린 채 고객이 바뀌면 이전 초안이 남음 | 같은 차량의 고객이 서버에서 바뀌는 드문 경우 |
| 3 | `src/features/customer/useLifecycleAction.ts` | 삭제 성공 콜백이 이미 떠난 화면을 목록으로 되돌림 | 요청 중 이동하는 경계 사례 |
| 4 | `src/features/home/components/CustomerStatsCard.jsx` | 자정이 지나도 「이번 달」 기간이 바뀌지 않음 | 홈을 켜 둔 채 월이 바뀌는 경우(#288 자정 갱신 계열) |
| 6 | `src/pages/S10/ShopAdminPage.jsx` | 결과를 알 수 없다는 안내에 재조회 버튼이 없음 | 문구 안내가 있고 새로고침으로 확인 가능 |
| 7 | `src/app/RequireRole.jsx` | 권한 조회 중 빈 화면 | 표시만의 문제, 업무 화면은 숨겨짐 |
| 10 | `src/features/auth/components/PasswordChangeStep.jsx` | 다시 짧게 입력하면 오류 문구가 나오지 않음 | 제출할 때 서버 검증(08)이 막음 |
| 11 | `src/features/customer/lifecycleFlow.ts` | 차량 상태 변경 실패 때 서버 사유가 가려짐 | 고정 문구가 표시되고 동작은 막힘 |
| 12 | `src/features/home/components/MorningAlertSettings.jsx` | 저장 실패 뒤 시각을 바꾸면 켜짐이 꺼질 수 있음 | 브라우저 저장소 쓰기 실패라는 드문 경우 |
| 13 | `src/features/maintenance/components/ItemCycleSettings.jsx` | 이전 요청의 칸 오류가 고친 입력에 표시됨 | 요청 중 수정하는 경계 사례(FU-04와 같은 계열) |
| 14 | `src/features/maintenance/mocks/index.ts` | Mock에서 연속 PATCH가 이전 값을 되돌림 | Mock만 해당, 실서버 영향 없음 |
| 18 | `src/pages/S07/VehicleDetailPage.jsx` | 차량이 바뀌어도 이전 수명주기 안내가 남음 | 표시만의 문제 |
| 20 | `src/shared/ui/minFontSize.test.js` | `!important`가 붙은 글자 크기를 검사하지 않음 | 시험 보강, 동작 영향 없음 |

**재확인 5건**(#1 `RequireAuth.jsx`, #5 `CustomerStatsCard.jsx`, #9 `ShopInfoEditDialog.jsx`, #16·#17 `HomePage.jsx`): 지적 뒤 코드가 바뀌었다. 최종 릴리스 후보 SHA에서 다시 보고 답글을 단다.

## 4. 문서

### FU-06 08 8.3 API 28 응답 예시

28 응답 예시의 `text`가 지금 기본 문장 형식(62·65 예시)과 다르다. chagok-docs#407에서는 범위 밖이라 고치지 않았다(같은 PR 본문, pr-reviewer minor-3). 최종 문서 단계에서 코드 기준으로 맞춘다.

### FU-07 프론트 개선 2회차 문서 반영·D-91 ⑤

- chagok-docs#374: chagok-frontend#298에서 바뀐 것(CI 예외 D 번호, 11 기술스택, 09 오류 화면, GUIDE CI)을 문서에 반영한다.
- chagok-docs#364: 조회 결과를 화면 사이에 다시 쓰고 같은 GET을 합칠지 정한다(D-91 ⑤, CONVENTIONS 7장). 결정 결과는 chagok-docs#374가 CONVENTIONS 7장에 옮긴다.
- 두 이슈는 실제로 끝날 때까지 열어 둔다.

### FU-08 01~12 문서 전수 대조 (chagok-docs#195)

chagok-docs#396(공식 문서 완결성 1차)·#399(ai-rules P2 예외 원문 위치)는 2026-12-08 develop에 머지됐다(PM). #394(08 도메인별 하위 명세 분리)·#398(STARTER 재작성)과 chagok-docs#195는 최종 문서 단계까지 열어 둔다. main 병합 뒤 최종 문서를 고칠 때 함께 정리한다.

## 5. 설정·CI (승인 대기)

### FU-09 labeler 복구

| 항목 | 내용 |
|---|---|
| 증상 | 세 레포 `labeler` 워크플로가 `startup_failure`다. `pull_request_target`이 기본으로 막힌 뒤(2026-12-02~) 생긴 문제다. 필수 검사는 아니다 |
| PR | chagok-docs#403 · chagok-backend#308 · chagok-frontend#308 (모두 Draft) |
| 이슈 | chagok-docs#402 · chagok-backend#307 · chagok-frontend#307 |
| 상태 | 승인 대기. PM은 반영 여부를 아직 정하지 않았다(#315, 동결 뒤 반영 예외와 함께 정함). 닫지 않고 eunjung01230이 GitHub 정책 변경·`pull_request` 트리거의 실제 동작·fork PR 권한 차이·최소 권한을 검토해 이번 안정화 단계에서 해결하는 것을 목표로 한다(PAT 추가·권한 확대 없음). CI 변경(L3)이라 형상관리자 리뷰를 받아야 한다. 반영하면 그 레포의 릴리스 후보 SHA가 바뀌어 검증을 다시 돌린다. 반영하지 않으면 판단 근거와 남는 위험을 이 문서와 이슈에 적는다 |

### FU-10 PowerShell 도구용 deny·ask

| 항목 | 내용 |
|---|---|
| 내용 | `.claude/settings.json`에 PowerShell 도구용 deny·ask 패턴을 추가하고, GUIDE 19.1을 실제 동작에 맞춘다 |
| PR | chagok-docs#404 · chagok-backend#309 · chagok-frontend#310 (모두 Draft) |
| 이슈 | chagok-docs#178 |
| 상태 | 승인 대기(L3, 형상관리자 리뷰). PM은 반영 여부를 아직 정하지 않았다. eunjung01230이 Bash·PowerShell deny·ask와 실제 실행 결과, auto 모드의 commit·push·tag 승인, 보호 브랜치 push·force push 차단, 간접 실행·옵션 순서 우회, 정상 명령의 불필요한 차단, `gh repo rename/edit` 통제 필요성, 세 레포 일관성을 검토해 이번 안정화 단계에서 해결하는 것을 목표로 한다(chagok-docs#177·#178 남은 작업 포함). 반영하면 FU-09처럼 릴리스 후보 SHA가 바뀐다. 반영하지 않으면 근거와 남는 위험을 적는다 |

### FU-11 PreToolUse 훅 검토

chagok-docs#177(#145 안 B)은 보류 상태다. git 앞 옵션·push 대상·`gh api` 쓰기·비밀 파일을 훅으로 막을지 검토한다. 착수 여부는 형상관리자가 정한다.
