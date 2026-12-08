# 차곡 안내 — Claude 스킬·에이전트 사용법과 AI 사용 규칙

> [GUIDE 레포 구조 · 협업 규칙 · AI 스킬 안내](GUIDE_레포구조_협업규칙_AI스킬안내.md)의 주제별 안내다. **장 번호(16·17·18·19·23·24·25·26·27장)는 GUIDE 원래 번호 그대로**라 다른 문서의 「GUIDE n장」 참조가 그대로 통한다.
> 언제 읽나: AI 스킬·에이전트를 고르고 부를 때, 역할별로 복사해 쓰는 명령, AI 사용 기록·금지 사항.
> 이 안내와 원본(`CONTRIBUTING.md`·`CONVENTIONS.md`·`.claude/rules/ai-rules.md`·각 `SKILL.md`·에이전트 파일)이 다르면 원본이 기준이다(GUIDE 0장). 상태 표기(확정·결정 대기·미구현·미검증·💡·❓)도 GUIDE 0장과 같다.

---

## 16. Claude Code와 claude.ai의 차이

| | Claude Code | claude.ai |
|---|---|---|
| 설정 방법 | Git clone + `setup-workspace.sh`/`sync-claude.sh`. **별도 스킬 ZIP 없음** | 형상관리자가 배포하는 `chagok-*.skill` 파일 8개를 각자 스킬로 등록. 바뀌면 다시 받아 같은 이름으로 덮어씀 |
| 스킬 | 레포의 `.claude/skills` 8개. 요청 내용으로 자동 적용되거나, 이름을 말해 명시적으로 부름 | 등록한 스킬만 |
| 에이전트 | `.claude/agents` 4개 사용 가능 | **없음.** 대신 스킬로 같은 절차: contract-checker → `chagok-spec-sync` 모드 C, pr-reviewer → `chagok-pr-review`(작성자 자가 점검), scope-keeper → `chagok-scope-guard`, seed-builder → `chagok-seed-data` (issue-coder·bug-fix 원문 기준) |
| 레포 파일 읽기 | 작업 폴더의 세 레포를 직접 읽음(`additionalDirectories`) | 못 읽음. 필요한 문서(08 해당 절, `source-of-truth.md`, `ai-rules.md` 등)를 대화에 붙여 넣음 |
| 실행·검증 | 빌드·테스트·git·gh 명령 실행 가능 (settings.json의 deny·ask 적용) | 실행 불가. 검증은 사람이 로컬에서 |
| 권한 장치 | settings.json deny: Read 도구로 `.env`류·`secrets/`·`*.pem` 읽기, `git push origin main/develop…`·`git push --force/-f…` 형태, `gh issue delete`·`gh api` DELETE. ask: 커밋·push·PR 생성·머지·리뷰·코멘트·이슈 생성·태그·Release, 브랜치·worktree·stash 삭제, 원격 ref prune, PR·이슈·라벨 상태 변경, `gh api` 쓰기 (정확한 패턴은 19.1) | 없음. 사람이 판단 |

