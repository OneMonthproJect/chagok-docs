# 차곡 안내 — 개발 환경 설치 · 최신화 · AI 설정 동기화

> [GUIDE 레포 구조 · 협업 규칙 · AI 스킬 안내](GUIDE_레포구조_협업규칙_AI스킬안내.md)의 주제별 안내다. **장 번호(11·12·13·14·15·28장)는 GUIDE 원래 번호 그대로**라 다른 문서의 「GUIDE n장」 참조가 그대로 통한다.
> 언제 읽나: 처음 PC를 준비할 때, 세 레포와 공용 AI 설정을 최신으로 맞출 때, `.claude/` 설정을 바꾼 뒤 팀원에게 퍼뜨릴 때.
> 이 안내와 원본(`CONTRIBUTING.md`·`CONVENTIONS.md`·`.claude/rules/ai-rules.md`·각 `SKILL.md`·에이전트 파일)이 다르면 원본이 기준이다(GUIDE 0장). 상태 표기(확정·결정 대기·미구현·미검증·💡·❓)도 GUIDE 0장과 같다.

---

## 11. Claude Code 사전 준비와 설치

**설정 스크립트는 Claude Code 프로그램을 설치하지 않습니다.** 아래는 각자 준비합니다.

| 준비물 | 확인 방법 | 비고 |
|---|---|---|
| GitHub 계정 + Organization `OneMonthproJect` 초대 수락 | GitHub에서 세 레포가 보이는지 | 레포가 공개라 clone은 되지만, push·PR·라벨에는 팀원 권한이 필요. 권한 문제는 형상관리자에게 |
| Git + Git Bash | `git --version` | 스크립트는 Git Bash(bash) 기준. `git config --global user.name`·`user.email`을 본인 GitHub 계정과 같게 |
| GitHub CLI `gh` + 인증 | `gh --version`, `gh auth status` | 일반 개발은 선택. 스킬이 이슈·PR을 조회할 때(`gh issue view`, `gh pr diff`) 필요. PM·형상관리·리뷰어는 사실상 필요 |
| JDK 21 · MySQL 8 | `java -version` | 백엔드 |
| Node.js 22 LTS · npm | `node -v`, `npm -v` | 프론트 |
| **Claude Code** | `claude --version` | Anthropic 공식 설치 안내(Claude Code 문서)를 따라 각자 설치. Claude Code를 쓸 수 있는 **Claude 계정**과 로그인이 필요(요금제·조직 권한은 각자 확인) |
| claude.ai (선택) | 웹 로그인 | 스킬만 사용. 16장 |

개인 Claude 설정은 레포의 `.claude/settings.local.json`에 둡니다(커밋되지 않음). 공용 `settings.json`은 고치지 않습니다(L3).

**인증은 두 가지가 따로입니다.** GitHub 인증(`gh auth login`, Git 자격 증명)은 레포 접근용이고, Claude 인증(Claude Code 첫 실행 때 로그인)은 AI 사용용입니다. 하나가 된다고 다른 하나가 되지 않습니다.

### 11.1 외부 AI 도구 (모두 선택, chagok-docs#208)

**설치하지 않아도 차곡 개발은 그대로 됩니다.** 차곡 스킬 8개·에이전트 4개가 기본이고, 아래 도구는 필요한 사람만 개인 폴더에 설치합니다. 지킬 것(차곡 규칙 우선, 상태 바꾸는 명령에 RTK 금지, 보안 근거 축약 금지 등)은 `ai-rules.md` 「외부 도구」가 원본입니다.

