# 04 Claude 스킬·에이전트 사용안내

> 기준: 2026-12-08, chagok-docs develop의 `.claude/rules`(`ai-rules.md`·`source-of-truth.md`)·`skills/` 8개·`agents/` 4개·`settings.json`, 코드 레포 `CLAUDE.md`·PR 템플릿과 대조.
> 규칙의 원본은 `.claude/rules/ai-rules.md`·`CONTRIBUTING.md`·각 `SKILL.md`·에이전트 파일이고, 이 문서는 들어온 사람이 **바로 쓰는 빠른 설명서**다. 세부 정책·전체 명령어는 GUIDE([01 환경·동기화](../../guide/GUIDE_01_개발환경_설치_AI설정동기화.md) · [02 협업·CI](../../guide/GUIDE_02_협업_Git_CI_릴리스.md) · [03 절차·검증](../../guide/GUIDE_03_개발작업_절차_검증.md) · [04 스킬·에이전트](../../guide/GUIDE_04_AI_스킬_에이전트_사용.md) · [05 FAQ](../../guide/GUIDE_05_FAQ_문제해결.md), 장 번호는 GUIDE 전체에서 이어진다). 다르면 원본 → GUIDE → 이 문서 순으로 맞다.
> 표기: **확정** / **결정 대기**(정책 아님) / **미구현**(사용 불가) / **미검증**(실행 근거 없음).

## 1. 시작 전 체크리스트

| | 준비 | 확인 |
|---|---|---|
| ☐ | GitHub Organization `OneMonthproJect` 초대 수락 | 세 레포가 보이는지 |
| ☐ | Git + Git Bash, `user.name`·`user.email` = 본인 GitHub | `git --version` |
| ☐ | GitHub CLI 인증 (스킬이 이슈·PR을 조회할 때 필요) | `gh auth status` |
| ☐ | JDK 21 · MySQL 8 (BE) / Node 22 LTS (FE) | [03](03_공통_클론_개발환경.md) |
| ☐ | **Claude Code 설치 + Claude 로그인** — 스크립트가 설치해 주지 않음 | `claude --version` |

GitHub 인증과 Claude 인증은 **별개**다(GUIDE 01 11장).

## 2. 처음 한 번: 클론 + 설정 (Git Bash, 작업 폴더를 만들 위치에서)

```bash
mkdir -p chagok && cd chagok
git clone https://github.com/OneMonthproJect/chagok-docs.git
bash chagok-docs/scripts/setup-workspace.sh OneMonthproJect
```

스크립트가 하는 일: 빠진 레포(backend·frontend) clone → 세 레포 `develop` 전환 → 두 코드 레포에 `.claude/rules·skills·agents` 복사 + `.claude/.synced-from` 기록. 내가 할 일: Claude Code 설치·로그인, `.env`·DB 준비([03](03_공통_클론_개발환경.md)), 5장 확인.

## 3. 이미 클론한 팀원: 최신화·동기화 — 한 명령 (chagok-docs#208)

작업 폴더(`chagok/`)에서. 작업 중인 레포(작업 브랜치·커밋 안 한 변경·갈라진 develop)는 건드리지 않고 건너뛰며 이유를 알려 준다. `stash`·`reset --hard`·`clean`·브랜치 전환·push·외부 도구 설치는 하지 않는다.

```bash
bash chagok-docs/scripts/update-workspace.sh --check   # 먼저 보기만(읽기 전용, fetch도 안 함)
bash chagok-docs/scripts/update-workspace.sh           # 적용: 안전한 최신화 → AI 설정 동기화 → 외부 도구 확인
```

- PowerShell: `& "C:\Program Files\Git\bin\bash.exe" chagok-docs/scripts/update-workspace.sh`
- 처음 한 번은 docs에 이 스크립트가 있어야 한다: `git -C chagok-docs switch develop && git -C chagok-docs pull --ff-only origin develop`
- **언제**: 형상관리자의 릴리스·배포 공지를 받은 뒤, 지금 작업을 커밋·push하고 Claude 세션을 끝낸 안전한 때. 진행 중인 세션은 기존 설정으로 마무리한다.
- 건너뛴 레포는 화면 안내대로 정리한 뒤 같은 명령을 다시 실행하면 그 레포만 처리된다. `--ff-only`가 안 되는(갈라진) develop은 강제로 맞추지 말고 형상관리자에게 문의한다.