**claude.ai용 `.skill` 배포 현황 (2026-11-24)**: `.claude/` 변경이 `main`에 릴리스되면 공지가 필요하고, 스킬 폴더가 바뀌었으면 `.skill`도 재배포합니다(28.1, chagok-docs#265 결정 1). `.claude/`의 주인은 형상관리(CONTRIBUTING 8장)이므로 배포 확인도 형상관리자에게 합니다. PR #76 이후 `chagok-issue-coder`·`chagok-bug-fix` 재배포가 필요하다고 기록됐으나 **재배포 완료 근거는 확인되지 않았습니다(미확인).** claude.ai를 쓰는 팀원은 형상관리자에게 최신 `.skill`을 받았는지 확인합니다. Claude Code만 쓰면 `.skill`은 필요 없습니다.

## 17. 스킬과 에이전트의 차이

| | 스킬 (`.claude/skills/<이름>/SKILL.md`) | 에이전트 (`.claude/agents/<이름>.md`) |
|---|---|---|
| 무엇 | 특정 업무의 수행 순서·확인할 문서·보고 형식이 적힌 **절차서(원본)** | 스킬을 미리 싣고 **별도 맥락·최소 도구**로 일을 맡아 결과만 돌려주는 **보조 작업자** (Claude Code 전용) |
| 어디서 돌아가나 | 메인 대화에서 사람과 주고받으며 | 메인 대화와 떨어진 새 맥락. 사람에게 질문할 수 없어 범위가 모호하면 좁게 잡고 가정을 적음 |
| 파일 수정 | 메인 대화가 승인 후 고칠 수 있음 | `chagok-seed-builder`(시드 파일만) 외에는 **읽기 전용** |
| 부르는 법 | "chagok-issue-coder로 #17 구현 계획 보여줘" | "chagok-pr-reviewer 에이전트로 이 브랜치 점검해줘" |

- **자동 호출과 명시적 호출**: 스킬·에이전트의 설명(description)에 맞는 요청이면 Claude가 스스로 적용하거나 맡길 수 있습니다(자동). 확실하게 쓰려면 요청에 **이름을 적습니다**(명시적). 어느 것을 썼는지 결과에서 확인하고 PR 「AI 사용」에 적습니다.
- **함께 써야 하나**: 아닙니다. 구현·버그 수정은 스킬만(메인 대화), 리뷰·계약 점검·범위 판정·시드는 에이전트가 같은 스킬을 싣고 따로 합니다. 에이전트는 작업 등급(20장) 조건에 맞을 때만 맡깁니다.
- **에이전트로 뺀 기준**: 읽을 파일이 많아 메인 맥락을 아껴야 하는 일(API 계약 점검, PR 리뷰), 작성자와 떨어진 눈이 필요한 일(PR 리뷰, 범위 판정), 권한을 좁게 묶을 수 있는 일(넷 중 셋은 읽기 전용). 구현·버그 수정은 사람과 주고받으며 계획·구현·테스트가 한 맥락을 공유해야 해서 에이전트로 만들지 않았습니다. 에이전트를 더 늘리지는 않습니다.
- 스킬·에이전트는 **GitHub 이슈·PR을 승인하거나 머지하지 않습니다.** 결과는 모두 제안이고, 커밋·승인·머지는 사람이 합니다.

흐름: `scope-guard` → `issue-writer` → `issue-coder` / `bug-fix` → `pr-review` → (`spec-sync` C · `seed-data`) → `release-check`

## 18. 스킬 8개 상세와 호출 명령어

실제 원본: `chagok-docs/.claude/skills/<이름>/SKILL.md` (2026-11-24 확인, 8개, 추가·삭제 없음). 쓰기 전에 해당 `SKILL.md`를 읽는 것이 원칙이고, 아래는 요약입니다. **모든 스킬 공통**: 경로는 `ai-rules.md` 「작업 폴더와 경로」를 따르고, 필요한 레포가 없으면 지어내지 않고 "읽지 못함"으로 보고합니다. 문서는 `chagok-docs`에서만 고칩니다. 커밋·push·PR·이슈 생성은 사람이 확인한 뒤(settings.json이 확인을 묻습니다). 결과 끝에 AI 사용 기록 한 줄 초안을 줍니다.

### 18.1 `chagok-scope-guard` — 범위 지킴이

| 항목 | 내용 |
|---|---|
| 목적 | 새 기능·범위 추가·축소 요청이 들어온 순간 00 범위와 지금 단계에 비춰 판정 근거를 모음 |
| 언제 | "이거 해도 돼?", "이것도 넣자", "시간 남는데", "P1 시작해도", "P2 해도 돼?", "이 기능 빼자" |
| 누가 · 어디서 | PM 주로(도메인관리 함께) · 주로 `chagok-docs` (어느 레포에서나 가능) |
| 기준 문서 | 00(단계·Non-goal·D-xx), 04(기존 기능 ID), 13·닫힌 결정 이슈, 12·열린 이슈, README 마일스톤·태그, CONTRIBUTING 3·9장, CONVENTIONS 9장 |
| 입력 | 제안 내용 (기능 설명 또는 기능 ID) |
| 결과 | 판정 하나(진행 / 쪼개기 / 결정 이슈 / 보류 / 거절) + 근거 + 대신 할 수 있는 것. 결정 이슈면 `decision.md` 양식 초안. 축소 요청은 통째로 빼기 / 유지 |
| 선행 · 연계 | 진행 → `chagok-issue-writer`, 빼기 → `chagok-spec-sync` 모드 A. 에이전트판: `chagok-scope-keeper`(같은 스킬을 별도 맥락에서 실행) |
| 읽기 · 쓰기 | 읽기만. 코드·문서·이슈를 만들지 않음 |
| 승인 · 검증 | 결정은 사람(전원 합의). 열린 P0-핵심이 있으면 새 기능을 "진행"으로 판정하지 않음. P2 착수 의견은 D-96에 따라 chagok-docs#323에 PM이 승인한 A·B 항목만 진행, 그 밖은 "거절" |
| 금지 · 주의 | 애매하면 보류. 지금 단계는 추정이면 "추정"으로 표시. 이슈 생성은 사람이 `gh issue create --repo OneMonthproJect/chagok-docs` |

```text
chagok-scope-guard로 "고객에게 문자 자동 발송" 기능을 지금 단계에 넣어도 되는지 판정해줘. 판정·근거·대신 할 수 있는 것을 보여 주고, 결정 이슈가 필요하면 초안만 써줘. 이슈는 만들지 마.
```

### 18.2 `chagok-issue-writer` — 이슈 작성

| 항목 | 내용 |
|---|---|
| 목적 | 기능 ID를 하루 안에 머지할 이슈로 쪼개고, 구현에 필요한 ID·규칙을 이슈 본문에 모음 (issue-coder의 입력) |
| 언제 | "이슈 만들어줘", "F-CUS 이슈", "백로그를 이슈로 쪼개줘", "12 백로그 채워줘" |
| 누가 · 어디서 | 형상관리·PM (이슈 생성 담당), 도메인관리(분할 추천) · `chagok-docs` |
| 기준 문서 | 00·04·07·08·09·12·13, CONTRIBUTING 3·9장, 코드 레포 `ISSUE_TEMPLATE/feature.md`, CONVENTIONS 2·3·9장, 코드 레포 CODEOWNERS |
| 입력 | 기능 ID(F-xx) 또는 12 백로그 행 |
| 결과 | 레포별 이슈 초안(제목·라벨·마일스톤·담당·본문: 범위·건드리는 패키지·연결·할 일·완료 정의·선행·주의), BE·FE 짝 이슈, 요약 표, `gh issue create` 명령 |
| 선행 · 연계 | (범위 밖이면) scope-guard 먼저 → 결과를 issue-coder가 사용 |
| 읽기 · 쓰기 | 초안만. 이슈 생성은 사람이 확인 후 (`gh issue create`는 ask) |
| 승인 · 검증 | 담당이 정해지지 않았으면 `❓ 담당`으로 두고 Assignee 없이. ID는 문서 그대로, 없으면 ❓ |
| 금지 · 주의 | P1은 M2 통과 확인 전 만들지 않음. P2·Non-goal 이슈는 만들지 않음(D-70). 기준 문서끼리 다르면 이슈를 만들지 않고 결정 이슈 제안 |

```text
chagok-issue-writer로 12 백로그 4장 4번(F-CUS-01~05 백엔드)과 5번(프론트) 이슈 초안을 써줘. 짝 이슈로 연결하고, 담당은 확정 전이니 ❓로 둬. 실제 생성은 하지 마.
```

### 18.3 `chagok-issue-coder` — 이슈 구현

| 항목 | 내용 |
|---|---|
| 목적 | 이슈 하나를 그 범위만큼, CONVENTIONS와 완료 정의에 맞춰 구현하고 브랜치·커밋·PR 본문까지 준비 |
| 언제 | "#12 구현해줘", "이 이슈 코딩", "PR 본문 써줘" |
| 누가 · 어디서 | 각 구현 담당 · 이슈가 있는 코드 레포 루트 (그 레포 코드만 씀) |
| 기준 문서 | 이슈 「연결」에 적힌 04·05·06·07·08·09 절, 13·결정 이슈, CONVENTIONS(BE 1~6·11장, FE 1·7장), 기존 `api`·`getOwned`·`ErrorCode`·`cycle`·`client.ts` |
| 입력 | 이슈 번호 또는 본문 |
| 결과 | ① 등급(L0~L3) + 계획 보고(범위·파일·책임 배치·의존·재사용·DB·API 영향·테스트·위험·결정 필요) ② 승인 후 코드·테스트 ③ 결과 보고(상태·빌드·테스트 결과·문서 동기화·PR 전 점검·브랜치·커밋·PR 본문·AI 기록) |
| 선행 · 연계 | 선행 이슈가 열려 있으면 알림. P2·Non-goal 이슈면 멈추고 scope-guard(D-70). 에이전트: diff에 Controller·DTO·ErrorCode·`api.ts`·`types.ts`·`mocks/` → contract-checker, L2·L3 → pr-reviewer |
| 읽기 · 쓰기 | 승인된 범위의 코드·테스트만. 문서는 고치지 않고 문서 PR 초안만 |
| 승인 · 검증 | **사람이 "진행"이라고 할 때까지 코드를 쓰지 않음**(L0만 한 줄 알리고 진행). 검증: BE `./gradlew build`, FE `npm run lint && npm test && npm run build`, L2·L3에서 DB에 닿으면 `./gradlew dbTest`, L3 대상별 검증 |
| 금지 · 주의 | 관련 없는 리팩터링·임시방편 금지. 계획과 달라지면 멈추고 다시 보고. 도메인 3개 이상 내부 수정·표 밖 의존이면 멈춤. 테스트 ID는 04·08 표기 그대로(**번호 범위는 원본에서 확인** — PR #76 반영). 결과 없이 "통과" 금지 → "구현 완료(미검증)" |

```text
chagok-backend#<번호> 이슈를 chagok-issue-coder로 구현해줘. 먼저 작업 등급과 계획(범위·파일·책임 배치·테스트·위험)을 보여 주고, 내가 승인하면 구현해. 커밋·push는 내가 확인한 뒤에.
```

### 18.4 `chagok-bug-fix` — 버그 수정

| 항목 | 내용 |
|---|---|
| 목적 | 명세(04·05·08)와 다른 동작을 재현하고, 원인 한 곳을 최소 수정 + 재발 방지 테스트 |
| 언제 | "버그", "에러 나", "500", "대상 목록이 이상해", "다른 정비소 데이터가 보여", "#n 버그 고쳐줘". 동결 후에도 |
| 누가 · 어디서 | 각 구현 담당 · 버그가 있는 코드 레포 루트 |
| 기준 문서 | 04(규칙·T 등), 05(정책), 08(응답·에러·X), 13·결정 이슈, source-of-truth |
| 입력 | 버그 이슈 번호 또는 현상(어디서·재현 순서·실제 결과) |
| 결과 | 버그(실제/기대 + 근거) · 원인(파일:줄) · 수정 · 재발 방지 테스트 · **같은 패턴이 남은 곳(고치지 않음)** · PR 전 점검 · `fix/` 브랜치·커밋·PR 본문 · 트러블슈팅 기록 후보 · AI 기록 |
| 선행 · 연계 | 명세에 없거나 기준 문서끼리 다르면 버그가 아니라 결정 문제 → spec-sync 모드 A + 결정 이슈. 시드 원인 → seed-data. 동결 후 사실상 기능 추가 → scope-guard |
| 읽기 · 쓰기 | 원인 한 곳만. 여러 파일·도메인·API·DB에 걸치면 **고치기 전에 계획 보고 → 승인** |
| 승인 · 검증 | 재현 테스트 통과 + 바뀐 레포 build(또는 lint·test·build), dbTest·L3 검증은 등급대로(격리·인증·DB 버그는 L3). 못 돌렸으면 "미검증(이유)" |
| 금지 · 주의 | 테스트를 통과시키려고 검증을 지우거나 예외를 삼키지 않음. 테스트 ID 번호 범위는 원본에서 확인(PR #76 반영) |

```text
chagok-bug-fix로 chagok-backend#<번호> 버그를 봐줘. 먼저 04·05·08 근거로 기대 동작을 정리하고, 재현 방법과 원인만 보고해. 고치는 범위가 원인 한 곳을 넘으면 계획을 먼저 보여 줘.
```

### 18.5 `chagok-pr-review` — PR 리뷰 / 작성자 자가 점검

| 항목 | 내용 |
|---|---|
| 목적 | develop 대상 PR에서 놓치기 쉬운 것을 순서대로 확인 (취향보다 결함 위험) |
| 언제 | "#n 봐줘", "PR 리뷰", "승인해도 돼?", "PR 올리기 전에 봐줘", "이 브랜치 점검". 릴리스 PR은 release-check |
| 누가 · 어디서 | 확인하는 팀원, PR 작성자 · 그 PR의 레포 |
| 기준 문서 | 이슈 완료 정의, 00 범위, CONVENTIONS 1·5·11·12장, 08, 05 POL-120~129, `gh pr checks` |
| 입력 | PR 번호(`gh pr view·diff·checks`) 또는 현재 브랜치(`git diff origin/develop...HEAD`) |
| 결과 | 결론(승인 가능 / 수정 후 승인 / 승인 비권장 — 자가 점검이면 올려도 됨 / 고친 뒤 올림) · 심각도별 지적 표(근거 포함) · 직접 실행 확인 순서 · 리뷰 코멘트 초안(자가 점검이면 PR 본문 빠진 칸) |
| 검토 항목 | 0 형식(base `develop`, 브랜치·제목·`Closes`, `done-verified` 안내, CI ❌면 머지하지 않음) · 1 완료 정의 · 2 범위 · 3 격리 · 4 cycle · 5 08 일치 · 6 구조·책임 · 7 문서 동기화 · 8 테스트·검증 증거 · 9 오류·입력 · 10 AI 표기 · 11 유지보수 |
| 연계 | 에이전트 `chagok-pr-reviewer`가 이 스킬을 싣고 별도 맥락에서 같은 일 |
| 읽기 · 쓰기 | 읽기만. **승인(`gh pr review`)·코멘트 게시·머지는 실행하지 않음** |
| 금지 · 주의 | 근거 없는 지적·억지 지적 금지. 실행 결과 없는 "통과"는 미검증, SKIPPED는 통과 아님 |

```text
chagok-pr-review로 chagok-frontend PR #<번호>를 리뷰해줘. CI 결과를 먼저 보고, 심각도별 지적·직접 실행 확인 순서·리뷰 코멘트 초안을 줘. 승인·코멘트 게시·머지는 하지 마.
```

### 18.6 `chagok-spec-sync` — 문서·코드 동기화 (모드 A · B · C)

| 항목 | 내용 |
|---|---|
| 목적 | 기획 문서(00·04·07·08·09)와 코드를 맞춤. 문서 ↔ 코드는 문서 기준, 문서 ↔ 문서는 source-of-truth 순서 |
| 언제 | "주기 바꾸려는데", "API 필드 추가", "ERD 수정", "문서랑 코드 맞춰줘", "04랑 08이 안 맞아", "API 계약 점검", "프론트랑 백 안 맞아" |
| 누가 · 어디서 | 도메인관리·담당 누구나 · 작업 폴더에 세 레포가 모두 있어야 함 |
| 결과 | **모드 A(바꾸기 전)**: 변경 요약·M1 이후 여부, 영향 범위 표(문서·코드 파일:줄·DB 새 마이그레이션·테스트·프론트·공유 대상), 권장 PR 구성(문서 PR 먼저), 13 changelog 초안 · **모드 B(지금 어긋난 곳)**: 07↔마이그레이션·Entity, 08↔Controller·프론트, 04 T·08 X↔테스트, 00↔코드, 문서끼리 대조표 + 빠진 것 + 일치 수 · **모드 C(API 계약)**: 08(표·JSON) ↔ 백엔드 Controller·DTO·ErrorCode ↔ 프론트 `api.ts`·`types.ts` 대조표(✅/❌/❓) + 요약 |
| 연계 | 모드 C는 에이전트 `chagok-contract-checker`가 대신. 축소·결정 → scope-guard·결정 이슈 |
| 읽기 · 쓰기 | **문서·코드를 고치지 않고 보고만.** 앱을 띄우거나 요청(curl)을 보내기 전에 한 줄로 알림 (에이전트 contract-checker는 이미 떠 있는 앱에만) |
| 금지 · 주의 | 코드에 맞춰 문서를 슬쩍 고치지 않음. 08 안에서 표와 JSON이 다르면 코드 비교 전에 ❓. "어느 쪽을 고칠지"는 제안만 |

```text
chagok-spec-sync 모드 A로 "API 07 응답에 lastVisitDate 추가"의 영향 범위를 세 레포에서 찾아 주고, 권장 PR 순서와 13 changelog 초안을 써줘. 아무것도 고치지 마.
```
```text
chagok-spec-sync 모드 B로 F-CUS-03(차량 추가)이 04·08·09·12에서 어떻게 적혀 있는지 대조하고 어긋난 곳만 표로 줘. 문서는 고치지 마.
```
```text
chagok-spec-sync 모드 C로 API 05·06의 08 명세, 백엔드 DTO, 프론트 types.ts를 비교해줘. 일치·불일치·미검증을 구분하고 수정은 하지 마.
```

### 18.7 `chagok-seed-data` — 시연 시드

| 항목 | 내용 |
|---|---|
| 목적 | 07 시드표를 원본으로 `chagok-backend/db/seed/demo_seed.sql`을 만들거나 고침. 시연 날 언제든 미확인·여유·임박·도래가 골고루 보이게 |
| 언제 | "시드 만들어줘", "시연 데이터", "대상 목록이 비어 보여", "M5 최종 시연용 데이터" |
| 누가 · 어디서 | DB관리(이영주·이재성) · `chagok-backend` |
| 기준 문서 | 07 시드 구성·주기표(원본), `db/migration/V*.sql` 전체, 04 주기 규칙·T, 08 X·JSON 예시, 13·결정 이슈, CONTRIBUTING 6·9장, `db/seed/README.md` |
| 입력 | 바꿀 내용 또는 "07에 맞춰 점검" |
| 결과 | 고친 파일, 실행 확인 여부, **기대 상태표**(정비소·차량·항목·기대 상태·실제), 시연 순서 추천, 시연 계정(보고에만), 07과 맞지 않아 못 만든 것, 08 예시와 다른 값 |
| 연계 | 에이전트 `chagok-seed-builder`가 대신. 07 변경이 필요하면 DB관리가 chagok-docs 문서 PR 먼저 |
| 읽기 · 쓰기 | `demo_seed.sql`만. **마이그레이션·Entity·문서는 고치지 않음** |
| 승인 · 검증 | L3(`db/seed`). DB에 직접 넣거나 커밋하지 않음. 실행은 사람이 시연 전용 DB(💡 `chagok_demo`)에 `db/seed/run-demo-seed.sh`로. 못 돌렸으면 "실행 미확인" |
| 금지 · 주의 | `DELETE`·`TRUNCATE`·`DROP`·`ALTER`·`CREATE`·`UPDATE` 금지, 날짜는 `CURDATE()` 기준 상대값만, 시연 계정 비밀번호는 BCrypt 해시로만(평문 금지), 가짜임이 드러나는 이름·번호, 상태 칼럼 넣지 않음, 마이그레이션에 시드 넣지 않음 |

```text
chagok-seed-data로 07 시드표와 현재 demo_seed.sql의 차이를 표로 보여 주고, 고칠 계획과 기대 상태표를 먼저 보고해줘. 파일 수정은 승인 후에, DB에는 실행하지 마.
```

### 18.8 `chagok-release-check` — 릴리스 점검

| 항목 | 내용 |
|---|---|
| 목적 | "이 상태로 main에 올려도 되는가"를 세 레포를 한 릴리스로 보고 근거를 모음 |
| 언제 | develop → main 릴리스 PR 전: "릴리스 점검", "M2 통합 검증 준비", "M3 MVP 검증", "M4 기능 동결", "M5 최종 시연 전 확인", "v0.5" |
| 누가 · 어디서 | 형상관리자 · 작업 폴더(세 레포 모두 필요. 없으면 "점검 못 함"·판정 조건부 이하) |
| 기준 문서 | 포함 PR·이슈(`git log origin/main..origin/develop`, `gh pr list`), 열린 P0·P1 이슈, CI(`gh run list`), CodeRabbit 미해결 지적(`gh api graphql`), 07·08·04 테스트, CONTRIBUTING 6장 |
| 결과 | 판정(머지 가능 / 조건부 / 보류), 포함 내용 표, 한쪽만 머지된 기능, 막는 것, 확인 필요, 범위 위반, spec-sync B·C 요약, CodeRabbit 분류 제안, 빈 DB 실행 체크리스트, 릴리스 PR 본문·태그 명령(M5면 "시연에서 하지 말 것" 메모) |
| 연계 | 모드 B·C(contract-checker 에이전트), seed-data 기대 상태표. M1 태그는 spec-sync B만 |
| 읽기 · 쓰기 | 보고서만. 릴리스 PR·태그·Release 생성은 **사람이 실행**(ask) |
| 금지 · 주의 | CI ❌가 있으면 보류. SKIPPED 수는 그대로 옮기고 통과로 세지 않음. 릴리스 PR에 `Closes`·`Fixes`·`Resolves` 금지, Delete branch 누르지 않음 |

```text
chagok-release-check로 M2 통합 검증(v0.5-m2-integration) 릴리스 가능 여부를 세 레포 기준으로 점검해줘. 막는 것·확인 필요를 나누고 릴리스 PR 본문 초안까지. PR 생성·태그·머지는 하지 마.
```

## 19. 에이전트 4개 상세·권한과 호출 명령어

실제 원본: `chagok-docs/.claude/agents/*.md` (2026-11-24 확인, 4개). 에이전트 결과는 **제안**이고, 고칠지·커밋·머지할지는 사람이 정합니다. **에이전트가 검토했다고 사람의 리뷰·승인·머지를 대신하지 않습니다.**

### 19.1 권한 — 지시문 제한과 settings.json 강제를 구분합니다

| 에이전트 | 도구 (frontmatter) | 쓰기 범위 (지시문) | settings.json이 실제로 강제하는 것 |
|---|---|---|---|
| `chagok-contract-checker` | Read · Grep · Glob · Bash | 없음 (읽기 전용) | Edit·Write 도구가 없음. Bash 쓰기 명령은 에이전트 지시문으로만 금지 (git commit·push는 ask) |
| `chagok-pr-reviewer` | Read · Grep · Glob · Bash | 없음 (읽기 전용) | `gh pr review·comment·merge`는 ask(확인 필요) |
| `chagok-scope-keeper` | Read · Grep · Glob · Bash | 없음 (읽기 전용) | `gh issue create`는 ask |
| `chagok-seed-builder` | Read · Grep · Glob · **Edit · Write** · Bash | **`chagok-backend/db/seed/demo_seed.sql`만** | **이 파일로만 제한하는 설정은 없음** — 지시문으로만 제한. 결과 diff를 사람이 확인 |

세 레포 공통으로 settings.json이 **실제로 막는 것(deny, 명령 문자열 패턴)**: Read 도구로 `./.env`·`**/.env`·`**/.env.local`·`**/.env.*.local`·`**/.env.production`·`**/.env.development`·`**/.env.test`·`**/.env.staging`·`**/.env.prod`·`**/.env.dev`·`secrets/**`·`**/*.pem` 읽기, `Bash(git push --force*)`·`Bash(git push -f*)`·`Bash(git push origin main*)`·`Bash(git push origin develop*)`, 대상이 `main`·`develop`인 push(`git push *:main*`·`*:develop*`·`*:refs/heads/main*`·`*:refs/heads/develop*`), `git push * --force*`(`--force-with-lease`도 포함)·`* -f *`·`* -f`·`* +*`(앞에 다른 인자가 있어도), `Bash(gh issue delete *)`와 옵션을 앞세운 `Bash(gh issue -* delete *)`(`gh issue -R <저장소> delete …`), `gh repo delete·archive`와 옵션을 앞세운 형태(`gh repo -R <저장소> delete|archive`, #178), `gh release delete`, `gh secret·variable set·delete`와 옵션을 앞세운 형태(`gh release -R <저장소> delete`, `gh secret|variable -R <저장소> set|delete`), `gh api`의 DELETE(`-X DELETE`·`-XDELETE`·`-X=DELETE`·`--method DELETE`·`--method=DELETE` 글자 그대로. 소문자·따옴표 변형과 graphql 삭제 mutation은 아래 ask로만 걸림) (코드 레포는 + `.claude/rules·skills·agents` Edit). Read deny는 PowerShell 도구로 파일을 읽을 때도 적용됩니다(`Get-Content .env`·`cat .env`·`type .env` 막힘, Claude Code 2.1.336 시험 #178. Bash 도구 경유는 따로 시험하지 않았습니다). 단 Claude Code가 알아보는 읽기 명령만이고, `grep -r`처럼 여러 파일을 훑거나 스크립트가 직접 여는 것은 막지 못합니다. 패턴 밖은 막히지 않습니다 — 예: upstream이 develop인 상태의 인자 없는 `git push`(ask만 받음). **확인을 묻는 것(ask)**: `git commit`·`push`·`reset --hard`·`clean`·`rebase`·`tag`, `gh pr create`·`merge`·`review`·`comment`, `gh issue create`·`comment`, `gh release create`, 옵션을 서브명령 앞에 둔 형태(`gh pr -R <저장소> merge|review|comment|create|close|reopen|edit|ready`, `gh issue -R <저장소> close|reopen|comment|create|edit|transfer|lock|unlock`, `gh pr -R <저장소> lock|unlock`, `gh release -R <저장소> create|edit`, `gh label -R <저장소> create|edit|delete|clone`, `gh workflow -R <저장소> run|disable|enable`, `gh run -R <저장소> cancel|delete`), 그리고 #145 안 A(#178)에서 더한 `gh repo rename·edit`, `gh release edit`, `gh workflow run·disable·enable`, `gh run cancel·delete`, `gh issue lock·unlock·pin·unpin`, `gh pr lock·unlock`, `git restore`, `git checkout -- <경로>`·`-f`, `git switch -f·-C·--discard-changes`, `git branch -f·-C`, `git reset`(전체), `git update-ref -d`, `git reflog expire`, `git gc --prune`, `git remote remove·rm·set-url`, 앞에 옵션을 붙인 `git -C <경로> push·commit·tag·reset·clean·rebase·branch -…`(`git * <동사> *`), 그리고 #73에서 더한 `git branch -d·-D·--delete·-m·-M·--move`, `git worktree remove·prune`, `git stash drop·clear`, `git fetch`·`git pull`의 prune 옵션(`--prune`·`-p`), `git remote prune`, `gh pr close·reopen·edit·ready`, `gh issue close·reopen·edit·transfer`, `gh label create·edit·delete·clone`, `gh api`의 `-X`·`--method`·`graphql … mutation`. 일반 `git fetch`·`git pull`은 절차(issue-coder·pr-review)가 쓰므로 묻지 않습니다. **deny가 아니라 ask만 받는 것**: `git -C <경로> push origin develop`, `git push -u origin develop`처럼 위 deny 형태 밖의 push(앞 옵션이 붙으면 `git * push *` ask만 받음). **`.env` 이름**: Read deny는 위에 나열한 이름만 막습니다(`.env.example`을 읽어야 해서 `.env.*`로 일반화하지 않음). 새 `.env.*` 파일을 만들면 settings.json deny에 그 이름을 같이 더합니다. **대상 이름이 겹치는 오탐**: `git push *:main*`·`*:develop*`는 `feat:mainline`처럼 main·develop으로 시작하는 브랜치 이름도 막습니다. 반대로 `git push origin --delete main`·`git push -u origin main`·다른 remote로의 push는 deny가 아니라 ask만 받습니다(훅 #177 또는 서버 보호 필요). **알려진 오탐(읽기인데 묻는 것)**: `git -C <경로> branch --show-current`·`-vv`·`-a`(`git * branch -*`), `git stash push`, 단어 `push`·`commit`·`tag`·`reset`·`clean`·`rebase`가 인자로 들어간 `git log --grep …`. **패턴 밖이라 확인 없이 실행될 수 있는 것**(명령 문자열 매칭의 한계, 예시이며 전체 목록이 아님): ① `git config` 쓰기 ② 옵션 순서·묶음 — 위 동사 밖의 `git -C <경로> …`, `git branch -dr`·`-q -D`, `git fetch -P` ③ `-X` 없이 `-f`·`-F`·`--field`·`--raw-field`·`--input`만 준 `gh api`(POST가 됨), `gh api graphql -F query=@파일`(mutation이 파일 안에 있음) ④ 셸 별칭·스크립트 안의 명령, `bash -c`·`sh -c`·개인 래퍼 도구(`rtk` 등)·절대 경로로 부른 명령(`env`·`timeout`·`nohup` 같은 래퍼는 벗겨서 보므로 걸림) ⑤ PowerShell의 `cmd /c …`·`Start-Process`(규칙에 안 걸림 — 기본 모드는 allow 밖이라 묻고, auto 모드는 분류기만 판단). 이것들은 지시문으로 금지합니다(읽기 전용 스킬·에이전트, ai-rules).

**PowerShell 도구** (#178): Windows에서는 PowerShell 도구가 켜진 환경이 많습니다(A-0: 응답 4명 중 3명). `Bash(…)` 규칙은 PowerShell 도구에 **적용되지 않으므로**, 위 deny·ask의 `Bash(…)` 줄을 모두 같은 모양의 `PowerShell(…)` 줄로 둡니다(세 레포 같음). 차이 하나: PowerShell 규칙은 **대소문자를 구분하지 않아** `git switch -C`(있는 브랜치 덮어쓰기)를 그대로 옮기면 `git switch -c`(새 브랜치)까지 묻게 되므로, PowerShell은 `git switch --force-create`만 ask로 둡니다. 그래서 PowerShell의 `git switch -C`는 규칙·지시문 어디에도 걸리지 않아 **묻지 않고 실행됩니다**(로컬 브랜치만 덮어쓰고 reflog로 되살릴 수 있음, 훅 #177에서 다룸). 같은 이유로 PowerShell 규칙은 Bash보다 넓게 걸립니다(예: Bash에서 패턴 밖인 `git fetch -P`는 ask, 소문자 `gh api -x delete`는 deny). PowerShell은 `& git …`·`git.exe …`를 `git …`과 같이 보고, `Invoke-Expression`·중첩 `powershell -Command`는 Claude Code가 검증할 수 없다며 스스로 막습니다. 새 `Bash(…)` 줄을 더할 때는 같은 `PowerShell(…)` 줄도 함께 더합니다. Monitor 도구는 Bash 규칙을 그대로 씁니다.

### 19.2 에이전트별 상세

| 항목 | `chagok-contract-checker` | `chagok-pr-reviewer` | `chagok-scope-keeper` | `chagok-seed-builder` |
|---|---|---|---|---|
| 담당 | API 계약 점검 | PR 1차 리뷰 | 범위 판정 | 시연 시드 작성 |
| 연결 스킬 | spec-sync (모드 C) | pr-review | scope-guard | seed-data |
| 맡기는 때 (조건) | **필수**(ai-rules): diff에 Controller·DTO·ErrorCode·`api.ts`·`types.ts`·`mocks/`가 있을 때(PR 전) | **필수**(ai-rules): **L2·L3 PR을 올리기 직전**(작성자 자가 점검) | 12 백로그에 없는 기능·범위 추가, 지금 단계 밖(P0-나머지·P1·P2) 이슈를 새로 만들기 전 | 시드를 만들거나 고칠 때 (스킬 `chagok-seed-data` 대신) |
| 그 밖에 쓸 수 있는 때 | 프론트·백 연결 직후, 기능 묶음 끝, 릴리스 점검 전 | L1 PR, 확인하는 팀원의 리뷰 | "P2 해도 돼?" 같은 의견 | 대상 목록이 비어 보일 때, M2·M3·M5 검증 전 |
| 쓰지 않을 때 | 문서 문구·README·스타일 | L0(오타·주석) | 12 백로그 행을 그대로 이슈로 옮길 때 | 마이그레이션·07 변경 (DB관리가 결정) |
| 권장 사용자 | 구현 담당, 도메인관리 | PR 작성자, 확인하는 팀원 | PM | DB관리 |
| 실행 레포 | 코드 레포(세 레포가 작업 폴더에 있어야 함) | 그 PR의 레포 | 어디서나(주로 docs) | `chagok-backend` |
| 금지 | 앱 새로 띄우기, DB 변경, git 쓰기 | 승인·코멘트 게시·머지, 코드 수정 | 코드·문서·이슈 만들기 | 시드 외 파일 수정, DB 실행, 삭제·구조 변경 SQL, 평문 비밀번호, 고정 날짜, git 쓰기 |
| 결과 형식 | 범위·가정, 대조표, 요약(❌ 수, 고칠 쪽, 결정 이슈 필요, 프론트 공유), AI 기록 초안 | 결론, 지적 표, 직접 실행 순서, 코멘트 초안, "머지는 확인하는 팀원이 CI ✅ 확인 후 GitHub에서", AI 기록 초안 | 판정·근거·대안, 결정 이슈 초안, AI 기록 초안 | 고친 파일, 실행 확인 여부, 기대 상태표, 시연 순서, 못 만든 것, AI 기록 초안 |
| 사람이 따로 확인 | 08과 코드 중 어느 쪽을 고칠지(결정), 미검증 항목 | CI 결과, 직접 실행, 지적 채택 여부, `done-verified`·머지 | 판정 채택, 결정 이슈 생성, 전원 합의 | 시드 diff, 시연 DB 실행(`run-demo-seed.sh`), 07 기대값 대조, 시연 계정을 커밋·PR에 쓰지 않기 |

### 19.3 에이전트 호출 명령어

에이전트는 Claude Code 대화창에서 **이름을 적어 맡기면** 됩니다(명시적 호출). 설명에 맞는 요청이면 Claude가 스스로 맡길 수도 있습니다(자동 호출) — 어느 에이전트가 돌았는지 결과에서 확인합니다.

```text
chagok-pr-reviewer 에이전트에게 현재 브랜치를 읽기 전용으로 검토하도록 맡겨줘.
CI 결과, 심각도별 지적, 근거 문서, 직접 확인할 테스트를 보고해줘. 코드 수정·승인·댓글 게시·머지는 하지 마.
```
```text
chagok-contract-checker 에이전트로 이번 브랜치에서 바뀐 API를 08·백엔드·프론트와 대조해줘.
일치·불일치·미검증을 구분하고, 어느 브랜치를 읽었는지 맨 위에 적어 줘. 수정은 하지 마.
```
```text
chagok-scope-keeper 에이전트로 "정비소별 항목 설정 화면을 지금 만들자"는 의견을 판정해줘.
판정·근거·대안과, 결정 이슈가 필요하면 decision.md 양식 초안만. 이슈는 만들지 마.
```
```text
chagok-seed-builder 에이전트로 07 시드표에 맞는 시연 시드를 점검·보완해줘.
변경 대상은 db/seed/demo_seed.sql 하나로 제한하고, DB에는 실행하지 마. 기대 상태표를 돌려줘.
```

## 23. 역할별 추천 사용 순서

| 역할 | 평소 순서 | 필수 확인 |
|---|---|---|
| **공통 (모든 구현자)** | `issue-coder`(계획 → 승인 → 구현) → (API 변경 시) `contract-checker` → (L2·L3) `pr-reviewer` → PR | 등급 판정, 실행한 검증과 미검증 구분, AI 사용 기록 |
| **PM** | `scope-guard`/`scope-keeper` → `issue-writer` → (마일스톤) 진행 확인 | 새 범위는 결정 이슈·전원 합의 먼저. D-15 일정 |
| **도메인관리** | `spec-sync` B(정합성) → A(변경 영향) → `issue-writer`(분할 추천) → `contract-checker`/모드 C(PR 대조) | 정비 주기·업무 흐름·API 정책 일치. 추천과 확정 배정을 구분 |
| **백엔드** | `issue-coder` → `contract-checker`(Controller·DTO·ErrorCode) → `pr-reviewer`, 버그는 `bug-fix` | 정비소 격리(`getOwned`·`@CurrentStaff`), 인증·권한, Flyway, 테스트 |
| **프론트** | `issue-coder` → `contract-checker`(`api.ts`·`types.ts`·`mocks/`) → `pr-reviewer`, 버그는 `bug-fix` | 08과 입력·응답·409 처리 일치, `client.ts`만 사용, 상태 재계산 없음 |
| **형상관리** | `pr-review`/`pr-reviewer`(PR 확인) → (마일스톤) `release-check` | CI ✅, `done-verified`, develop/main 구분, AI 설정 변경 시 동기화 공지·`.skill` 재배포 |
| **DB관리** | `spec-sync` B(07 ↔ 마이그레이션·Entity) → `seed-data`/`seed-builder` → `pr-reviewer` | Flyway 변경 파일·검증 결과·07 문서 PR, 공용 DB 직접 수정 금지 |
| **대행 형상관리** | 형상관리와 같음 | CONTRIBUTING 11장(D-93). 자기 작업은 PM 승인 |
| **보조 DB관리** | 주담당과 같은 점검 스킬(읽기 전용) | 대행 범위는 문서에 정의 없음(❓, 24.8 추천안은 정책 아님). 과거 예외 재사용 금지 |

## 24. 역할별 실무 명령어 (복사해서 `<번호>`만 바꿔 쓰기)

명령어는 **Claude Code를 해당 레포 루트에서 실행한 뒤** 대화창에 붙여 넣는 자연어 요청입니다(셸 명령은 ```` ```bash ```` 블록). `<번호>`는 그 레포의 이슈·PR 번호로 바꿉니다.

### 24.1 공통

**최초 클론** → 12장, **기존 클론 최신화·동기화** → 13장 한 명령(`update-workspace.sh`), **확인** → 15장(`--check`), **외부 도구** → 11.1.

**토큰을 아끼는 요청 습관** (`ai-rules.md` 「검증 재사용」·「외부 도구」가 원본): 이슈 번호·파일·범위를 처음에 좁혀 주기, 이미 돌린 명령 결과는 붙여 주고 "다시 돌리지 마" 하기, 작은 일에 에이전트를 부르지 않기, 긴 문서는 필요한 장만 읽게 하기, 끝나면 "변경·검증 근거·남은 일만" 보고받기.

```text
이 레포의 CLAUDE.md와 .claude/rules/ai-rules.md 기준으로, 지금 쓸 수 있는 chagok 스킬과 에이전트 목록을 보여 주고 각각 언제 쓰는지 한 줄로 알려 줘. 파일은 고치지 마.
```
```text
chagok-backend#<번호> 이슈를 시작하려고 해. 이슈 본문·선행 이슈·짝 이슈 상태와 내 로컬 브랜치·미커밋 변경을 조회만 해서 알려 줘. 아무것도 바꾸지 마.
```
```text
이 이슈(#<번호>)를 ai-rules 「작업 등급」 기준으로 L0~L3 중 무엇인지 판정하고, 그 근거가 된 대상과 필요한 에이전트·검증을 표로 보여 줘.
```
```text
PR 올리기 전 점검을 해줘: 실행한 빌드·테스트 결과를 PASS·FAIL·SKIPPED·미실행으로 나누고, 조건에 맞으면 chagok-contract-checker와 chagok-pr-reviewer를 차례로 돌려 결과를 보여 줘. 에이전트에는 방금 실행 결과와 커밋 SHA를 넘겨 다시 돌리지 않게 해. 커밋·push는 하지 마.
```
```text
이번 작업의 AI 사용 기록 한 줄을 | 날짜 | 레포#이슈 | 스킬·에이전트 | 한 일 | 사람이 바꾼 것 | 형식으로 써 줘. 사람이 바꾼 것 칸은 내가 채울 수 있게 비워 둬.
```

### 24.2 PM

```text
chagok-scope-guard로 "<기능 설명>"을 지금 단계(M2 통합 검증 전)에 넣어도 되는지 판정해줘. 열린 P0-핵심 이슈 수와 근거를 같이 보여 주고, 결정 이슈가 필요하면 초안만.
```
```text
chagok-scope-keeper 에이전트로 "P1 연락 결과 기록을 지금 시작해도 되나?"를 판정해줘. 읽기 전용으로, 판정·근거·대안만.
```
```text
P0-나머지·P1 중 지금 착수할 수 있는 단계가 있는지 00·CONTRIBUTING 9장·태그·열린 이슈로 확인해줘. 추정이면 추정이라고 표시해줘.
```
```text
"<새 기능 요청>"에 대한 chagok-docs 결정 이슈 초안을 decision.md 양식으로 써줘. 영향받는 곳(00·04·07·08·13, 코드 레포)과 이 결정이 깨지는 상황을 채우고, 생성은 하지 마.
```
```text
chagok-issue-writer로 12 백로그 4장 <행 번호>를 BE·FE 이슈 초안으로 쪼개줘. 담당은 ❓로 두고, gh issue create 명령은 보여 주기만 해.
```
```text
세 레포의 열린 P0-핵심 이슈와 마일스톤별 진행 상황을 조회해서 M2 통합 검증까지 남은 일을 표로 정리해줘. 조회만.
```

### 24.3 도메인관리 (도메인 전문가)

```text
F-<기능ID>의 업무 흐름과 정책을 02·04·05·06에서 찾아, 확정된 것·결정 대기·문서에 없음(❓)으로 나눠 정리해줘. 문서는 고치지 마.
```
```text
F-<기능ID>에서 사장·정비사·플랫폼 관리자가 할 수 있는 일과 403이어야 하는 일을 06과 08 기준으로 표로 만들어 줘.
```
```text
chagok-issue-writer로 F-<기능ID>의 이슈 분할 추천안을 만들어줘. BE·FE 짝 이슈, 선행 관계, 건드리는 패키지를 포함하고, 담당은 추천으로만 표시해. 실제 배정·생성은 하지 마.
```
```text
chagok-spec-sync 모드 B로 F-<기능ID>가 04·07·08·09·10·12에서 서로 맞는지 대조해줘. source-of-truth 순서로 어느 쪽을 고칠지 제안만.
```
```text
chagok-spec-sync 모드 A로 "<바꾸려는 명세>"의 영향 범위(문서·코드·테스트·프론트)와 문서 PR → 코드 PR 순서, 13 changelog 초안을 만들어줘.
```
```text
chagok-contract-checker 에이전트로 chagok-backend PR #<번호>가 바꾼 API를 08과 프론트에 대조해줘. 정비소 격리(남의 것 404)와 예외 응답도 08 기준으로 봐줘. 수정은 하지 마.
```
```text
08 9장의 X 테스트 중 F-<기능ID>에 해당하는 격리·권한 항목과 기대 결과를 뽑아 줘. 번호는 08 원문 그대로.
```

### 24.4 백엔드 개발자

```text
chagok-backend#<번호> 이슈를 chagok-issue-coder로 분석해서 작업 등급과 구현 계획(범위·수정 파일·책임 배치·의존 방향·재사용·DB 영향·API 영향·테스트·위험)을 보여 줘. 승인 전에는 코드를 쓰지 마.
```
```text
계획 승인합니다. 승인한 범위만 구현하고 테스트를 함께 써줘. 계획과 달라져야 하면 멈추고 다시 보고해. 끝나면 ./gradlew build 결과와, DB에 닿으면 빈 테스트 DB로 dbTest 결과를 PASS·FAIL·SKIPPED로 보여 줘.
```
```text
이번 변경이 CONVENTIONS 1장 7개 규칙(api 경계·의존 방향·cycle·screen·ErrorCode·상태 비저장·Flyway)을 지키는지 점검해서 PR 템플릿 「구조」 칸 형식으로 써줘.
```
```text
이번 변경의 정비소 격리를 점검해줘: shop_id를 @CurrentStaff에서만 받는지, getOwned를 쓰는지, A 토큰으로 B id가 404인지 테스트가 있는지. 해당 X 번호는 08 9장에서 확인해줘.
```
```text
이번 변경이 인증·권한(SecurityConfig, 401·403)에 닿는지 확인하고, 닿으면 L3 검증 항목(토큰 없음·만료·위조, 역할 403, EndpointGuardTest)을 실행 계획으로 보여 줘.
```
```text
이번 이슈에 DB 구조 변경이 필요한지 07과 기존 마이그레이션으로 확인해줘. 필요하면 새 V 번호 파일과 07 문서 PR이 먼저라는 것까지, 파일은 만들지 마.
```
```text
chagok-contract-checker 에이전트로 이번 브랜치의 Controller·DTO·ErrorCode를 08과 프론트 types.ts에 대조하고, 이어서 chagok-pr-reviewer 에이전트로 이 브랜치를 점검해줘.
```

### 24.5 프론트엔드 개발자

```text
chagok-frontend#<번호> 이슈를 chagok-issue-coder로 분석해서 화면(S-xx)·API(08 번호)·짝 백엔드 이슈 상태와 구현 계획을 보여 줘. 승인 전에는 코드를 쓰지 마.
```
```text
08 API <번호>의 JSON 예시로 features/<도메인>/types.ts와 mocks/를 만드는 계획을 보여 줘. 요청은 shared/api/client.ts만 거치고, Mock 전환은 api.ts에서만(CONVENTIONS 7장).
```
```text
이 화면의 상태 처리를 점검해줘: 로딩·빈 목록·400·401·403·404·409(version 충돌)·네트워크 실패에서 무엇을 보여 주는지, 실패 시 입력값이 유지되는지, 저장 버튼 중복 클릭이 막히는지(05 POL-120~129). 상태(미확인·여유·임박·도래)를 다시 계산하지 않는지도.
```
```text
계획 승인합니다. 승인한 범위만 구현하고, npm run lint && npm test && npm run build 결과를 PASS·FAIL로 보여 줘.
```
```text
백엔드 develop을 띄워 연동 확인하는 순서를 써줘(bootRun → health → npm run dev → 화면 흐름 → 기대 결과). 직접 띄우기 전에 한 줄로 알려 주고, DB는 바꾸지 마.
```
```text
chagok-contract-checker 에이전트로 이번 브랜치의 api.ts·types.ts·mocks/를 08과 백엔드에 대조하고, 이어서 chagok-pr-reviewer 에이전트로 점검해줘.
```

### 24.6 형상관리자

```text
세 레포의 열린 이슈·PR, 각 PR의 CI 상태와 done-verified 라벨 유무를 조회해서 표로 정리해줘. 조회만, 라벨·이슈를 바꾸지 마.
```
```text
chagok-pr-reviewer 에이전트로 chagok-backend PR #<번호>를 검토해줘. PR 범위가 이슈와 맞는지, CI 결과, 검증 근거(실행 결과 vs 주장), CODEOWNERS 주인 리뷰 필요 여부를 함께. 승인·코멘트·머지는 하지 마.
```
```text
chagok-backend PR #<번호>가 머지 조건(CI ✅, 팀원 확인, 완료 정의, done-verified)을 채웠는지 근거와 함께 확인해줘. CodeRabbit이 필요한 review-me PR인지도.
```
```text
세 레포의 origin/develop과 origin/main 차이(git log origin/main..origin/develop)와 마지막 태그를 조회해서 정합성을 보고해줘. fetch 외에 아무것도 바꾸지 마.
```
```text
chagok-release-check로 M2 통합 검증 릴리스 준비 상태를 점검해줘. 판정·막는 것·확인 필요와 릴리스 PR 본문 초안까지. PR·태그 생성은 하지 마.
```
```text
chagok-docs의 .claude/ 변경이 main에 릴리스됐어(릴리스 PR #<번호>). 팀 공지문(update-workspace.sh 한 명령 → 15장 --check 결과 → 새 세션 → 회신 양식, 28.1)과 .skill 재배포가 필요한 스킬 목록을 만들어줘. 공지 게시는 하지 마.
```

브랜치 점검이 필요하면: `chagok-branch-audit`는 **미구현**입니다. 지금은 아래 **읽기 전용 조회**만 씁니다(삭제·`fetch --prune`·worktree 정리 없음).

```bash
# 작업 폴더에서. 원격 브랜치 목록과 마지막 커밋 (조회만)
for r in chagok-docs chagok-backend chagok-frontend; do
  echo "== $r"; git -C "$r" for-each-ref --format='%(refname:short) %(committerdate:short)' refs/remotes/origin | grep -v -e 'origin/main$' -e 'origin/develop$' -e 'origin/HEAD'
done
gh pr list --repo OneMonthproJect/chagok-backend --state merged --limit 50 --json number,headRefName,mergedAt
```

### 24.7 DB관리자

```text
chagok-spec-sync 모드 B로 07 ERD와 db/migration/V*.sql(번호 순서대로 합친 최종 구조), Entity를 대조해서 테이블·컬럼·타입·NOT NULL·UNIQUE·FK·CHECK 차이를 표로 줘. 아무것도 고치지 마.
```
```text
chagok-backend PR #<번호>의 Flyway 변경을 검토해줘: 새 V 번호인지, 기존 버전 파일을 고치지 않았는지, 07 문서 PR 링크가 있는지, 빈 DB 새 설치·재실행 검증 근거가 있는지. 승인·머지는 하지 마.
```
```text
chagok-seed-builder 에이전트로 M2 통합 검증용 시드를 07 7장 기준으로 점검해줘. db/seed/demo_seed.sql만, DB 실행 없이, 기대 상태표를 돌려줘.
```
```text
dbTest를 빈 테스트 DB(chagok_test)로 돌리는 명령과 확인할 리포트 위치를 알려 줘. 공용 DB나 개발 DB는 쓰지 마. 실행은 내가 할게.
```
```text
이 변경이 DB 승인 대상(마이그레이션·시드, L3)인지 판정하고, DB관리 리뷰에서 확인할 항목(빈 DB 새 설치 + 재실행, 07 7.5 기대값, 되돌리는 방법)을 체크리스트로 줘.
```

### 24.8 대행 형상관리자 · 보조 DB관리자

- **형상관리 대행은 CONTRIBUTING 11장이 원본입니다(D-93: 대행 범위·독립 검토·`main` 보호·시작·종료).** 지금 대행 중인지는 11장 「현재 상태」 한 줄로 봅니다.
- **보조 DB관리의 대행 범위는 문서에 정의돼 있지 않습니다(❓, 후속 결정 후보).** 보조 역할이 주담당보다 넓은 권한을 갖지는 않습니다.
- 원본상 **누구나 할 수 있는 일**: develop 대상 PR을 확인하고, 완료 정의를 확인한 뒤 `done-verified`를 붙여 Squash merge하는 것은 "PR을 확인한 팀원"의 일입니다(CONTRIBUTING 2·5장). 읽기 전용 점검 스킬·에이전트 실행과 조회도 누구나 합니다.
- **보조 DB관리 추천안 (정책 아님)**: 정의가 생기기 전까지 위 범위에서만 움직이고, DB관리 리뷰(마이그레이션·시드 — 8장, ai-rules L3)는 주담당 확인을 받기를 권합니다. 필요하면 PM·주담당에게 이슈 댓글로 확인을 남깁니다(권장).
- 과거의 일회성 예외(#46 초기 협업 기간 대행 머지, #77 STARTER 정리, D-65)는 다시 쓰지 않습니다. 자기 PR도 CONTRIBUTING 5장대로 머지 전 팀원 1명 확인이 기본입니다(작은 문서·오타는 생략 가능).

```text
주담당 <이름>이 부재 중이야. 지금 내가 대행하려는 일 "<할 일>"이 문서상 모든 팀원이 할 수 있는 일인지, 형상관리자·DB관리 승인이 필요한 일인지 CONTRIBUTING·ai-rules·CODEOWNERS 근거로 판정해줘. 대행 범위가 문서에 없으면 그렇다고 말해줘.
```
```text
내가 대행한 작업 내역을 인수인계 메모로 정리해줘: 한 일, 확인한 근거(명령·결과), 하지 않은 일, 주담당이 결정할 것.
```

### 24.9 버그 수정과 공통 검토

```text
chagok-bug-fix로 "<현상>"을 봐줘. 1) 04·05·08 근거로 기대 동작 2) 재현 방법(실패하는 테스트 우선) 3) 원인(파일:줄)까지만 보고하고, 최소 수정 계획을 보여 준 뒤 승인받고 고쳐.
```
```text
수정 승인합니다. 원인 한 곳만 고치고 재발 방지 테스트를 추가해줘. 같은 패턴이 다른 곳에 있으면 고치지 말고 목록만. 끝나면 회귀 검증(build·관련 테스트) 결과를 보여 줘.
```
```text
chagok-pr-review로 다른 팀원의 PR #<번호>를 리뷰하고, 내가 직접 실행해 볼 순서(두 코드 레포 develop을 함께 띄우기)를 줘. 코멘트는 초안만.
```

### 24.10 Claude 작업이 중단됐을 때 인수인계

사용량 제한 등으로 대화가 끊길 것 같으면, 또는 다음 사람에게 넘길 때:

```text
지금까지의 작업을 인수인계 메모로 정리해줘: 이슈 번호와 브랜치, 승인받은 계획, 끝난 것, 남은 것, 실행한 검증과 결과(PASS·FAIL·SKIPPED·미실행), 미커밋 변경 파일 목록(git status), 다음에 할 첫 명령. 이 메모를 이슈 댓글로 올릴 수 있게 써 줘. 올리는 건 내가 할게.
```
```text
(새 대화에서) chagok-backend#<번호> 작업을 이어서 하려고 해. 이슈 댓글의 인수인계 메모와 현재 브랜치의 git status·git log origin/develop..HEAD를 읽고, 승인된 계획 범위 안에서 남은 일을 다시 계획으로 보여 줘. 승인 전에는 코드를 쓰지 마.
```

## 25. AI 사용 기록

원본: CONTRIBUTING 5장 「AI 사용 기록」(**확정**, chagok-docs#60), ai-rules 「AI만의 규칙」.

| 무엇 | 규칙 |
|---|---|
| 원본 기록 | **모든 PR 본문의 「AI 사용」 칸.** 「없음」/「있음」 중 하나를 반드시 체크하고, 있음이면 한 줄 `\| 날짜 \| 레포#이슈 \| 스킬·에이전트 \| 한 일 \| 사람이 바꾼 것 \|` |
| 스킬·에이전트 칸 | 실제로 쓴 이름. 에이전트는 `chagok-pr-reviewer (에이전트)`처럼. 안 썼으면 `Claude Code (스킬·에이전트 없음)` |
| 사람이 바꾼 것 | AI 결과에서 사람이 판단·수정·거절한 것 (AI가 채우지 않음) |
| docs 반영 | `docs/records/AI_USAGE_AI활용기록.md`에 **통합 담당(최은정)이 하루 단위로** 그날 머지된 세 레포 PR의 줄을 모아 docs PR 하나로. **팀원은 작업마다 AI_USAGE 전용 이슈·PR을 만들지 않습니다** |
| 누락·중복 방지 | 통합 담당이 머지된 PR 목록과 대조, 비어 있는 PR은 작성자에게 고치게 함, 통합 PR에 대조한 PR 번호를 남김. 기존 줄은 지우거나 덮어쓰지 않음 |
| PR 없는 AI 작업 (조사·결정 이슈 초안·읽기 전용 리뷰) | **확정** (D-67, chagok-docs#74). 그 작업이 남긴 이슈 본문 또는 대상 이슈·PR 댓글에 같은 형식의 한 줄. 통합 담당이 하루 통합 때 이슈·댓글도 조회해 옮김(누락 방지 ⑤). 후속 PR은 이미 통합된 줄을 다시 쓰지 않고 참조만 |
| AI 공동 작성자 | 커밋·PR에 넣지 않음(6.3). AI 계정을 Collaborator·Assignee·Reviewer·CODEOWNERS로 지정하지 않음 |

⚠️ 코드 레포 PR 템플릿의 「AI 사용」 줄은 아직 "있음 → chagok-docs `AI_USAGE`에 기록함"으로 적혀 있습니다(docs 템플릿은 최신). **CONTRIBUTING 5장이 원본**이므로 코드 레포 PR에서도 PR 본문에 한 줄을 적고 AI_USAGE에는 직접 쓰지 않습니다(템플릿 정리는 후속 후보).

## 26. 권한 제한과 금지 사항

| 구분 | 내용 | 지키는 장치 |
|---|---|---|
| 비밀 파일 | `.env`·`secrets/`·키 파일을 AI가 읽거나 출력하지 않음. 설정은 "있음/없음"까지만 | Read 도구의 `.env`류·`secrets/**`·`*.pem` 패턴은 settings.json deny, PowerShell 도구 읽기도 Read deny로 막힘(#178 시험). 그 밖(다른 `.env.*`, Bash 도구 경유 — 시험 안 함)은 ai-rules 지시문 |
| Git 보호 | force push, `main`·`develop` 직접 push 금지 | AI: `git push origin main/develop…`·`git push --force/-f…` 형태는 settings.json deny, 그 밖의 push는 ask(확인 창에서 거절) / 사람: 팀 규칙 |
| 사람 확인 | 커밋·push·PR 생성·머지·리뷰·코멘트·이슈 생성·태그·Release, 브랜치·worktree·stash 삭제, 원격 ref prune, PR·이슈·라벨 상태 변경, `gh api` 쓰기(#73) | settings.json ask + 팀 규칙. `gh issue delete`·`gh api` DELETE는 deny |
| 설정 패턴 밖 | 예: `-X` 없이 `-f`·`-F`만 준 `gh api`, `bash -c`·셸 별칭·스크립트·개인 래퍼·절대 경로로 부른 명령, `git config` 쓰기, PowerShell의 `cmd /c`·`Start-Process` (전체 목록 아님, 19.1. PowerShell 도구 자체는 `PowerShell(…)` 줄로 같은 deny·ask) | 확인 없이 실행될 수 있음(명령 문자열 매칭의 한계). 지시문으로 금지 유지 |
| 복사본 | 코드 레포 `.claude/rules·skills·agents`를 고치지 않음 | 코드 레포 settings.json deny(Edit) + 동기화 때 덮어씀 |
| DB | DB를 직접 실행·변경하지 않음. Flyway를 거치지 않는 스키마·데이터 변경 금지. 시연 데이터는 `db/seed/`에만 | 지시문 + pr-check |
| 범위 | 이슈 범위 밖, 차례가 오지 않은 단계, Non-goal을 빈 화면·버튼·API·테이블로 미리 만들지 않음 | 지시문 + 리뷰 |
| 검증 | 테스트를 통과시키려고 검증·보안·아키텍처 규칙을 끄거나 지우지 않음. 결과 없이 "완료·통과" 금지 | 지시문 + CI + 리뷰 |
| 문서 | 문서는 `chagok-docs`에서만 고침. 코드에 맞춰 문서를 고치지 않음 | 지시문 |
| ID | 기능·화면·API·테이블·테스트 ID를 지어내지 않음. 없으면 ❓ | 지시문 |
| 머지 | AI는 머지하지 않음. CI·에이전트 리뷰가 통과해도 사람이 확인·머지 | ask + 팀 규칙 |
| 브랜치·worktree 삭제 | 6.1 기준. AI가 임의로 지우지 않음 | 지시문 + settings.json ask(#73) |

## 27. 미구현 스킬과 미확정 정책

| 대상 | 상태 | 지금 할 일 |
|---|---|---|
| `chagok-branch-audit` (브랜치 읽기 전용 점검 스킬) | **미구현** — `SKILL.md` 없음. 판정 기준은 D-66으로 확정됐고 구현은 별도 L2 PR 대기 | 부르지 않음. 24.6의 읽기 전용 조회 사용 |
| 머지 후 브랜치 유지·정리 판정 | **확정** (D-66 ①) | 6.1 |
| 사후 리뷰 정의 | **확정** (D-66 ②, CONTRIBUTING 5장) | 6.1 |
| `done-verified` 검증 근거 기준 | **확정** (D-66 ③) | 6.1, 22장 |
| develop PR의 CodeRabbit 필요 판정 | **확정** (D-66 ④) | 8장 |
| settings.json ask 보강 | **반영** (#73, L3, 세 레포 같은 패턴) | 패턴 밖 명령(19.1)은 지시문으로 금지 유지 |
| PR 없는 AI 작업 기록 | **확정** (D-67) | 25장 |
| 프론트 인증 운영(토큰 저장 위치·401 이동·CORS·배포 출처) | **확정·코드 반영** (D-68, CORS는 D-97로 바뀜: 기본 차단 + 설정값 `chagok.cors.allowed-origins` 허용 목록) | 05 POL-11·126, 08 0.1, 09 S-01. 코드 frontend#43(S-01·401 이동)·#141(가드 테스트)·개발 Vite 프록시, backend `SecurityConfig`(CORS). 배포 같은 출처는 배포 때 확인 |
| 마일스톤 날짜·담당 | **확정** (PM, chagok-docs#315 issuecomment-7365058224·#328) | M3 12-03 13:00 · M4 12-08 13:00 (chagok-backend#291 issuecomment-7476727127) · M5 12-09 15:00 |
| 영역별 개발 담당·코드 레포 CODEOWNERS | 영역별 세부 분담은 이슈 착수 때 Assignee로(D-14). 실제 구현자는 STARTER 01 2·3장. 코드 레포 CODEOWNERS는 **`/.github/`만 기입**(backend#216·frontend#207), 나머지는 주석 | 이슈 Assignee로 분담. 영역별 줄은 담당이 정해지면 채움 |
| 형상관리 대행 범위·독립 검토 | **확정** (D-93, 대행 중) | CONTRIBUTING 11장 |
| 보조 DB관리 대행 범위 | **정의 없음** (❓) | 24.8 (추천안은 정책 아님) |
| Claude Code를 쓰는 팀원 명단(동기화·배포 공지 대상) | **미확인** (이전 「팀 회의에서 정할 것」) | 28.3 회신 양식으로 파악 |
| AI 공동 작성자 표기 금지·AI 사용 기록 방식이 과정의 AI 사용 기준과 맞는지 | **미확인** (이전 「팀 회의에서 정할 것」, 강사 확인) | 현행 규칙(6.3·25장) 유지 |
| CodeRabbit 실제 동작 | **동작 확인** (backend·frontend 릴리스·`review-me` 7건, `DEV_REVIEW_CodeRabbit.md`) | backend#128 자동 리뷰 SKIPPED는 릴리스 점검 때 확인(8장) |
| claude.ai `.skill` 최신 배포 | **미확인** | 28장 |
