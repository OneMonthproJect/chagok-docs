# 이재성 — DB관리 · FE 개발가이드

> 기준: 2026-12-08, 세 레포 이슈 Assignee·frontend develop 코드, 07 7장, CONVENTIONS 7장. 공통 내용은 [03 환경](../03_공통_클론_개발환경.md)·[04 Claude](../04_Claude_스킬_에이전트_사용안내.md)·[05 협업](../05_공통_협업_개발절차.md)·[07 프론트 구조](../07_프론트_화면구조_라우팅_컴포넌트_설계.md)·[08 파일 소유](../08_구현_파일_소유_충돌방지.md)를 본다. 지금 단계는 [00](../00_현재_개발현황.md).
> 착수 때(2026-11-24)의 추천 담당·첫 개발 순서·P0 착수 체크리스트는 [착수 기록 요약](../../../records/STARTER_착수기록_요약.md)과 Git 이력에 있다.

## 1. 내 역할과 책임

| 구분 | 내용 |
|---|---|
| 운영 역할 (확정 D-14) | **DB관리**(이영주와 공동) — 07·시드 리뷰(docs CODEOWNERS `07`), 마이그레이션·시드 승인(공동), 데이터 모델 검토, **FE Mock 값이 07 7장 시드와 맞는지 검수** |
| 개발한 영역 | FE S-01 로그인·앱 골격(라우트 수집·`AppLayout`·머리·메뉴·로그아웃·탭 동기화), S-02 예약 현황(오늘 예약·패널·M-02·홈 요약), S-09 설정(정비사·기준표·알림), S-10 정비소 정보 수정, P2-B2b 주 보기 드래그, P2 화면 보완(일 보기·S-04 목록·S-12 배치), P2-E5·E6 목록 / BE 시연 시드 일부 |
| 함께 일하는 사람 | 김예린(예약 API 15~19·04 BE), 김동윤(로그인 01~03 BE, S-04), 최은정(shared·도메인·대행 형상관리), 이영주(DB 공동) |

## 2. 내가 만든 것 (닫힌 이슈 기준)

| 레포 | 이슈 | 내용 | 코드 위치 |
|---|---|---|---|
| frontend | #16·#17·#136 | S-01 로그인, 앱 골격·메뉴·로그아웃, 탭 사이 로그인 동기화 | `pages/S01`, `app/`, `features/auth` |
| frontend | #24~#26·#28·#31·#33 | S-02 오늘 예약 목록·M-02·예약 상세 패널·홈 요약, 패널 취소·노쇼·방문 접수·정정 | `pages/S02`, `features/reservation`·`home` |
| frontend | #115 · #174 | S-09 설정(정비사 계정·항목 기준표·아침 알림) · S-10 정비소 정보 수정 | `pages/S09`, `features/staff`·`admin` |
| frontend | #198 · #224·#225 · #256~#259 | P2-B2b 주 보기 드래그 · P2-E5·E6 목록(최은정과) · P2 화면 보완 | `features/reservation` 등 |
| backend | #74 | 시연 시드 | `db/seed/` |

지금 나에게 열린 이슈: **chagok-frontend#290**(FE 계약 시험 부재 — Mock이 BE와 어긋나도 시험이 통과함), **chagok-frontend#289**(재점검 대상 목록 렌더 비용과 예약 등록 창의 14 호출 — 측정 먼저). DB관리로서 리뷰를 기다리는 것: chagok-backend#306(V10~V12, 이영주와 공동 승인).

## 3. 지금(M4 동결 전후) 할 일

1. **chagok-backend#306 공동 리뷰**: 이영주와 함께 빈 DB 새 설치·재실행, 07(chagok-docs#390) 대조. 인덱스 변경이 화면 조회 속도에 영향을 주는지 FE 쪽에서도 본다.
2. **#289·#290**: 동결 뒤에는 안정화·성능(측정 근거 필요)과 테스트 보강으로 `fix/`·`docs/` 브랜치에서. 새 기능이 아니므로 동결 규칙 안이다. 측정 없이 「느리다」로 고치지 않는다.
3. **M5 시연**: S-01·S-02 흐름(로그인 → 예약 현황 → 패널 → 방문 시작 → S-08)을 다른 팀원 PC에서 확인.

## 4. DB관리 업무 (상시)

