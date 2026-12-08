# 차곡 안내 — Git 협업 · CI · CodeRabbit · 마일스톤과 릴리스 · 문서와 코드 맞추기

> [GUIDE 레포 구조 · 협업 규칙 · AI 스킬 안내](GUIDE_레포구조_협업규칙_AI스킬안내.md)의 주제별 안내다. **장 번호(6·7·8·9·10장)는 GUIDE 원래 번호 그대로**라 다른 문서의 「GUIDE n장」 참조가 그대로 통한다.
> 언제 읽나: 브랜치·이슈·커밋·PR을 만들 때, CI가 무엇을 보는지 알고 싶을 때, 릴리스·CodeRabbit 처리, 명세를 바꿀 때.
> 이 안내와 원본(`CONTRIBUTING.md`·`CONVENTIONS.md`·`.claude/rules/ai-rules.md`·각 `SKILL.md`·에이전트 파일)이 다르면 원본이 기준이다(GUIDE 0장). 상태 표기(확정·결정 대기·미구현·미검증·💡·❓)도 GUIDE 0장과 같다.

---

## 6. Git 협업 — 브랜치 · 이슈 · 커밋 · PR

원본: `CONTRIBUTING.md` 2~5장 (**확정**, D-46·D-49). 다섯 줄 요약: **이슈 먼저, 해당 레포의 `develop`에서 브랜치, `develop`으로 PR, 본문에 `Closes #`(일부 완료면 `Refs #`, D-71), 명세가 바뀌면 문서 PR 링크.**

### 6.1 브랜치

| 브랜치 | 용도 | 머지 |
|---|---|---|
| `main` | GitHub 기본 브랜치. M2 · M3 · M4 · M5 시점의 안정 버전 | 형상관리자만, Merge commit |
| `develop` | 통합 브랜치 (팀원 PR의 대상) | PR을 확인한 팀원, Squash (승인 인원 강제 없음, 커밋 메시지 = PR 제목) |
| `feature/#번호-이름` | 기능 | → develop |
| `fix/#번호-이름` | 버그 수정 | → develop |
| `docs/#번호-이름` | 문서만 | → develop |
| `chore/#번호-이름` | 설정 · 빌드 · CI · AI 설정 | → develop |

- 세 레포 모두 같은 규칙. 번호는 **그 레포의** 이슈 번호. 이름은 영문 소문자 · 숫자 · 하이픈 (예: `feature/#12-cycle-calc`).
- clone 직후에는 기본 브랜치 `main`에 있으므로 `git switch develop`부터 합니다. 작업 브랜치는 항상 **최신 develop**에서 만듭니다.
- 이슈 하나 = 브랜치 하나 = PR 하나가 기본입니다. 하루 안에 머지할 크기로 쪼갭니다. 필요하면 같은 이슈로 `Refs` 부분 PR을 여러 개 올립니다(D-71, CONTRIBUTING 2·5장). `main` ↔ `develop` 차이는 정상입니다.
- `main` · `develop`에 직접 push하지 않습니다. GitHub Free 기준이라 GitHub이 막아 주지 않으므로 팀원이 지키는 규칙입니다. AI(Claude Code)에게는 settings.json이 `git push origin main…`·`git push origin develop…`·`git push --force…`·`git push -f…` 형태를 deny로 막고, 그 밖의 push는 확인(ask)만 묻습니다 — 예: upstream이 develop인 상태의 `git push`, `git push origin HEAD:develop`은 deny에 걸리지 않으므로 확인 창에서 사람이 거절해야 합니다(26장).
- Squash merge 뒤 같은 브랜치에서 이어 작업하면 충돌이 나므로 항상 새 브랜치에서 시작합니다.