설치 상태 확인(읽기 전용)과 스킬 설치·제거는 `scripts/ai-tools.sh`로 합니다. 스킬은 **검토한 커밋에 고정**해 `~/.claude/skills/`에 파일만 복사하고, 훅·settings·권한은 건드리지 않습니다. 이미 있으면 건너뜁니다. 설치 전에 받은 스킬 폴더의 **내용 해시**를 스크립트의 고정값과 비교하고, 심볼릭·하드 링크나 실행 파일이 있으면 설치하지 않습니다. 레포 최상위의 `LICENSE*`·`NOTICE*`·`COPYING*`는 함께 복사합니다(Apache-2.0의 NOTICE 고지). 설치한 파일 목록은 `.chagok-pin`에 남습니다. 이 해시는 받은 내용이 **고정 커밋의 내용과 같은지**만 확인할 뿐 원본 레포의 안전을 보증하지 않습니다(검토 기록은 `ai-tools.sh` 머리 주석, 고정 커밋을 바꿀 때는 형상관리 리뷰). 이 확인이 들어가기 전(#265 이전)에 설치한 스킬은 `check`에 「옛 설치 기록」으로 나오고, `remove --force` 후 다시 `install`하면 됩니다. GNU tar가 필요합니다(Git Bash 기본).

```bash
# 작업 폴더(chagok/)에서
bash chagok-docs/scripts/ai-tools.sh                       # 상태만 확인
bash chagok-docs/scripts/ai-tools.sh install ponytail      # 고른 것만 설치 (caveman · react-best-practices도 같은 방식)
bash chagok-docs/scripts/ai-tools.sh remove ponytail       # 이 스크립트로 설치했고 손대지 않은 것만 제거
bash chagok-docs/scripts/ai-tools.sh remove --force ponytail  # 설치 뒤 고친·추가한 파일이 있어도 제거(필요한 파일은 먼저 옮김)
```

| 도구 | 언제 부르나 (필요할 때만) | 출처 · 고정 버전 · 라이선스 | 설치 | 제거 |
|---|---|---|---|---|
| RTK | 긴 `git log`·`git diff` 출력 요약. lint·test·`--stat`은 실측상 오히려 늘어 쓰지 않음 | [rtk-ai/rtk](https://github.com/rtk-ai/rtk) 1.2.1, Apache-2.0(엔진 일부 BUSL-1.1) | `winget install --id rtk-ai.rtk -e --version 1.2.1` (패키지·버전은 `winget show`로 확인, 설치 자체는 기존 설치본이라 재실행 안 함). **`rtk init`(훅)·`rtk telemetry enable`은 하지 않음** | `winget uninstall --id rtk-ai.rtk -e` (미실행) |
| Ponytail | 일반 구현·기존 코드 재사용·국소 버그 수정에서 `/ponytail lite` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) `ebd8654`, MIT | `ai-tools.sh install ponytail` (스킬만. 공식 플러그인판은 매 세션 켜져 쓰지 않음) | `ai-tools.sh remove ponytail` |
| Caveman | 진행 상황·인계·결과 보고를 짧게 `/caveman`. 정책·보안 근거·검증 결과는 줄이지 않음 | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) `e74a11c`, Apache-2.0 | `ai-tools.sh install caveman` (스킬만. 플러그인·CLI판은 훅·상시 모드·텔레메트리가 켜져 쓰지 않음) | `ai-tools.sh remove caveman` |
| React Best Practices | React 구조·Hook·렌더링·데이터 요청·성능 변경. `server-*`·RSC·Next.js 전용 규칙은 적용 안 함 | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills/tree/main/skills/react-best-practices) `5a37a63`, MIT(SKILL.md 머리말·README 표기. 레포에 LICENSE 파일은 없음 — 우리는 재배포하지 않고 각자 원본에서 받음) | `ai-tools.sh install react-best-practices` (폴더 이름 `vercel-react-best-practices`) | `ai-tools.sh remove react-best-practices` |
| Context7 | 라이브러리 버전 차이·새 API·불확실한 기술 정보. 레포의 실제 버전 우선, 질의에 코드·개인정보 넣지 않음 | [upstash/context7](https://github.com/upstash/context7) `ctx7` 0.13.1, MIT. **외부 서버로 질의, OAuth·API 키** | `npx ctx7@0.13.1 setup --claude` (공식 명령. **이 PR에서 실행해 보지 않음 — 미검증**) | `npx ctx7@0.13.1 remove` (미검증) |
| Playwright MCP | UI·사용자 흐름 변경의 브라우저 확인(이미 쓰는 것). worktree마다 자기 포트·브라우저 | Claude Code 공식 플러그인 `playwright@claude-plugins-official` | `/plugin`에서 설치 | `/plugin`에서 끔 |
| `/security-review` | L3 인증·권한·개인정보·격리 변경의 **추가** 검토. L3 검증·pr-reviewer·CODEOWNER 리뷰를 대신하지 않음 | Claude Code 기본 명령 | 없음 | — |
| skill-creator | 차곡 스킬을 만들거나 고칠 때만(원본은 `chagok-docs/.claude/skills/`) | claude.ai 기본 스킬 | 없음 | — |
| Web Design Guidelines | **보류** — 출처 레포·스킬에 라이선스 표기가 없음. 표기가 생기면 다시 검토 | vercel-labs/agent-skills | — | — |
| webapp-testing | **쓰지 않음** — Playwright MCP와 중복, Python 의존, Windows에서 하위 서버 프로세스가 남는 문제 | anthropics/skills | — | — |

- 외부 도구가 없거나 실패하면 그 도구 없이 차곡 절차대로 진행합니다. 도구 때문에 작업을 멈추지 않습니다.
- 고정 버전을 바꾸려면 출처를 다시 검토한 뒤 `ai-tools.sh`의 커밋 값을 고치는 docs PR(L3, `scripts/`)로 합니다.

## 12. 최초 클론과 환경 설정 (처음 한 번)

**Git Bash에서, 작업 폴더를 만들 위치(예: 문서 폴더)에서** 실행합니다.

```bash
mkdir -p chagok && cd chagok
git clone https://github.com/OneMonthproJect/chagok-docs.git
bash chagok-docs/scripts/setup-workspace.sh OneMonthproJect
```

| 스크립트가 하는 일 (`setup-workspace.sh`) | 내가 직접 하는 일 |
|---|---|
| 작업 폴더에 없는 레포만 clone (`chagok-backend`, `chagok-frontend`) | Claude Code 설치·로그인, `gh auth login` |
| 세 레포를 `develop`으로 전환 | `.env`(백엔드)·`.env.local`(프론트) 만들기, 로컬 MySQL DB 만들기 ([STARTER 03](../etc/STARTER/03_공통_클론_개발환경.md)) |
| `sync-claude.sh`를 불러 두 코드 레포에 `.claude/rules·skills·agents` 복사, `.claude/.synced-from` 기록 | 동기화 결과 확인(15장), Claude Code에서 스킬 목록 확인 |

PowerShell에서는 `& "C:\Program Files\Git\bin\bash.exe" chagok-docs/scripts/setup-workspace.sh OneMonthproJect`처럼 Git Bash로 부릅니다. 백엔드·프론트 실행·테스트 명령은 [STARTER 03](../etc/STARTER/03_공통_클론_개발환경.md)(원본: 각 레포 README)에 있습니다.

## 13. 이미 클론한 팀원의 최신화 — 한 명령 (chagok-docs#208)

이미 세 레포가 있으면 **다시 clone하지 않습니다.** Git Bash, 작업 폴더(`chagok/`)에서 아래 한 줄이면 됩니다. 진행 중인 작업은 건드리지 않습니다.

```bash
bash chagok-docs/scripts/update-workspace.sh            # 적용
bash chagok-docs/scripts/update-workspace.sh --check    # 먼저 보기만(읽기 전용, fetch도 안 함)
```

PowerShell에서는 `& "C:\Program Files\Git\bin\bash.exe" chagok-docs/scripts/update-workspace.sh`(작업 폴더에서). 2026-11-28 확인 범위: Git Bash는 적용·`--check` 모두 시험 환경에서, PowerShell 5.1은 `--check`만(적용 모드는 미검증 — 같은 bash를 부르므로 동작은 같을 것으로 봄).

**처음 한 번만**(내 `chagok-docs`에 이 스크립트가 아직 없을 때): docs를 develop 최신으로 받은 뒤 위 명령을 씁니다.

```bash
git -C chagok-docs status --short          # 비어 있어야 함(있으면 먼저 내 브랜치에 커밋)
git -C chagok-docs switch develop && git -C chagok-docs pull --ff-only origin develop
```

| 스크립트가 하는 일 | 하지 않는 일 |
|---|---|
| ① 세 레포의 브랜치·커밋 안 한 변경·push 안 한 커밋 확인 ② `git fetch origin` ③ **develop에 있고, 커밋 안 한 변경이 없고, 원격과 갈라지지 않은 레포만** fast-forward ④ `sync-claude.sh`로 AI 설정 동기화(14장) ⑤ `ai-tools.sh`로 외부 도구 상태 확인(11.1, 설치 안 함) | 브랜치 전환, `stash`·`reset`·`clean`, push, 브랜치 삭제, 외부 도구 설치, 권한 설정 변경 |

| 화면에 나오는 말 | 뜻과 할 일 |
|---|---|
| `작업 브랜치라 전환하지 않음` | 내 `feature/…` 작업은 그대로 둡니다. 작업을 커밋·push하고 안전한 때 develop으로 돌아와 다시 실행 |
| `건너뜀: 커밋하지 않은 변경 n개` | 그 레포만 건너뜀. 내 작업 브랜치에 커밋한 뒤 다시 실행(`stash`·`reset`으로 지우지 않음) |
| `건너뜀: 로컬 develop에 원격에 없는 커밋` | 갈라진 상태. 강제로 맞추지 말고 형상관리자에게 문의 |
| `최신화: 커밋 n개 반영` / `최신` | 정상 |

- 안전하지 않은 레포만 건너뛰고 나머지는 계속합니다(종료 코드 1). 문제를 정리한 뒤 같은 명령을 다시 실행하면 그 레포만 처리됩니다.
- **Claude 세션을 쓰는 중이면** 그 세션은 기존 설정으로 마무리하고, 끝난 뒤 실행합니다. 적용은 **새 세션부터**입니다(14장).
- 브랜치를 새로 만들 때의 develop 최신화는 21장 4단계 그대로입니다.

## 14. Claude 설정 동기화

| 원칙 | 내용 |
|---|---|
| 원본 | `chagok-docs/.claude/rules·skills·agents` 한 곳 |
| 배포 기준 | **승인·릴리스된 docs `origin/main`**(형상관리자가 머지한 버전). develop에만 있는 변경, 내 docs 작업 트리·작업 브랜치·미커밋 내용은 배포되지 않음 |
| 복사본 | `chagok-backend`·`chagok-frontend`의 `.claude/rules·skills·agents`(+ `.synced-from`). `.gitignore`로 커밋되지 않음. **대상 판별은 폴더 이름이 아니라 origin 주소**(작업 트리 최상위이고 origin 레포 이름이 `chagok-backend`·`chagok-frontend`면 대상 — 대소문자·소유자는 보지 않음, origin이 없거나 Git 레포가 아니면 폴더 이름. `upstream` 등 origin이 아닌 이름의 remote는 보지 않음) — 그래서 작업 폴더의 코드 레포 worktree(`.wt-*`)도 받을 수 있고, 폴더 이름만 같고 origin 레포 이름이 다른 레포·레포 안 하위 폴더·`.git`·bare 레포·Git이 읽지 못한 레포(safe.directory 등)는 건너뜀. 폴더 이름이 `chagok-backend`·`chagok-frontend`인데 건너뛰었으면 실패(종료 코드 1)로 알림(chagok-docs#211) |
| 복사본 수정 | **하지 않습니다.** 코드 레포 settings.json이 AI의 복사본 Edit을 막습니다. 손으로 고친 파일이 있으면 동기화가 그 레포를 건너뛰고 알려 줍니다 |
| `settings.json` | 레포마다 커밋된 파일. **동기화 대상이 아닙니다** |
| 같은 버전 | rules·skills·agents **내용**이 같으면 복사하지 않습니다(docs에 다른 문서만 머지돼도 다시 복사하지 않음) |
| 개인 파일 | 복사본 폴더에 있는 관리 대상이 아닌 파일, `~/.claude/` 개인 스킬·설정은 건드리지 않습니다 |
| 실패 | 원본을 확인하지 못하면 아무것도 바꾸지 않고 멈춥니다. 폴더 교체 중 실패하면 원래대로 되돌립니다 |

**왜 복사인가**: Claude Code는 다른 폴더의 에이전트를 불러오지 않고, 스킬도 Claude Code를 실행한 레포의 `.claude/`에서 불러옵니다. 복사본은 커밋되지 않으므로 원본은 여전히 하나입니다.

보통은 13장 한 명령이 동기화까지 합니다. 동기화만 따로 할 때(작업 폴더 `chagok/`에서, 먼저 `git -C chagok-docs fetch origin`):

```bash
bash chagok-docs/scripts/sync-claude.sh chagok-backend chagok-frontend            # 두 레포
cd chagok-backend && bash ../chagok-docs/scripts/sync-claude.sh                    # 코드 레포 루트에서 그 레포만
cd .wt-<이슈> && bash ../chagok-docs/scripts/sync-claude.sh                      # 코드 레포 worktree: 만든 뒤 한 번(update-workspace.sh는 worktree를 돌지 않음)
bash chagok-docs/scripts/sync-claude.sh --check chagok-backend chagok-frontend    # 읽기 전용 확인
```

| 옵션 | 쓰는 때 |
|---|---|
| `--ref <커밋>` | 형상관리자가 공지한 **승인 버전**으로 맞추거나, 문제가 생겨 **이전 승인 버전으로 되돌릴 때**. `origin/develop`·`origin/main`에 머지된 커밋만 받습니다(미머지 커밋은 거부). **머지됐는지만 확인할 뿐 승인 증명은 아닙니다** — 어느 커밋이 승인 버전인지는 형상관리자 공지(28.1)로 정합니다. 형상관리자가 릴리스 전 develop 설정을 미리 확인할 때는 `--ref origin/develop` |
| `--check` | 파일·Git 상태를 바꾸지 않고 `최신` / `갱신 필요` / `손댄 사본`만 보여 줌 |
| `--force` | 손으로 고친 사본이 있어도 진행. 고친 파일은 작업 폴더 `.claude-sync-backup/`에 보관 |

덮어쓰기 규칙:
- 지난 동기화 기록(`.claude/.synced-from`)이 있으면, 그때 복사한 내용과 다른 파일과 **원본에 새로 생긴 파일과 같은 이름으로 내가 만든 파일**을 「손댄 파일」로 봅니다. 손댄 파일이 있으면 그 레포는 건너뛰고(`--force`면 백업 뒤 덮어씀), 원본에 없는 개인 파일은 지우지 않습니다.
- 기록이 없거나 그 커밋을 찾지 못하면(처음 설치, 기록 삭제) 손댔는지 알 수 없으므로 `--force` 없이도 진행하되, **원본과 다른 기존 파일은 덮어쓰기 전에 `.claude-sync-backup/`에 보관**하고 그 밖의 파일은 지우지 않습니다.
- 시험: `bash chagok-docs/scripts/tests/sync-tools-test.sh`(임시 폴더에서만, 네트워크 없이는 `--offline`).

- `update-workspace.sh`도 같은 `--ref`·`--check`·`--force`를 받습니다.
- `chagok-docs`에서는 동기화하지 않습니다(원본이 그 레포에 있음).

**처음 온 팀원이 함께 읽을 것**: `CONTRIBUTING.md`(협업, 0장부터), `CONVENTIONS.md`(백엔드 1~6장, 프론트 7장 — 내가 주인이 될 패키지 위치 확인), 내 코드 레포의 `CLAUDE.md`와 `.claude/rules/ai-rules.md`, 내 [개인 가이드](../etc/STARTER/PERSONAL). 지금은 배정된 이슈로 21장 절차를 바로 따릅니다.

## 15. 적용 버전 확인 (읽기 전용)

```bash
bash chagok-docs/scripts/update-workspace.sh --check
```

| 항목 | 기대값 |
|---|---|
| 1. 레포 상태 | 세 레포 `최신`(작업 브랜치면 그 안내) |
| 2. 공용 AI 설정 | 두 레포 `최신 … → <커밋> (origin/main)` |
| 3. 외부 도구 | 필요한 것만 `있음`. 없어도 정상(선택) |
| 개인 폴더 경고 | `~/.claude/skills/`에 `chagok-*`가 있으면 경고가 나옵니다. 지웁니다 — 같은 이름이면 개인 폴더가 레포보다 우선해 옛 버전이 쓰입니다 |

`.claude/.synced-from`에는 `<커밋> (<기준>)`, `sha <전체 커밋>`, `tree <rules·skills·agents 내용 해시>`가 적힙니다. **정상 동기화한 때에만** 바뀝니다. 옛 형식(`a1ef976 (develop)` 한 줄)은 다음 동기화 때 새 형식으로 바뀝니다(파일이 같으면 기록만).

**Claude Code 안에서 확인** — 열려 있던 세션은 끝내고 **새 세션**으로(코드 레포 루트에서 `claude` → 처음 뜨는 작업 공간 신뢰 확인 수락):
- 입력창에 `/chagok`을 치면 스킬 8개가 보여야 합니다.
- `/agents`를 열면 프로젝트 에이전트 4개(`chagok-contract-checker`·`chagok-pr-reviewer`·`chagok-scope-keeper`·`chagok-seed-builder`)가 보여야 합니다.
- 안 보이면 29장 FAQ "스킬이 목록에 보이지 않으면".

## 28. 설정 변경 시 동기화·재배포·팀원 확인

### 28.1 스킬·규칙을 고칠 때와 배포 (형상관리 소유)

1. `chagok-docs`에서 `chore/#번호-update-skills` 브랜치와 PR로 고칩니다(`.claude/`는 형상관리 CODEOWNERS, 등급은 20장 — 스킬 호출 조건·절차는 L2, settings.json은 L3). 코드 레포의 복사본은 고치지 않습니다.
2. **develop 머지만으로는 팀원에게 배포되지 않습니다.** 동기화 기본 기준이 docs `origin/main`이므로, 형상관리자가 develop → main 릴리스 PR을 승인·머지한 뒤에 배포됩니다(14장, chagok-docs#265 결정 1 — PM 승인 2026-11-30). 릴리스 전 미리 보려면 `--ref origin/develop`(형상관리·작성자 확인용). `.claude` 변경이 develop에 쌓이면 형상관리자가 릴리스를 앞당깁니다.
   - **예외 — `scripts/`**: 이 기준은 복사되는 `.claude/rules·skills·agents` 사본에만 해당합니다. `scripts/`는 docs 작업 트리에서 그대로 실행되므로, `update-workspace.sh`가 docs develop을 fast-forward하면 **같은 실행 안에서** 이어 부르는 `sync-claude.sh`·`ai-tools.sh`가 바로 develop 버전으로 돌고, `update-workspace.sh` 자신은 다음 실행부터 develop 버전이 됩니다. 그래서 `scripts/` 변경은 L3이고, 형상관리 리뷰 없이 develop에 머지하지 않습니다(ai-rules 작업 등급).
3. 릴리스 머지 후 형상관리자가 팀에 공지합니다: "작업을 마친 뒤 `bash chagok-docs/scripts/update-workspace.sh` → `--check` 결과 회신(28.3) → Claude Code 새 세션". 공지에 적용 커밋(`origin/main` SHA)을 적으면 팀원이 15장 결과와 맞춰 볼 수 있습니다.
4. 문제가 생기면 형상관리자가 이전 승인 커밋을 공지하고, 팀원은 `bash chagok-docs/scripts/update-workspace.sh --ref <이전 커밋>`으로 되돌립니다(29장 「복구」).
5. **claude.ai `.skill` 재배포**: 스킬 폴더가 바뀐 릴리스만. 바뀐 스킬 폴더(`chagok-docs/.claude/skills/<이름>/`)로 `.skill` 파일을 다시 만들어 배포하고, claude.ai 사용자는 같은 이름으로 덮어써 등록합니다. 규칙(`rules/`)·에이전트만 바뀌었으면 필요 없습니다.
6. 재배포를 실제로 했으면 공지에 "어떤 스킬을, 어느 커밋 기준으로" 적습니다. 하지 않았으면 미완료로 남깁니다.

### 28.2 현재 동기화·재배포 현황 (2026-11-28)

| 대상 | 상태 | 근거 |
|---|---|---|
| Claude Code 공용 원본 | 배포 중 = docs `origin/main` `e8671ef`(#286 릴리스, 2026-12-01, 코드 레포 사본 `.synced-from`도 같음). develop의 `.claude` 변경은 다음 릴리스 대기 | `git diff origin/main origin/develop -- .claude` |
| 작성자 PC 복사본 (backend·frontend) | **확인함** — `.synced-from` `a1ef976 (develop)`, `update-workspace.sh --check` 결과 `최신`(새 스크립트, 읽기 전용) | #208 PR B 본문 |
| 다른 팀원 PC | **미확인** | 릴리스 공지 후 각자 15장 결과 회신 |
| claude.ai `.skill` | #208은 스킬 본문을 바꾸지 않아 재배포 대상 아님. 이전 재배포(issue-coder·bug-fix)는 **미확인** | 형상관리자 확인 필요 |

### 28.3 팀원 확인 회신 양식

15장 `--check` 결과를 보고 아래를 채워 팀 채팅이나 형상관리자에게 보냅니다.

```text
[차곡 Claude 설정 확인] 이름:
- [ ] update-workspace.sh 실행 (건너뛴 레포: 없음 / ______ — 이유: ______)
- [ ] 2. 공용 AI 설정: backend ______ / frontend ______ (최신 … → <커밋> (origin/main))
- [ ] 3. 외부 도구: 설치한 것 ______ / 없음 (선택)
- [ ] 개인 폴더 ~/.claude/skills에 chagok-* 없음 (경고 없음)
- [ ] Claude Code 새 세션에서 /chagok 스킬 8개, /agents 에이전트 4개 보임
- [ ] (claude.ai 사용 시) 공지된 chagok-*.skill 등록 / 미사용
문제:
```