## 4. 동기화가 하는 일

- 코드 레포의 `.claude/rules·skills·agents`는 **복사본**(커밋 안 됨). 고치지 말고 `chagok-docs`에서 `chore/` PR로 고친다(형상관리 리뷰). 손으로 고친 사본이 있으면 그 레포를 건너뛰고 알려 준다.
- 배포 기준은 **형상관리자가 승인·릴리스한 docs `origin/main`**. develop에만 있는 변경, 내 docs 브랜치·미커밋 내용은 복사되지 않는다. 그래서 develop에 머지된 규칙·스킬 변경은 **다음 docs 릴리스 뒤에** 팀원 PC에 퍼진다(지금 docs `main`은 2026-12-01 `e8671ef`, 릴리스 PR chagok-docs#369 대기 — [00](00_현재_개발현황.md) 3장).
- 내용이 같으면 다시 복사하지 않는다. 복사본 폴더의 관리 대상이 아닌 파일과 `~/.claude/` 개인 설정·스킬은 건드리지 않는다.
- `.claude/settings.json`·`CLAUDE.md`는 레포마다 커밋된 파일이고 **동기화 대상이 아니다**.
- 승인 버전 지정·되돌리기는 `--ref <커밋>`(형상관리자가 공지한 커밋). 옵션·실패 문구·복구는 GUIDE 01 14장·GUIDE 05 29장.

### 4.1 세션마다 읽히는 규칙

| 파일 | 내용 | 어디서 읽히나 |
|---|---|---|
| `.claude/rules/ai-rules.md` | AI만의 규칙(문서가 기준, 범위 밖·차례 안 된 기능 미리 만들지 않기, 승인된 P2 예외 확인 의무 — chagok-docs#399), 작업 등급 L0~L3, 작업 절차, 검증 재사용, 외부 도구 | 세 레포 모두(코드 레포는 사본) |
| `.claude/rules/source-of-truth.md` | 문서끼리 어긋날 때의 판단 순서, **승인된 P2 예외의 원문**(승인 근거·E4 Non-goal 한정 예외·계속 제외하는 것·#315 PM 답 조건·「그대로 지키는 원칙」) | 세 레포 모두(코드 레포는 사본) |
| 레포 `CLAUDE.md` | 그 레포에만 해당하는 것(코드 레포의 L3 대상·빌드 명령, docs는 원본 레포 규칙) | 그 레포 |

P2·Non-goal에 닿는 작업(이슈·구현·리뷰·범위 판정·릴리스 점검)은 하기 전에 **00 3.5(chagok-docs#396 머지 전이면 00 결정표 D-96·D-101)와 `source-of-truth.md`의 예외 원문을 확인하고 그대로 적용**한다. 범위·조건 밖이거나 둘이 다르면 진행하지 않고 보고한다(`ai-rules.md`).

## 5. 적용 확인

```bash
bash chagok-docs/scripts/update-workspace.sh --check
```

기대값: 세 레포 `최신`(작업 브랜치면 그 안내), 공용 AI 설정 두 레포 `최신 … (origin/main)`, 개인 폴더 `chagok-*` 경고 없음(있으면 지운다 — 옛 버전이 우선된다). 외부 도구는 없어도 정상(선택).

Claude Code에서: 열려 있던 세션은 끝내고 **새 세션**으로 코드 레포 루트에서 `claude` → 신뢰 확인 수락 → `/chagok` 입력 시 스킬 8개, `/agents`에 에이전트 4개.

결과는 GUIDE 01 28.3 회신 양식으로 형상관리자에게 보낸다.

## 6. 스킬 8개 · 에이전트 4개 (develop 원본 기준)

| 스킬 | 언제 | 주로 | 레포 |
|---|---|---|---|
| `chagok-scope-guard` | 새 기능·범위 추가·축소 의견 → 진행/쪼개기/결정 이슈/보류/거절. P2는 PM 승인 항목(#323 A·B, #335 E1~E6)만 예외, 동결 뒤 기능은 거절 | PM | docs |
| `chagok-issue-writer` | 기능 ID → BE·FE 짝 이슈 초안(생성은 사람) | 형상관리·PM, 도메인(분할 추천) | docs |
| `chagok-issue-coder` | 이슈 구현: 등급·계획 → **승인** → 구현·검증 → PR 본문 | 구현 담당 | backend·frontend |
| `chagok-bug-fix` | 명세와 다른 동작: 재현 → 원인 한 곳 → 최소 수정 + 재발 방지 테스트. **동결 뒤에도 쓴다** | 구현 담당 | backend·frontend |
| `chagok-pr-review` | develop PR 리뷰, 작성자 자가 점검(승인·머지 안 함) | 확인하는 팀원·작성자 | 해당 레포 |
| `chagok-spec-sync` | A 명세 변경 영향 · B 문서·코드 대조 · C API 계약 점검 (보고만) | 도메인관리·담당 | 세 레포 |
| `chagok-seed-data` | 시연 시드 `db/seed/` (DB 실행 안 함) | DB관리 | backend |
| `chagok-release-check` | 세 레포 develop → main 릴리스 전 점검(M4 동결·M5 시연 포함) | 형상관리 | 작업 폴더 |

| 에이전트 | 맡기는 때 | 싣는 스킬 | 쓰기 |
|---|---|---|---|
| `chagok-contract-checker` | diff에 Controller·DTO·ErrorCode·`api.ts`·`types.ts`·`mocks/` (PR 전), FE·BE 연결 직후, 릴리스 전 | spec-sync C | 없음 |
| `chagok-pr-reviewer` | **L2·L3 PR 올리기 직전 필수**, L1 선택, L0 안 씀 | pr-review | 없음 (승인·코멘트·머지 안 함) |
| `chagok-scope-keeper` | 12 백로그에 없는 기능, 지금 단계 밖 이슈를 만들기 전 | scope-guard | 없음 |
| `chagok-seed-builder` | 시드 작성·수정, 마일스톤 검증·시연 전 | seed-data | 시드 파일만 (**지시문 제한**, 설정 강제 아님) |

- 스킬 = 절차서(메인 대화), 에이전트 = 스킬을 싣고 별도 맥락·최소 도구로 맡는 보조 작업자(Claude Code 전용). 에이전트는 별도 맥락이라 승인된 P2 범위를 자기 파일에 짧게 다시 적어 두었다 — 자세한 조건은 위 4.1의 원문이 기준이다.
- 읽기 전용은 지시문·도구 목록으로 지켜진다. `settings.json`이 강제하는 것은 deny 패턴(Read 도구의 `.env`류·`secrets/`·`*.pem`, `git push origin main/develop…`·`git push --force/-f…` 형태, `gh issue delete`·`gh api` DELETE 등)과 커밋·push·PR·머지·리뷰·코멘트·이슈 생성·태그·Release, 브랜치·worktree·stash 삭제, 원격 ref prune, PR·이슈·라벨 상태 변경, `gh api` 쓰기의 확인 요청(ask)이다(#73). 패턴 밖의 push(예: upstream이 develop인 `git push`)는 ask만 받으므로 확인 창에서 대상 브랜치를 보고 거절한다(GUIDE 04 19.1). `settings.json` 변경은 L3이고 검토 이슈가 열려 있다(chagok-docs#145·#177·#178).
- 에이전트 결과는 제안이다. 사람의 리뷰·승인·머지를 대신하지 않는다.
- claude.ai는 스킬만(형상관리자가 배포하는 `chagok-*.skill`). 에이전트 대신 spec-sync 모드 C·pr-review 스킬을 쓴다(GUIDE 04 16장).

### 6.1 필요한 것만 부르기 · 토큰 아끼기 (chagok-docs#208)

규칙 원본은 `ai-rules.md` 「검증 재사용」·「외부 도구」, 사용법은 GUIDE 04 24.1 「토큰을 아끼는 요청 습관」·GUIDE 01 11.1(외부 도구 표)이다. 기억할 것 세 가지:

- 필수 호출(L2·L3 `pr-reviewer`, API diff면 `contract-checker`)은 그대로, 작은 일에는 에이전트를 부르지 않는다.
- 이미 돌린 빌드·테스트 결과(커밋 SHA·명령·결과)는 붙여 주고 "다시 돌리지 마" 한다.
- 외부 도구(RTK·Ponytail 등)는 선택이다. 상태 확인은 `bash chagok-docs/scripts/ai-tools.sh`, 쓰는 때는 GUIDE 01 11.1.

## 7. 역할별 추천 순서

| 역할 | 순서 |
|---|---|
| 공통 구현자 | `issue-coder`(계획 → 승인 → 구현) → API면 `contract-checker` → L2·L3면 `pr-reviewer` → PR. 동결 뒤에는 `bug-fix` 중심 |
| PM 김예린 | `scope-guard`/`scope-keeper` → `issue-writer` → 마일스톤 진행 확인, 대행 형상관리자 작업 승인(D-93) |
| 도메인관리 최은정 | `spec-sync` B → A → `issue-writer`(분할 추천) → `contract-checker`(PR 대조) |
| 백엔드 (김예린·이영주·김동윤, 최은정 일부) | `issue-coder` → `contract-checker` → `pr-reviewer`, 버그는 `bug-fix` |
| 프론트 (최은정·이재성) | `issue-coder` → `contract-checker`(`api.ts`·`types.ts`·`mocks/`) → `pr-reviewer` |
| 형상관리 (주 김동윤 — 지금은 부재, 대행 최은정 2026-11-30~) | `pr-review`/`pr-reviewer` → 마일스톤 때 `release-check`, AI 설정 변경 시 동기화 공지·`.skill` 재배포. 대행자는 같은 스킬·일을 하되 **자기 작업은 PM 승인**(CONTRIBUTING 11장, D-93) |
| DB관리 이영주·이재성 | `spec-sync` B(07 ↔ 마이그레이션) → `seed-data`/`seed-builder` → `pr-reviewer` |

역할·소속은 **확정**(D-14). 누가 어느 영역을 실제로 구현했는지는 [01](01_P0_핵심기능_담당배정.md). 「보조 DB관리」의 대행 범위는 기준 문서에 정의가 없다(❓, GUIDE 04 24.8 추천안은 정책 아님) — 과거 예외를 재사용하지 않는다.

## 8. 가장 자주 쓰는 명령 (Claude Code 대화창, `<번호>`만 바꾸기)

```text
chagok-backend#<번호> 이슈를 chagok-issue-coder로 구현해줘. 먼저 작업 등급과 계획(범위·파일·책임 배치·테스트·위험)을 보여 주고, 내가 승인하면 구현해. 커밋·push는 내가 확인한 뒤에.
```
```text
계획 승인합니다. 승인한 범위만 구현하고 테스트를 함께 써줘. 계획과 달라져야 하면 멈추고 다시 보고해. 끝나면 ./gradlew build 결과와, DB에 닿으면 빈 테스트 DB로 dbTest 결과를 PASS·FAIL·SKIPPED로 보여 줘.
```
```text
PR 올리기 전 점검을 해줘: 실행한 빌드·테스트 결과를 PASS·FAIL·SKIPPED·미실행으로 나누고, 조건에 맞으면 chagok-contract-checker와 chagok-pr-reviewer를 차례로 돌려 결과를 보여 줘. 커밋·push는 하지 마.
```
```text
chagok-bug-fix로 chagok-backend#<번호> 버그를 봐줘. 먼저 04·05·08 근거로 기대 동작을 정리하고, 재현 방법과 원인만 보고해. 고치는 범위가 원인 한 곳을 넘으면 계획을 먼저 보여 줘.
```
```text
chagok-pr-reviewer 에이전트에게 현재 브랜치를 읽기 전용으로 검토하도록 맡겨줘.
CI 결과, 심각도별 지적, 근거 문서, 직접 확인할 테스트를 보고해줘. 코드 수정·승인·댓글 게시·머지는 하지 마.
```
```text
chagok-spec-sync 모드 C로 API 05·06의 08 명세, 백엔드 DTO, 프론트 types.ts를 비교해줘. 일치·불일치·미검증을 구분하고 수정은 하지 마.
```
```text
지금까지의 작업을 인수인계 메모로 정리해줘: 이슈 번호와 브랜치, 승인받은 계획, 끝난 것, 남은 것, 실행한 검증과 결과(PASS·FAIL·SKIPPED·미실행), 미커밋 변경 파일 목록(git status), 다음에 할 첫 명령. 이 메모를 이슈 댓글로 올릴 수 있게 써 줘. 올리는 건 내가 할게.
```

역할별 명령(PM·도메인·BE·FE·형상관리·DB·버그·리뷰)은 GUIDE 04 24장.

## 9. 작업 등급 L0~L3 (원본: ai-rules 「작업 등급」)

**건드린 대상으로 정한다(파일 수 아님). 애매하면 위 등급.**

| 등급 | 대상 (예) | 계획·승인 | 에이전트 | AI가 직접 돌리는 검증 |
|---|---|---|---|---|
| L0 | 오타·주석·링크 | 한 줄 알리고 진행 | 없음 | 바뀐 종류만 |
| L1 | 화면 문구·배치, README·가이드, 국소 코드 | 3~5줄 요약 → **승인** | `pr-reviewer` 선택 | BE `./gradlew build` / FE `npm run lint && npm test && npm run build` |
| L2 | Controller·DTO·ErrorCode·`api.ts`·`types.ts`·`mocks/`·`cycle`·Entity·Service 업무 규칙, 기준 문서 정책, 스킬 호출 조건·절차 | 전체 계획 → **승인** | `pr-reviewer` **필수**, API면 `contract-checker` | `build` + `dbTest`(DB에 닿으면) + 관련 T·R·X |
| L3 | `db/migration`·`db/seed`, 인증(`global/auth`·`SecurityConfig`·토큰), 권한(403), 개인정보(마스킹·로그), 정비소 격리(`getOwned`·`shopId`), CI·`scripts`·`.github/`, `settings.json` | L2 + 위험·되돌리기 → **승인** | L2와 같음 + 작성자가 아닌 사람의 리뷰(DB는 DB관리, CI·settings는 형상관리) | L2 + 대상별 고위험 검증(GUIDE 03 20.2) |

- **ErrorCode**: ai-rules는 L2, backend `CLAUDE.md`는 이 레포의 L3 대상으로 적었다. 백엔드에서는 **L3로 다룬다**(더 엄격한 쪽, 「애매하면 위 등급」). 원본끼리 표기가 다른 것은 정리 후보다. 프론트 `client.ts`의 인증·오류 처리와 로그인 가드는 L3(frontend `CLAUDE.md`).
- CI(pr-check, backend-ci build+dbTest+커버리지 요약, frontend-ci lint·test·build·번들 예산 + e2e — D-105)는 등급과 무관하게 모든 PR에서 돈다.
- 커밋·push·PR·머지·이슈 생성은 등급과 관계없이 사람이 확인한다.

흐름: 분석 → 계획 보고 → **개발자 승인** → 구현 → 검증 → 결과 보고 → PR 준비 → **사람의 확인·머지**

## 10. 이슈 착수부터 머지까지

1. 배정된 이슈·완료 정의·테스트 ID 확인 → 2. 선행·짝 이슈 확인 → 3. 3장으로 develop 최신화 →
4. 브랜치(동결 뒤에는 `fix/`·`docs/`만 — [03](03_공통_클론_개발환경.md) 3장):
   ```bash
   git switch develop && git pull --ff-only origin develop
   git switch -c fix/#<그 레포 이슈번호>-<영문-소문자-이름>     # 동결 전 기능은 feature/
   ```
5. `issue-coder`(버그면 `bug-fix`)로 분석 → 6. 등급 판정 → 7. 계획 보고 → 8. **승인** → 9. 승인 범위만 구현 → 10. 자체 검증 →
11. `contract-checker`(조건) → 12. `pr-reviewer`(L2·L3) → 13. 문서 변경 필요하면 chagok-docs 문서 PR 먼저 또는 함께 → 14. 결과 보고 →
15. **사람이 확인 후** 커밋·push·PR(base `develop`, 제목 `[#번호] …`, 본문 첫 줄 `Closes #번호`, 일부 완료면 `Refs #번호` — D-71, PR Assignee는 비움) → 16. CI ✅ + 팀원 확인(두 레포 함께 실행) →
17. 리뷰 → 수정 → 재검증 → 최종 승인(D-93, 승인자는 CONTRIBUTING 11장 「독립 검토」) → 18. (`Closes` 최종 PR) 확인한 팀원이 `done-verified` → 19. **사람이** Squash merge → 20. PR 「AI 사용」 기록·인수인계

## 11. PR 전 필수 확인

- [ ] 실행한 검증만 적었다: BE `./gradlew build`(+ `dbTest`), FE `npm run lint && npm test && npm run build`(+ e2e). **SKIPPED·미실행은 통과가 아니다**
- [ ] 이슈의 테스트 ID(04의 T·R·H·K·L, 08 9장의 X — 번호는 원본에서 확인)를 구현·실행했다. 08 9장 X 실패면 머지 금지
- [ ] `contract-checker`(API 변경 시), `pr-reviewer`(L2·L3) 결과를 확인했다
- [ ] 「문서 PR」 칸: 링크 또는 「문서 변경 없음」
- [ ] 테스트를 통과시키려고 검증·보안·ArchitectureTest를 약하게 바꾸지 않았다
- [ ] AI 공동 작성자 표기(AI 이름을 넣은 `Co-authored-by` 트레일러, AI 메일 주소, AI 생성 안내 문구)가 없다 — pr-check가 막는다(CONTRIBUTING 4장)
- [ ] CI ❌면 머지하지 않는다. CI·에이전트가 통과해도 머지는 사람이 확인 후

## 12. AI 사용 기록 (CONTRIBUTING 5장, D-67)

- **PR 본문 「AI 사용」 칸**에 「없음」/「있음」을 반드시 체크하고, 있음이면 한 줄: `| 날짜 | 레포#이슈 | 스킬·에이전트 | 한 일 | 사람이 바꾼 것 |` (에이전트는 `chagok-pr-reviewer (에이전트)`). 코드 레포 PR 템플릿도 이 방식이다.
- [`docs/records/AI_USAGE_AI활용기록.md`](../../records/AI_USAGE_AI활용기록.md)에는 **통합 담당(최은정)이 하루 단위로** 모은다. 팀원은 작업마다 AI_USAGE 전용 이슈·PR을 만들지 않는다.
- PR이 없는 AI 작업은 그 작업이 남긴 이슈 본문 또는 대상 이슈·PR 댓글에 같은 형식의 한 줄을 남기고, 후속 PR은 이미 통합된 줄을 참조만 한다.

## 13. 하지 않는 것

- 코드 레포의 `.claude/rules·skills·agents` 복사본 수정, `.env`·`secrets/`·키 파일을 AI에게 읽히기(설정은 일부 패턴만 막는다)
- `main`·`develop` 직접 push, force push, 승인 없는 범위 확대, 차례가 오지 않은 단계·승인되지 않은 P2·Non-goal 기능 미리 만들기, 동결 뒤 새 기능
- AI에게 머지·승인을 맡기기. AI는 사용자가 레포와 PR 번호를 지정하지 않으면 `main` 머지를 하지 않는다(D-71). 이슈 닫기·라벨 변경·브랜치 삭제(`git branch -D`·`gh issue close`·`gh api` 쓰기)도 맡기지 않기를 권한다 — 확인(ask)이 걸리고 `gh issue delete`·`gh api` DELETE는 막히지만(deny), 패턴 밖 형태는 확인 없이 실행될 수 있다(GUIDE 04 19.1. 권장이며 원본 금지 조항은 아님)
- 자기가 작성한 PR을 자기가 승인하기(대행 형상관리자 포함 — 승인자는 CONTRIBUTING 11장 「독립 검토」)
- DB 직접 실행·변경, 머지된 Flyway 파일 수정, 문서를 코드 레포에서 고치기, 코드에 맞춰 문서 고치기

**브랜치 정리 (D-66)**: 팀원 PR이 머지돼도 작업 브랜치는 바로 지우지 않는다. 마일스톤 점검 또는 형상관리자 요청 때 「정리 검토 가능」이면서 형상관리자가 승인한 원격 브랜치만 사람이 지운다(내 PC의 로컬 브랜치는 각자 정리). 릴리스 PR에서는 Delete branch를 누르지 않는다. 자세한 것은 GUIDE 02 6.1·CONTRIBUTING 2장.

## 14. 아직 없는 것 · 정해지지 않은 것 (2026-12-08)

| 대상 | 상태 |
|---|---|
| `chagok-branch-audit` 스킬 | **미구현** — `SKILL.md` 없음. 판정 기준은 D-66으로 확정. 부르지 않는다 (브랜치 조회는 GUIDE 04 24.6의 읽기 전용 명령) |
| ErrorCode 등급 표기(ai-rules L2 / backend `CLAUDE.md` L3) | 표기 정리 후보 — 백엔드에서는 L3로 다룬다(9장) |
| `settings.json` deny·ask 보강 | PowerShell 도구 deny·ask는 chagok-docs#404로 반영(2026-12-08). 남은 훅·패턴 검토는 chagok-docs#177·#178 → FOLLOWUP FU-11, L3 |
| claude.ai `.skill` 최신 배포 | **미확인** — 스킬이 바뀐 docs 릴리스 뒤 형상관리자가 재배포한다(GUIDE 01 28.1) |
| 보조 DB관리 대행 범위 | ❓ 정의 없음(7장) |

이미 정해져 지금 운영 중인 것: 브랜치 정리·사후 리뷰·검증 근거·CodeRabbit 판정(D-66, CONTRIBUTING 2·5·6장 — CodeRabbit은 릴리스 PR과 `review-me` PR에서 돌고 처리 결과는 [DEV_REVIEW_CodeRabbit](../../records/DEV_REVIEW_CodeRabbit.md)), PR 없는 AI 작업 기록(D-67), 프론트 인증 운영(D-68), 마일스톤 날짜(00 8장), 코드 레포 CODEOWNERS(`.github/`만, 형상관리).

## 15. 더 보기

- GUIDE: [01 환경·동기화](../../guide/GUIDE_01_개발환경_설치_AI설정동기화.md)(11~15·28장) · [02 협업·CI·릴리스](../../guide/GUIDE_02_협업_Git_CI_릴리스.md)(6~10장) · [03 절차·검증](../../guide/GUIDE_03_개발작업_절차_검증.md)(4·20~22장) · [04 스킬·에이전트](../../guide/GUIDE_04_AI_스킬_에이전트_사용.md)(16~19·23~27장) · [05 FAQ](../../guide/GUIDE_05_FAQ_문제해결.md)(29장)
- [03 클론·환경](03_공통_클론_개발환경.md) · [05 협업 절차](05_공통_협업_개발절차.md) · [CONTRIBUTING](../../../CONTRIBUTING.md) · [ai-rules](../../../.claude/rules/ai-rules.md) · [source-of-truth](../../../.claude/rules/source-of-truth.md)