- 07·시드 PR 공동 리뷰(이영주와). FE `mocks/` 값이 07 7장 시드 값과 맞는지 FE PR에서 대조한다(Mock은 feature별로 각자 만들고 공유 fixture는 두지 않는다, [08](../08_구현_파일_소유_충돌방지.md)). 실제 개인정보 금지.
- 예약 데이터 모델(`reservation.version`·`slot_count`, `reservation_item`)과 FE 상태 관리가 맞는지 본다.
- DB 변경이 필요해 보이면 직접 고치지 않고 `결정`·docs 이슈로.

## 5. 구현 정책·주의 (내 영역)

- 상태 배지는 서버 값 그대로(재계산 금지). 저장 버튼은 요청 중 비활성(`submitGuard`).
- 자동 재전송 금지(POL-125). 네트워크 오류·500에도 입력값 유지.
- 409 `RESERVATION_ACTIVE_EXISTS` → 기존 예약 패널 열기. 409 `CONCURRENT_MODIFICATION` → 다시 조회. 18·19 실패면 S-08로 이동하지 않음.
- 30분 칸 선택(소요 1~4칸, D-21 개정), 과거 날짜 막기(서버도 `RESERVATION_PAST_DATE`), 영업시간·휴무 반영(P2-E1).
- 앱 골격(`App.jsx`·`routes.js`·`AppMenu`)은 화면 이슈가 고치지 않는다. 화면은 `route.jsx`로 라우트·메뉴·권한을 선언한다. 로그인 가드·`UnauthorizedRedirect`·`client.ts`는 L3.
- Mock은 08의 사본이다. 다르면 08이 맞다. 계약 변경은 BE 담당 + 도메인관리에게 알리고 docs 08 PR.

## 6. 테스트·검증

| 영역 | 테스트 |
|---|---|
| S-01·앱 골격 | 로그인 성공·실패, 401 → 로그인 이동(`from`·`reason`), 토큰 삭제, 역할별 첫 화면·메뉴, 탭 동기화 |
| S-02·M-02·패널 | 날짜·보기 이동, 빈 목록 문구, 409 두 종류, 중복 제출 방지, 입력 보존, 드래그 이동 확인 |
| S-09 | 사장만(정비사 → `/`), 탭 URL(`tab`) |
| Mock | 07 7.5 기대값과 같은지 |

명령: `npm run lint && npm test && npm run build`, 흐름이 바뀌면 `npm run e2e`(Playwright, Mock 서버). CI는 번들 예산(`npm run size`)도 본다.

## 7. AI 사용

- `api.ts`·`types.ts`·`mocks/`를 건드리면 `chagok-contract-checker` 필수, L2면 `chagok-pr-reviewer` 필수. BE와 어긋나면 프론트에서 우회하지 않고 차이를 보고한다.
- React Best Practices(선택): Hook·렌더링·데이터 요청·성능을 바꿀 때만. Next.js 전용·`server-*` 규칙은 적용하지 않는다(Vite SPA).
- UI·흐름이 바뀌면 Playwright로 확인(worktree마다 자기 포트). 같은 커밋에서 확인한 화면은 다시 돌리지 않는다.
- `shared/ui`·기존 컴포넌트를 먼저 찾는다. 한 화면에서만 쓰는 공통 컴포넌트를 새로 만들지 않는다.
- Ponytail·RTK(선택): 국소 수정은 `/ponytail lite`, 긴 `git log`·`git diff`는 `rtk`. `npm run lint`·`npm test`에는 RTK를 쓰지 않는다(출력이 늘어남).

```text
chagok-frontend#289를 보려고 해. 수정 전에 재점검 대상 목록 렌더 시간과 14 호출 횟수를 측정하는 방법만 제안해 줘. 코드는 고치지 마.
```
```text
이 브랜치의 api.ts·types.ts 변경을 chagok-contract-checker로 08과 대조해 줘. 방금 돌린 npm run lint·test·build 결과(커밋 <SHA>)를 넘길 테니 다시 돌리지 마.
```

## 8. 체크리스트

- [ ] Node 22, `npm ci`, lint·test·build·e2e 통과
- [ ] 백엔드 `bootRun` + `npm run dev` → `/login` → 시연 계정으로 예약 현황
- [ ] chagok-backend#306 공동 리뷰
- [ ] #289 측정 근거, #290 계약 시험 방향(동결 규칙 안에서)