**머지 후 브랜치 정리 — D-66 (확정, chagok-docs#72)**

| 구분 | 내용 |
|---|---|
| 머지 후 | 브랜치 자동 삭제는 끔(D-49). **팀원 PR이 머지돼도 작업 브랜치는 바로 지우지 않습니다**(CONTRIBUTING 2장, D-66 ①) |
| 정리 시점 | 마일스톤 점검(M2~M5) 또는 형상관리자 요청 때 점검해, 연결 이슈가 닫히고 검증 근거·사후 리뷰·후속 작업이 확인된 「정리 검토 가능」 브랜치 중 **형상관리자가 승인한 원격 브랜치만 사람이 지웁니다.** 내 PC의 로컬 브랜치는 각자 정리(PR에 반영되지 않은 커밋이 없는지 먼저 확인) |
| 릴리스 PR | Delete branch를 누르지 않음 (develop 유지) |
| 점검 도구 | `chagok-branch-audit` 스킬은 **아직 미구현**(후속 L2). 그 전에는 24.6의 읽기 전용 조회 |
| 사후 리뷰·검증 근거 | 작성자 외 확인 없이 머지된 `review-me`·L3 경로 PR, 또는 PR 댓글·AI 사용 기록에 "사후 리뷰 필요"로 표시된 PR은 사후 리뷰 대상. 완료 = 작성자가 아닌 CODEOWNER의 GitHub 리뷰 또는 작성자가 아닌 사람의 「사후 리뷰: 결과 …」 댓글. `done-verified`는 작성자 외 부착·리뷰를 근거로 인정하고, 자기 검증이면 PR 댓글에 실행 명령·결과를 남겨 근거로 인정(단 자기 검증인 L2 PR과 리뷰 없이 머지된 L3 PR은 사후 리뷰까지 끝나야 브랜치 정리 검토 가능). L3는 머지 전 리뷰가 원칙(D-93) (CONTRIBUTING 5장, D-66 ②·③) |

```bash
# 내 PC의 로컬 브랜치 정리 (원격 브랜치는 건드리지 않음. D-66: 로컬은 각자 정리, 원격은 형상관리자 승인)
git switch develop
git pull --prune
git branch -D feature/#12-cycle-calc
```

### 6.2 이슈

- 작업은 이슈부터. 기능·버그는 코드 레포, 문서·결정은 `chagok-docs`. 템플릿: docs는 문서 / 결정, 코드 레포는 기능 / 버그.
- 기능 이슈 제목은 `[F-기능ID] 무엇을`(04 그대로), 단계 라벨(`P0-핵심` / `P0-나머지` / `P1` / `P2` / `기반`) 하나 필수, 마일스톤 5개 중 하나, 담당자(Assignee) 지정(CONTRIBUTING 3장. 지금은 5장대로 담당 확정 후 지정).
- 기능 하나가 API와 화면을 모두 가지면 **백엔드 이슈와 프론트 이슈로 나누고** 「짝 이슈」 칸으로 서로 링크합니다. 백엔드 이슈는 도메인 패키지 하나(또는 screen 하나), 프론트 이슈는 화면 하나가 본체입니다. 도메인 3개 이상이면 쪼갭니다.
- 다른 레포의 이슈 · PR은 `OneMonthproJect/chagok-docs#12`처럼 레포 이름을 붙여 적습니다.
- **단계 순서**: P1 이슈는 M2 통합 검증 통과 전에 열지 않습니다. Non-goal 기능은 이슈도 만들지 않습니다(D-70). P2 이슈는 D-96에 따라 M3 MVP 검증 통과 뒤 PM이 승인한 A·B 항목만 chagok-docs#323 대표 이슈 아래에서 엽니다.
- 개발 시작 후 범위 추가는 `결정` 이슈 + 전원 합의가 먼저입니다. 합의 전에 브랜치를 열지 않습니다. 추가 의견은 PM이 `chagok-scope-guard`로 먼저 판정합니다.
- 범위를 줄이면 기능을 통째로 빼고, 같은 날 `chagok-docs`에서 00 · 04 · 08에 "보류"로 표시합니다.
- P0-핵심 이슈의 순서·선행·짝 이슈는 12 4장이 기준입니다. 지금까지의 이슈 지도와 새 이슈 만드는 순서는 [STARTER 02](../etc/STARTER/02_P0_개발이슈_생성계획.md), 착수 때(2026-11-24)의 생성 계획은 [착수 기록 요약](../records/STARTER_착수기록_요약.md)에 있습니다.

### 6.3 커밋과 PR

- 커밋: `타입: 무엇을 했는지 (#번호)` — 타입 `feat` `fix` `docs` `test` `refactor` `chore`, 한국어 50자 이내, 마침표 없음. 커밋 메시지에 `Closes #`·`Fixes #`·`Resolves #`를 쓰지 않습니다(릴리스 때 이슈가 닫힐 수 있음).
- **AI를 공동 작성자로 올리지 않습니다.** 커밋·PR 본문에 `Co-authored-by: Claude`, `noreply@anthropic.com`, "Generated with Claude Code"를 넣지 않습니다(pr-check가 막음). 도구가 기본으로 붙이라고 안내해도 이 규칙이 우선입니다.
- PR 대상은 **`develop`**(`gh pr create --base develop`). 기본 브랜치가 `main`이라 화면에서 base를 꼭 고릅니다.
- PR 제목 `[#번호] 이슈 제목`(제목에 닫는 키워드 금지), 본문 첫 줄 `Closes #번호`(이슈 전체 완료) 또는 `Refs #번호`(일부 완료), PR 템플릿 전부 채우기. PR Assignee는 비워 둡니다(D-71).
- 코드 레포 PR은 「문서 PR」 칸: 명세(07·08·09)가 바뀌면 `OneMonthproJect/chagok-docs#번호`, 아니면 「문서 변경 없음」.
- push 전 `git pull origin develop`, 충돌은 올린 사람이 해결.
- 확인하는 사람은 브랜치를 받아 **다른 코드 레포의 develop과 함께 띄워** 실제로 실행합니다. 남의 패키지를 건드렸다면 그 주인의 확인을 받습니다.
- `Closes` 최종 PR은 확인한 팀원이 완료 정의를 확인하고 `done-verified` 라벨을 붙인 뒤 Squash merge → `issue-close`가 이슈를 닫습니다(develop 머지 + `done-verified` + 검사 ✅, 같은 레포 이슈만).
- 승인 인원은 강제하지 않지만 머지 전 팀원 1명 확인이 기본입니다(작은 문서·오타는 생략 가능). 작성자 자가 점검은 L2·L3에서 `chagok-pr-reviewer` 필수(20장).

## 7. CI와 자동 검사

PR을 열면 형식·비밀값·DB 규칙·빌드를 GitHub Actions가 자동으로 검사하고 PR에 ✅/❌를 표시합니다. GitHub Free 운영이라 ❌가 머지 버튼을 막지는 않습니다. **❌인 PR은 머지하지 않고**, 형상관리자가 매일 develop 커밋과 Actions 결과를 확인합니다.

| 무엇 | 레포 | 결과 |
|---|---|---|
| 브랜치 이름 · PR 제목 · 본문 `Closes #`/`Refs #` 검사 (다른 레포 이슈도 인정) | 세 레포 | ❌ |
| 커밋 · PR 본문의 AI 공동 작성자 표기 | 세 레포 | ❌ |
| M4 기능 동결 이후 `feature/` 브랜치 PR (`FEATURE_FREEZE=true`) | 세 레포 | ❌ |
| 비밀값·민감 파일 | 세 레포 | ❌ |
| 이미 develop에 있는 Flyway 버전 파일 수정·삭제, 이름 규칙, `schema.sql`·`data.sql`, classpath 안 시드, `ddl-auto`가 validate 아님 | backend | ❌ |
| 마이그레이션이 바뀌었는데 「문서 PR」에 `chagok-docs` 링크 없음 | backend | ❌ |
| Controller · DTO · ErrorCode 변경인데 문서 PR 링크 없음 / cycle 변경인데 테스트 변경 없음 / 도메인 3개 이상 | backend | 경고 |
| `features/*/api · types` 변경인데 문서 PR 링크 없음, 새 페이지, feature 3개 이상 | frontend | 경고 |
| 기준 문서(00 · 04 · 07 · 08) 변경인데 13 changelog 없음, 공용 AI 설정·공통 규칙 변경 | docs | 경고 (공용 AI 설정은 `main` 릴리스 뒤 팀 공지 안내, 28.1) |
| Wrapper 검증 → `./gradlew build`(DB 없는 테스트, ArchitectureTest) → DB 테스트(빈 MySQL, Flyway, 앱 기동). 통과·실패·**건너뜀(검증 안 됨)** 요약, 커버리지(JaCoCo) 요약 표(차단 아님) | backend `backend-ci` | 모든 PR, develop·main push. ❌. 같은 PR에 새 커밋이 오면 앞 실행을 취소, push는 커밋마다 따로 (D-106). 로컬 커버리지: `./gradlew test dbTest tzTest coverageReport` |
| `npm ci` → `npm run lint` → `npm test` → `npm run build` → 번들 예산 `npx size-limit`(첫 화면 JS 130 kB·CSS 25 kB gzip, `.size-limit.json`) (D-105) | frontend `frontend-ci` `build` | 모든 PR, develop·main push. ❌. `frontend-ci` 전체(build·e2e·dependency-audit): 같은 PR에 새 커밋이 오면 앞 실행을 취소, push는 커밋마다 따로 (D-105) |
| 브라우저 E2E: `npm run e2e`(Playwright Chromium, Mock 개발 서버, 7개 — 예약 등록·고객 검색 뒤로 유지·정비사 권한·화면 오류 격리·axe 접근성 위반 0). 실패하면 `playwright-report` 산출물(7일)을 본다. 실서버·DB는 보지 않는다 (D-105) | frontend `frontend-ci` `e2e` | 모든 PR, develop·main push. ❌ |
| 운영 의존성(직접·전이) 취약점: `dependency-audit` — backend는 runtimeClasspath를 OSV에 조회(HIGH·CRITICAL ❌, 그 밖 경고, 조회 실패도 ❌. 심각도 UNKNOWN은 차단하지 않고 경고로 통과), frontend는 `npm audit --omit=dev --audit-level=high`(개발 도구는 요약에만) (D-97 S3) | backend `backend-ci` · frontend `frontend-ci` | 모든 PR, develop·main push. ❌ |
| Actions 최소 권한: 최상단 `permissions:` 없음 · `write-all`/`read-all` · `pull_request_target` + checkout (`workflow-permissions.sh`, 세 레포 같은 파일) (D-97 S3) | 세 레포 `pr-check` | ❌ (GITHUB_TOKEN 밖 secrets는 경고) |
| 릴리스 PR 제목·본문의 닫는 키워드, 포함 커밋이 열린 이슈를 닫는 키워드 | 세 레포 | ❌ (D-49) |
| 패키지 주인에게 리뷰 요청 | 세 레포 | CODEOWNERS 기준 자동 (코드 레포는 `/.github/`만 기입) |
| 영역 라벨 `backend` `frontend` `db` `docs` `ci`, 유형 라벨 `feature` `fix` | 세 레포 | 자동 |
| `review-me` 라벨 (backend: cycle · global · 마이그레이션 / frontend: `src/app` · `src/shared/api`) | 코드 레포 | 자동(표시용). 필요하면 `@coderabbitai review` |
| 이슈 자동 클로즈(`issue-close`) → 보드 Done | 세 레포 | develop 머지 + `done-verified` + 검사 ✅ (머지 후 라벨을 붙여도 동작) |

자동 검사로 찾을 수 있는 것만 막습니다. 검사가 통과해도 "보안 문제 없음", "명세와 일치"가 보장되지는 않습니다(리뷰와 `chagok-contract-checker`로 확인)

**의존성 검사(`dependency-audit`)가 ❌일 때** — PR 변경과 관계없이 새 취약점이 공개되기만 해도 열린 PR이 모두 ❌가 될 수 있습니다(D-97 S3, chagok-docs#315 PM 조건).
1. Actions 요약(Job Summary)의 표에서 ID·의존성·심각도를 확인하고, 형상관리자에게 알립니다.
2. 수정 버전이 있으면 그 의존성만 호환 범위 안에서 올리는 PR을 먼저 만듭니다(무조건 최신으로 올리지 않음).
3. 수정 버전이 없거나 오탐이면: backend는 `.github/osv-ignore.txt`에 「ID # 사유」와 재검토 기한(YYYY-MM-DD)을 **줄마다 필수**로 한 줄(날짜가 여럿이면 마지막 날짜. 기한이 지나면 관련 없는 모든 백엔드 PR과 develop CI가 ❌ → 그 줄을 지우거나 기한을 다시 리뷰받는 `.github` PR(L3). 그 PR에서 형상관리 리뷰), frontend는 그 단계를 `continue-on-error: true`(보고 전용)로 돌리는 PR — 둘 다 `.github` 변경이라 L3이고, 별도 이슈를 만들어 되돌릴 시점을 적습니다.
4. 검사를 지우거나 다른 검사를 약하게 해서 통과시키지 않습니다.
5. OSV·npm 조회 자체가 실패(❌)하면 다시 실행하고, 계속 실패하면 형상관리에게 알리며 그동안 머지하지 않습니다.
6. 새 취약점 공개로 열린 다른 PR이 ❌가 되면 develop에 수정이 들어간 뒤 각 PR을 develop과 병합해 다시 실행합니다.
7. frontend의 「보고 전용 전환」은 운영 의존성 전체 차단을 끄므로 이슈에 기한·담당이 필수입니다.

GitHub의 `Closes #` 자동 클로즈는 기본 브랜치(`main`) 머지에서만 동작하므로, develop 머지에서는 `issue-close`가 대신 닫습니다. 다른 레포 이슈는 그 레포에서 직접 닫습니다.

## 8. CodeRabbit 운영

원본: CONTRIBUTING 6장 (**확정**, D-47). CodeRabbit은 코드 레포에만 설치하고, 모든 PR이 아니라 릴리스 PR과 위험한 PR에만 돌립니다. **머지 차단 조건이 아닙니다.**

| 언제 | CodeRabbit |
|---|---|
| 일반 PR → develop | 돌지 않음 |
| 중요·복잡한 PR → develop (`review-me` 등) | 필요할 때 PR 댓글 `@coderabbitai review` (수동) |
| 코드 레포 릴리스 PR develop → main | `release` 라벨로 자동 1회. 안 돌면 `@coderabbitai full review`. 추가 push에는 자동 리뷰 없음 |
| `chagok-docs` PR | 대상 아님 |

| 분류 | 기준 | 처리 |
|---|---|---|
| 수정 | 정비소 격리(shop_id) 누락, cycle 규칙 위반, 실행 오류, 보안, 08 명세와 불일치 | `fix/#번호-…`로 develop에 고친 뒤 릴리스 PR에 반영 |
| 미룸 | 이름 짓기, 리팩터링, 작은 성능 개선 등 시연에 영향 없는 것 | "M4 기능 동결 이후 검토" 답글 후 해결 처리 |
| 반영 안 함 | 기획 결정과 충돌 (예: 차량번호 중복 차단, 쓰지 않는 기능 추가) | 근거 문서를 답글로 남기고 해결 처리 |

- 판단: 형상관리자 1차 분류, 주기 계산은 도메인관리, 마이그레이션 · 시드는 DB관리. 수정은 그 코드를 쓴 담당자.
- 기록: `docs/records/DEV_REVIEW_CodeRabbit.md`에 `| 레포 | 릴리스 | 파일 | 지적 요약 | 분류 | 사유 | 수정 PR |` 한 줄씩.
- **필요 판정 (D-66 ④, 확정)**: 코드 레포의 `review-me` 또는 L3 경로 PR은 CodeRabbit 「필요」. 완료 = 그 PR의 CodeRabbit 리뷰, 또는 그 머지 커밋이 포함된 릴리스 PR의 CodeRabbit 리뷰 + 미해결 지적마다 분류 답글. 머지 차단 조건은 아닙니다.
- **현재 상태 (동작 확인)**: 리뷰 기록은 `docs/records/DEV_REVIEW_CodeRabbit.md`에 있습니다(backend#66·#114 릴리스, frontend#44·#45·#72 `review-me`, frontend#81·#97 릴리스). backend#128 릴리스는 자동 리뷰가 SKIPPED라 릴리스 점검 때 확인합니다. 리뷰가 없으면 "미실시"로 적습니다.

## 9. 마일스톤과 릴리스

| 시점 | 태그 | 통과 조건·범위 (README·CONTRIBUTING 6·9장) |
|---|---|---|
| M1 설계 확정 | `v0.1-m1-design` | 주기표·ERD·API 확정. **통과**(2026-11-23) |
| M2 통합 검증 | `v0.5-m2-integration` | P0-핵심 순환이 BE·FE develop에서 끝까지 시연됨. 미달이면 P0-나머지·P1 이슈 열지 않음 |
| M3 MVP 검증 | `v0.8-m3-mvp` | P0·P1 완료 정의 + T·X 테스트 + 빈 DB 시나리오 A·B·격리 시연. 통과 뒤에도 P2는 PM이 승인한 A·B만(D-96, #323) |
| M4 기능 동결 | `v0.9-m4-freeze` | 완료 정의를 충족한 기능만. 이후 `FEATURE_FREEZE=true`, `fix/`·`docs/`만 |
| M5 최종 시연 | `v1.0-m5-demo` | 동결 이후 수정분만. 다른 팀원 PC에서 시연 |

날짜는 PM이 정했습니다(D-15 후속): M3 2026-12-03 13:00 · M4 기능 동결 2026-12-08(화) 13:00 (PM 변경 2026-12-07, chagok-backend#291 issuecomment-7476727127 — 이전 12-07 16:00 chagok-docs#365·14:00) · M5 2026-12-09 15:00 (chagok-docs#315 issuecomment-7365058224·#328). 릴리스는 **세 레포에 같은 날 같은 태그**를 답니다.

| | 팀원 PR (`feature/…` → develop) | 릴리스 PR (develop → main) |
|---|---|---|
| 누가 머지 | 확인한 팀원 | 형상관리자만 |
| CodeRabbit | 필요할 때 수동 요청 | 코드 레포는 자동 1회 (`release` 라벨) |
| 머지 방식 | Squash | Merge commit |
| 이슈 표기 | 본문 `Closes #번호`(최종) 또는 `Refs #번호`(부분, 이슈 열림 유지) | 본문 `Refs #번호` 또는 링크 (`Closes`·`Fixes`·`Resolves` 금지) |
| 브랜치 삭제 | 6.1 참고 | 누르지 않음 (develop 유지) |
| 이슈 close | `issue-close`가 닫음 | 없음 (열려 있으면 릴리스 점검에서 확인) |

**릴리스 날 순서** (형상관리자)

1. `chagok-release-check` 스킬로 세 레포를 함께 점검 (완료 정의, 짝 이슈가 둘 다 머지됐는지, 열린 P0 · P1 이슈, 범위 위반, 문서 · 코드, 구조 테스트, 포함 PR의 `Closes` 이슈가 닫혔는지)
2. `chagok-docs` 릴리스 PR → 형상관리자 확인 후 머지
3. `chagok-backend` · `chagok-frontend` 릴리스 PR → `release` 라벨 자동 → CodeRabbit 리뷰
4. 지적 분류 → 수정할 것은 `fix/` PR로 develop에 머지 → 모든 지적 해결 처리
5. 세 레포 main을 함께 받아 빈 DB에서 시나리오 A · B와 격리 시연 확인 → Merge commit
6. 세 레포에 같은 태그를 달고 GitHub Release "Generate release notes"

## 10. 문서와 코드 맞추기

M1 설계 확정 이후 명세를 바꾸는 순서 (CONTRIBUTING 7장, **확정**):

1. `chagok-docs`에 `결정` 이슈: 무엇을 왜 바꾸는지
2. `chagok-docs`에 문서 PR: 문서 수정 + `13_changelog`에 한 줄
3. 코드 레포에 코드 PR: 「문서 PR」 칸에 2의 링크
4. **문서 PR을 먼저(또는 같은 날) 머지**합니다. 코드가 문서보다 앞서 develop에 들어가지 않게.

| 문서 (chagok-docs) | 맞춰야 할 코드 | 지키는 방법 |
|---|---|---|
| 07 ERD | backend `db/migration/V*.sql`, `db/seed/demo_seed.sql`, Entity | 마이그레이션이 바뀌면 문서 PR 링크 필수(pr-check ❌). 이미 있는 버전 파일은 고치지 않고 새 번호로 |
| 08 API | backend Controller · DTO · ErrorCode, frontend `features/*/api.ts` · `types.ts` · `mocks/` | 08 표와 JSON 예시를 함께 수정하는 문서 PR, 반대쪽 담당에게 링크 공유. 자동 검사가 경고 |
| 04 주기 규칙 | backend `domain/cycle`, 04의 T 테스트 | 규칙을 바꾸면 테스트 기대값부터. 도메인관리 리뷰 필수 |
| 격리·인증 규칙 | backend 모든 정비소 데이터 조회, 인증·권한·계정 상태 | **08 9장의 X 테스트 전체.** 실패하면 머지 금지 |
| 09 화면 | frontend `src/pages` | 화면 ID와 페이지 파일 1:1 |
| 00 범위 | 존재하는 기능 전체 | 차례가 오지 않은 단계 · Non-goal 기능은 빈 화면 · 버튼 · API · 테이블로도 만들지 않음 |

**테스트 ID는 번호를 외우지 않고 원본에서 확인합니다.** 04의 T(주기)·R(예약)·H(정비 기록 수정)·K·L, 08 9장의 X(격리·역할·인증·계정 상태)가 원본이고, 결정에 따라 번호가 늘어납니다. 이슈 본문에 적힌 테스트 ID는 반드시 구현·실행합니다. (CONTRIBUTING 7장·CONVENTIONS 8장에는 지금 "T1~T21", "현재 X1~X21"처럼 번호가 함께 적혀 있습니다. 내용은 맞지만 번호가 바뀌면 원본을 따릅니다.)

08은 API마다 JSON 예시 블록을 둡니다. 값은 시드에서 가져오고, 필드 이름 · enum · 날짜 형식은 표와 글자까지 같게 씁니다. 프론트 `types.ts`·`mocks/`는 이 JSON을 기준으로 만듭니다. 예시는 08 안에만 두고 코드 레포에 복사하지 않습니다.

---
