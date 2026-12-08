# 차곡 레포 구조 · 협업 규칙 · AI 스킬 안내

> 레포 구조, 협업 규칙, 개발 절차, Claude 환경 설정, 스킬·에이전트 사용법을 한 곳에 모은 **총정리본**

상태: 2026-11-24 기준 (chagok-docs develop `c81e120`, 공용 `.claude/` 원본 `cf9ef3f` · chagok-docs#81 · 최은정(eunjung01230))
빠르게 시작하려면: [STARTER 04 Claude 스킬·에이전트 사용안내](../etc/STARTER/04_Claude_스킬_에이전트_사용안내.md)

## 0. 이 문서는

차곡을 어떤 레포 구조로 만들었고, 각 파일이 무슨 일을 하며, 우리가 어떤 규칙과 AI 스킬·에이전트로 일하는지를 정리한 안내서입니다. 규칙을 지키는 수고는 사람 대신 자동 검사와 스킬이 최대한 맡도록 설계했습니다.

| 문서 | 역할 |
|---|---|
| **이 GUIDE** | 전체 총정리본. 팀원에게 전달하는 모든 명령어가 여기에 있습니다 |
| [STARTER 04](../etc/STARTER/04_Claude_스킬_에이전트_사용안내.md) | 개발 착수용 빠른 사용 설명서 (이 문서의 요약, 의미가 같아야 함) |
| `CONTRIBUTING.md` · `CONVENTIONS.md` · `.claude/rules/ai-rules.md` · `SKILL.md` · 에이전트 파일 | **실제 규칙과 절차의 원본** |

- **이 문서와 원본이 다르면 원본이 기준입니다.** 문서끼리 다르면 `.claude/rules/source-of-truth.md` 순서(3장)를 따릅니다.
- 이 문서에서 쓰는 상태 표기:

| 표기 | 뜻 |
|---|---|
| **확정** | 기준 문서·CONTRIBUTING·결정 기록(13 changelog, 닫힌 `결정` 이슈)에 있음 |
| **결정 대기** | `결정` 이슈가 열려 있음. 이 문서의 추천안은 정책이 아님 |
| **미구현** | 설계·제안만 있고 파일이 없음. 사용할 수 없음 |
| **미검증** | 실행 근거가 없음. 통과로 세지 않음 |
| 💡 | 원본 문서에 남아 있는 제안값 (CONVENTIONS 6·7장, 시연 DB 이름 등) |
| ❓ | 원본끼리 다르거나 정의가 없음. 임의로 정하지 않고 보고함 |

## 1. 프로젝트와 개발 환경

차곡은 소규모 정비소용 예약 CRM입니다. 예약 관리가 기본, 정비 이력 기반 재방문 관리가 차별화 기능입니다. **MVP = P0 + P1**, 우선순위는 **기능 수보다 완성도**입니다.

| 영역 | 기술 (근거: 각 레포 README·build.gradle·package.json·CI) |
|---|---|
| 백엔드 | Java 21 · Spring Boot · Gradle Wrapper · MySQL 8 · Flyway |
| 프론트 | React 19 · Vite · TypeScript(공통 API·타입·로직은 `.ts`, 현재 화면 컴포넌트는 `.jsx`) · Vitest · ESLint |
| 협업 | GitHub Organization `OneMonthproJect`, 공개 레포 3개, GitHub Free 운영 |
| AI | Claude Code(로컬, 스킬 + 에이전트), claude.ai(스킬만) |

**지금 단계 (2026-11-27)**

| 마일스톤 | 상태 |
|---|---|
| M1 설계 확정 | **통과** (2026-11-23, 태그 `v0.1-m1-design`, chagok-docs#46) |
| 공통 기반 B-0~B-3 | develop에 있음 (backend#11·#4·#9·#12, frontend#10) — 조건부 통과, 남은 조건은 [STARTER 00](../etc/STARTER/00_현재_개발현황.md) |
| M2 통합 검증 | **통과** (2026-11-26, 세 레포 태그 `v0.5-m2-integration`) |
| P0-나머지 | 구현 이슈 모두 닫힘(2026-11-27) |
| V2 기준 P0 통합검증 (마일스톤 아님) | 진행 중. 기준은 12 8장(chagok-docs#192 (C)안). 결과 보고 2026-11-27(chagok-backend#128·chagok-frontend#97 본문), 최종 통과 판정·P1 착수 결정은 PM. M3라고 부르지 않음 |
| M3 · M4 · M5 | 대기. 통과 조건은 00 8장 그대로(M3 = P0·P1 전부) |

**한눈에 보는 작업 흐름**: 팀원은 모두 각 레포의 `develop`에 PR로 올리고, `main`에는 형상관리자만 정해진 네 번(M2 · M3 · M4 · M5) 세 레포를 함께 올립니다.

```text
이슈(해당 레포) → 최신 develop에서 브랜치 → (Claude면 계획 → 승인) → 구현 + 테스트 → 로컬 검증
→ develop으로 PR (Closes #n, 일부 완료면 Refs #n, 명세가 바뀌면 문서 PR 링크) → 자동 검사(❌면 머지하지 않음) + 팀원 확인
→ done-verified → Squash merge → issue-close가 이슈를 닫음
                 ↓ (M2 · M3 · M4 · M5)
형상관리자: 세 레포 develop → main 릴리스 PR(Refs #n) → (코드 레포) CodeRabbit 점검 → Merge commit + 같은 태그
```

**누가 무엇을 부르나 (요약)** — 자세한 것은 18·19·23·24장

| 언제 | 누가 | 어느 레포에서 | 스킬 | 에이전트 (Claude Code) |
|---|---|---|---|---|
| 새 아이디어 · 범위 추가 (P2 착수 의견은 거절, D-70) | PM | docs | `chagok-scope-guard` | `chagok-scope-keeper` |
| 이슈 만들기 | 형상관리 · PM (도메인관리는 분할 추천) | docs | `chagok-issue-writer` | — |
| 이슈 구현 (PR 본문 초안까지) | 구현 담당 | backend · frontend | `chagok-issue-coder` | — (메인 대화) |
| 버그 | 구현 담당 | backend · frontend | `chagok-bug-fix` | — (메인 대화) |
| PR 올리기 직전 자가 점검 · PR 리뷰 | 작성자 · 확인하는 팀원 | 해당 레포 | `chagok-pr-review` | `chagok-pr-reviewer` |
| 명세 바꾸기 전 · 문서 대조 | 도메인관리 · 누구나 | 어디서나 | `chagok-spec-sync` 모드 A · B | — |
| API 계약 점검 | 구현 담당 · 도메인관리 | backend · frontend | `chagok-spec-sync` 모드 C | `chagok-contract-checker` |
| 시연 준비 | DB관리 | backend | `chagok-seed-data` | `chagok-seed-builder` |
| 릴리스 전 | 형상관리자 | 작업 폴더 (세 레포) | `chagok-release-check` | — |

## 2. 레포 3개와 각 파일의 역할

### 2.1 왜 문서를 따로 뺐나

백엔드와 프론트를 나누면, 둘이 함께 기준으로 삼는 것(API 명세, ERD, 화면 명세, 협업 규칙, AI 규칙)을 어디에 둘지가 문제가 됩니다. 한쪽 레포에 두면 다른 쪽 담당은 남의 레포에서 계약서를 고쳐야 하고, 양쪽에 복사하면 한쪽만 고치는 순간부터 둘이 갈라집니다. 그래서 공용인 것은 어느 코드 레포에도 속하지 않는 세 번째 레포에 둡니다. 원칙은 하나입니다: **원본은 한 곳에만 두고, 나머지는 가리키기만 한다.**

| 무엇 | 원본 위치 | 코드 레포에서는 |
|---|---|---|
| 기획 문서 00~13 | `chagok-docs/docs/` | 읽기만 (`../chagok-docs/docs/`) |
| 협업 규칙 · 코드 구조 규칙 | `chagok-docs/CONTRIBUTING.md` · `CONVENTIONS.md` | 읽기만 |
| AI 공용 규칙 · 스킬 · 에이전트 | `chagok-docs/.claude/rules·skills·agents` | `sync-claude.sh`로 **복사, 커밋 안 함** |
| AI 권한 설정 | 레포마다 `.claude/settings.json` | 레포마다 다름 (커밋된 파일, 동기화 대상 아님) |
| AI 안내 | 레포마다 `CLAUDE.md` | 레포마다 다름 (그 레포에만 해당하는 것만) |
| CI · pr-check · CODEOWNERS · CodeRabbit | 레포마다 `.github/` | 레포마다 다름 (경로가 다르므로) |

레포마다 다른 것은 달라야 정상입니다. 문제는 같아야 할 것이 달라지는 경우라서, 같아야 할 것은 원본을 하나만 둡니다.

### 2.2 작업 폴더

세 레포는 한 폴더 안에 나란히 clone합니다. 코드 레포의 설정과 스크립트가 `../chagok-docs`를 기준으로 동작하므로 **세 레포가 반드시 같은 폴더에 나란히** 있어야 합니다. 작업 폴더 이름(`chagok`, `ChaGok` 등)은 자유입니다.

```text
chagok/                      ← 내 PC의 작업 폴더 (레포 아님)
├── chagok-docs/             기준 문서 · 협업 규칙 · 공용 Claude 설정 원본
├── chagok-backend/          백엔드 코드 + 복사된 Claude 설정
└── chagok-frontend/         프론트 코드 + 복사된 Claude 설정
```

### 2.3 chagok-docs

```text
chagok-docs/
├── docs/                 기획·설계 문서 00~13 + etc/ (이 안내서, STARTER/)
├── .github/              문서·결정 이슈 템플릿, PR 템플릿, pr-check, 라벨, CODEOWNERS
├── .claude/
│   ├── settings.json     이 레포용 AI 권한 설정
│   ├── rules/            ai-rules.md · source-of-truth.md   ← 세 레포 공용 원본
│   ├── skills/           스킬 8개                            ← 세 레포 공용 원본
│   └── agents/           에이전트 4개                         ← 세 레포 공용 원본
├── scripts/              setup-workspace.sh · update-workspace.sh · sync-claude.sh · ai-tools.sh · setup-labels.sh
├── README.md             프로젝트 소개, 레포 3개, 마일스톤 표, 팀 역할
├── CONTRIBUTING.md       협업 규칙 (세 레포 공통)
├── CONVENTIONS.md        코드 구조 규칙 (백엔드·프론트)
└── CLAUDE.md             이 레포에서 AI로 작업할 때
```

### 2.4 chagok-backend · chagok-frontend

```text
chagok-backend/                          chagok-frontend/
├── src/main/java/…/                     ├── src/
│   global/ domain/ screen/              │   ├── app/ shared/
├── src/main/resources/db/migration/     │   └── features/ pages/
│   V*.sql (Flyway)                      ├── design/  디자인 자료 v1.0~v3.0·프로토타입·CHANGELOG
├── db/seed/  demo_seed.sql, 실행기       │   (기준 자료, 구현 여부는 README)
├── .github/  기능·버그 템플릿, PR 템플릿, backend-ci / frontend-ci, pr-check, issue-close, 라벨, CODEOWNERS
├── .claude/settings.json   (rules·skills·agents·.synced-from은 복사본, .gitignore)
├── .coderabbit.yaml
├── CLAUDE.md · README.md
└── .gitignore · .gitattributes · .editorconfig
```

### 2.5 주요 파일별 역할

| 위치 | 역할 | 누가 주로 보나 |
|---|---|---|
| `chagok-docs/CONVENTIONS.md` | 코드 구조 규칙의 유일한 원본: 7개 규칙, 패키지 구조, 의존 방향, 한 곳에만 둘 규칙, DB(Flyway), 변경 검증표, 프론트 Mock | 구현 담당 전원 |
| `chagok-docs/CONTRIBUTING.md` | 협업 규칙: 레포 3개, 브랜치 · 이슈 · 커밋 · PR · AI 사용 기록 · 릴리스 · 문서 동기화 · 패키지 주인 · 단계별 규칙 | 전원 |
| `docs/00·04·07·08` | 기준 문서: 범위, 기능 ID·테스트 T·R·H·K·L, ERD·시드표, API·에러 코드·X 테스트. 모든 ID의 출처 | 전원 |
| `docs/11_architecture` | 구조를 "왜" 그렇게 정했는지 (규칙 자체는 CONVENTIONS) | 전원 |
| `docs/12_backlog` | 기능 ID ↔ 백엔드·프론트 이슈 ↔ 담당 ↔ 선행 표. 진행 상태 원본은 Projects 보드 | PM, 형상관리 |
| `docs/13_changelog` | 기획이 왜 바뀌었는지 + 그 결정이 깨지는 상황. 문서끼리 어긋날 때 가장 먼저 보는 결정 기록 | 전원 |
| `docs/` 하위 폴더 | `guide/` 이 안내서와 주제별 안내 · `quality/` 테스트 명세·CI 기준선·품질 점검 · `planning/` 기획안·조사 · `legal/` 약관·개인정보 초안 · `records/` AI 활용 기록·CodeRabbit·트러블슈팅 · `etc/STARTER/` 개발 착수 자료. 전체 지도는 `docs/README.md` | 전원 |
| `scripts/setup-workspace.sh` | 작업 폴더 준비: 빠진 레포 clone, 세 레포 develop 전환, AI 설정 복사 (처음 한 번) | 전원 |
| `scripts/update-workspace.sh` | 이미 클론한 뒤 한 번에 적용: 안전한 최신화 → AI 설정 동기화 → 외부 도구 확인 (13장) | 전원 |
| `scripts/sync-claude.sh` | `chagok-docs`의 승인된 공용 AI 설정(기본 `origin/main`)을 코드 레포 `.claude/`로 복사 (14장) | Claude Code 쓰는 팀원 |
| `scripts/ai-tools.sh` | 외부 AI 도구(선택) 상태 확인, 고정 버전 스킬 설치·제거 (11.1) | 필요한 사람 |
| `scripts/setup-labels.sh` | 세 레포 라벨 한 번에 생성 | 형상관리 |
| 레포마다 `.github/CODEOWNERS` | 패키지 주인. PR이 그 경로를 건드리면 주인에게 자동 리뷰 요청. docs는 D-14로 기입됨, **코드 레포 두 곳은 `/.github/`만 `@dyk816 @eunjung01230`**(D-93 대행이 끝나면 뺌, 리뷰 요청만 가고 승인 강제는 아님), 나머지는 아직 주석 — 영역별 담당이 정해지면 채움 | 형상관리 |
| 레포마다 `.github/ISSUE_TEMPLATE/` | docs: 문서 · 결정 / 코드 레포: 기능(짝 이슈 칸 포함) · 버그 | 전원 |
| 레포마다 `.github/PULL_REQUEST_TEMPLATE.md` | `Closes #`, 「문서 PR」 칸, 테스트 결과, 완료 정의, 구조 체크, AI 사용 | 전원 |
| `.gitattributes` | 줄바꿈을 LF로 통일. Windows에서 생기는 가짜 변경 방지 | 자동 |

## 3. 기준 문서와 원본 관리 원칙

기획 문서가 기준이고, 기획 문서는 `chagok-docs`에만 있습니다. 코드와 문서가 다르면 코드에 맞춰 문서를 슬쩍 고치지 않고, 어느 쪽이 맞는지 팀이 정합니다.

문서끼리 어긋날 때의 판단 순서 (원본: `.claude/rules/source-of-truth.md`, Claude Code가 세션마다 자동으로 읽음 — 코드 레포에서는 복사본):

1. **결정 기록**: `13_changelog`와 닫힌 `결정` 이슈의 「결정 결과」. 날짜가 늦은 것이 우선입니다.
2. **기준 문서** 00 · 04 · 07 · 08: 문서마다 자기 영역의 원본입니다. 00은 범위 · 단계(MVP = P0 + P1), 04는 기능 ID · 규칙 · 테스트, 07은 테이블 · 제약 · 시드표, 08은 API · 응답 · 에러 코드 · X 테스트 · JSON 예시.
3. **나머지 문서**(01 · 02 · 03 · 05 · 06 · 09 · 10 · 11 · 12 · 그 밖의 `docs/` 하위 폴더 — `docs/README.md` 문서 지도): 위에 맞춰 고치는 대상입니다. 이 GUIDE와 STARTER도 여기에 속합니다.

기준 문서끼리 다르면 어느 쪽도 고르지 않고 `결정` 이슈로 올립니다. 단, 00에서 P2 · Non-goal인 기능이 다른 문서에 구현 대상으로 들어와 있으면 00이 맞습니다.

## 주제별 안내 (4장·6~29장)

4장과 6~29장은 아래 주제별 안내로 나눴다(2026-12-08). 장 번호는 그대로다 — 「GUIDE 13장」은 01, 「GUIDE 18장」은 04를 열면 같은 번호의 장이 있다.

| 안내 | 장 | 언제 읽나 |
|---|---|---|
| [개발 환경 설치 · 최신화 · AI 설정 동기화](GUIDE_01_개발환경_설치_AI설정동기화.md) | 11·12·13·14·15·28 | 처음 PC를 준비할 때, 세 레포와 공용 AI 설정을 최신으로 맞출 때, `.claude/` 설정을 바꾼 뒤 팀원에게 퍼뜨릴 때 |
| [Git 협업 · CI · CodeRabbit · 마일스톤과 릴리스 · 문서와 코드 맞추기](GUIDE_02_협업_Git_CI_릴리스.md) | 6·7·8·9·10 | 브랜치·이슈·커밋·PR을 만들 때, CI가 무엇을 보는지 알고 싶을 때, 릴리스·CodeRabbit 처리, 명세를 바꿀 때 |
| [코드 구조 · 작업 등급 · 이슈 착수부터 머지까지 · 검증과 완료 판정](GUIDE_03_개발작업_절차_검증.md) | 4·20·21·22 | 이슈를 맡아 코드를 쓰기 전, 작업 등급(L0~L3)과 필요한 검증을 정할 때, 완료를 판정할 때 |
| [Claude 스킬·에이전트 사용법과 AI 사용 규칙](GUIDE_04_AI_스킬_에이전트_사용.md) | 16·17·18·19·23·24·25·26·27 | AI 스킬·에이전트를 고르고 부를 때, 역할별로 복사해 쓰는 명령, AI 사용 기록·금지 사항 |
| [FAQ와 문제 해결](GUIDE_05_FAQ_문제해결.md) | 29 | 설치·동기화·CI·Git에서 막혔을 때 |
| [운영: DB 백업 · 복원 · 배포 롤백](GUIDE_06_운영_백업복원_롤백.md) | 0~9 (이 파일 안 번호) | 운영 배포·업그레이드 직전, 백업을 설정할 때, 배포 뒤 문제가 생겨 되돌릴지 정할 때 |

GUIDE_06은 GUIDE에서 나눈 장이 아니라 새로 쓴 안내다. 장 번호는 그 파일 안에서만 쓰고, 다른 문서에서는 「GUIDE_06 4.1」처럼 파일 이름과 함께 가리킨다(「GUIDE 4장」은 03의 4장이다).

| 장 | 파일 |
|---|---|
| 4장 | [GUIDE_03_개발작업_절차_검증.md](GUIDE_03_개발작업_절차_검증.md) |
| 6장 | [GUIDE_02_협업_Git_CI_릴리스.md](GUIDE_02_협업_Git_CI_릴리스.md) |
| 7장 | [GUIDE_02_협업_Git_CI_릴리스.md](GUIDE_02_협업_Git_CI_릴리스.md) |
| 8장 | [GUIDE_02_협업_Git_CI_릴리스.md](GUIDE_02_협업_Git_CI_릴리스.md) |
| 9장 | [GUIDE_02_협업_Git_CI_릴리스.md](GUIDE_02_협업_Git_CI_릴리스.md) |
| 10장 | [GUIDE_02_협업_Git_CI_릴리스.md](GUIDE_02_협업_Git_CI_릴리스.md) |
| 11장 | [GUIDE_01_개발환경_설치_AI설정동기화.md](GUIDE_01_개발환경_설치_AI설정동기화.md) |
| 12장 | [GUIDE_01_개발환경_설치_AI설정동기화.md](GUIDE_01_개발환경_설치_AI설정동기화.md) |
| 13장 | [GUIDE_01_개발환경_설치_AI설정동기화.md](GUIDE_01_개발환경_설치_AI설정동기화.md) |
| 14장 | [GUIDE_01_개발환경_설치_AI설정동기화.md](GUIDE_01_개발환경_설치_AI설정동기화.md) |
| 15장 | [GUIDE_01_개발환경_설치_AI설정동기화.md](GUIDE_01_개발환경_설치_AI설정동기화.md) |
| 16장 | [GUIDE_04_AI_스킬_에이전트_사용.md](GUIDE_04_AI_스킬_에이전트_사용.md) |
| 17장 | [GUIDE_04_AI_스킬_에이전트_사용.md](GUIDE_04_AI_스킬_에이전트_사용.md) |
| 18장 | [GUIDE_04_AI_스킬_에이전트_사용.md](GUIDE_04_AI_스킬_에이전트_사용.md) |
| 19장 | [GUIDE_04_AI_스킬_에이전트_사용.md](GUIDE_04_AI_스킬_에이전트_사용.md) |
| 20장 | [GUIDE_03_개발작업_절차_검증.md](GUIDE_03_개발작업_절차_검증.md) |
| 21장 | [GUIDE_03_개발작업_절차_검증.md](GUIDE_03_개발작업_절차_검증.md) |
| 22장 | [GUIDE_03_개발작업_절차_검증.md](GUIDE_03_개발작업_절차_검증.md) |
| 23장 | [GUIDE_04_AI_스킬_에이전트_사용.md](GUIDE_04_AI_스킬_에이전트_사용.md) |
| 24장 | [GUIDE_04_AI_스킬_에이전트_사용.md](GUIDE_04_AI_스킬_에이전트_사용.md) |
| 25장 | [GUIDE_04_AI_스킬_에이전트_사용.md](GUIDE_04_AI_스킬_에이전트_사용.md) |
| 26장 | [GUIDE_04_AI_스킬_에이전트_사용.md](GUIDE_04_AI_스킬_에이전트_사용.md) |
| 27장 | [GUIDE_04_AI_스킬_에이전트_사용.md](GUIDE_04_AI_스킬_에이전트_사용.md) |
| 28장 | [GUIDE_01_개발환경_설치_AI설정동기화.md](GUIDE_01_개발환경_설치_AI설정동기화.md) |
| 29장 | [GUIDE_05_FAQ_문제해결.md](GUIDE_05_FAQ_문제해결.md) |


## 5. 팀 역할 — 개발 역할과 운영 역할

운영 역할은 개발 역할과 **겸임**합니다. 역할·소속은 **확정**(D-14, README 팀 표)이고, 기능별 개발 담당은 이슈의 GitHub Assignee로 정합니다(PM·형상관리가 지정). 영역별로 실제 구현한 사람은 [STARTER 01](../etc/STARTER/01_P0_핵심기능_담당배정.md) 2·3장에 있고, 12 7장 담당 표는 착수 때 그대로 비어 있습니다.

| 팀원 | GitHub | 개발 | 운영 역할 (확정) | 보조 역할 |
|---|---|---|---|---|
| 김예린 | `paaaraaaeaaa` | 백엔드 | **PM** — 범위·마일스톤 진행, M2·M3 검증 진행, M5 시연 흐름, D-15 일정 | 서브 도메인관리 |
| 최은정 | `eunjung01230` | 프론트 | **도메인관리** — 정비 항목·주기표, 주기 계산 규칙 검증, 명세 정합성 | 대행 형상관리(CONTRIBUTING 11장) · 서브 DB관리, AI 사용 기록 통합 담당(#60) |
| 이재성 | `godgeul-glitch` | 프론트 | **DB관리** — ERD, Flyway 마이그레이션, 시드 | — |
| 이영주 | `softy20` | 백엔드 | **DB관리** — ERD, Flyway 마이그레이션, 시드 | — |
| 김동윤 | `dyk816` | 백엔드 | **형상관리** — Organization·레포, 브랜치 전략, 커밋 규칙, PR 리뷰·머지, 릴리스, CI, `.github/`·`.claude/`·`scripts/` 주인 | — |

- 개발 인원: 백엔드 3명(김예린·이영주·김동윤), 프론트 2명(최은정·이재성).
- **형상관리 대행**은 CONTRIBUTING 11장이 원본입니다(D-93: 대행 범위, 독립 검토, `main` 보호, 시작·종료, 「현재 상태」). **보조 DB관리의 대행 범위는 정의돼 있지 않습니다(❓).** 보조 역할이 주담당보다 넓은 권한을 갖지 않습니다. 과거의 일회성 예외(#46 초기 대행 머지, #77 STARTER 정리, D-65 Git 사전 준비)는 다시 쓰지 않습니다. 자세한 내용은 24.8.

## 30. 관련 문서

| 문서 | 위치 |
|---|---|
| 빠른 사용 설명서 | [STARTER 04](../etc/STARTER/04_Claude_스킬_에이전트_사용안내.md) |
| 개인별 빠른 안내 | [STARTER/PERSONAL](../etc/STARTER/PERSONAL) — 각 파일 맨 앞 「AI 개발 환경 최신화 및 역할별 효율적 사용」 |
| 개발 착수 자료 | [STARTER 00 현황](../etc/STARTER/00_현재_개발현황.md) · [01 역할·담당](../etc/STARTER/01_P0_핵심기능_담당배정.md) · [02 이슈 체계](../etc/STARTER/02_P0_개발이슈_생성계획.md) · [03 클론·환경](../etc/STARTER/03_공통_클론_개발환경.md) · [05 협업 절차](../etc/STARTER/05_공통_협업_개발절차.md) · [06 검토·배정](../etc/STARTER/06_도메인전문가_검토_배정절차.md) |
| 협업 규칙 · 코드 규칙 | [CONTRIBUTING.md](../../CONTRIBUTING.md) · [CONVENTIONS.md](../../CONVENTIONS.md) |
| AI 규칙 | [ai-rules.md](../../.claude/rules/ai-rules.md) · [source-of-truth.md](../../.claude/rules/source-of-truth.md) |
| 스킬 · 에이전트 원본 | [.claude/skills/](../../.claude/skills) · [.claude/agents/](../../.claude/agents) |
| 스크립트 | [setup-workspace.sh](../../scripts/setup-workspace.sh) · [update-workspace.sh](../../scripts/update-workspace.sh) · [sync-claude.sh](../../scripts/sync-claude.sh) · [ai-tools.sh](../../scripts/ai-tools.sh) |
| 결정 기록 | [13 changelog](../13_changelog_기획변경이력.md) |
| AI 활용 기록 | [AI_USAGE](../records/AI_USAGE_AI활용기록.md) |

## 31. 이 안내서 변경 이력

| 날짜 | 레포 | 바뀐 것 |
|---|---|---|
| 2026-11-30 | chagok-docs#265 | 결정 1 기록(PR A): 28.1 배포 기준 근거·릴리스 앞당김, `scripts/` 예외(develop ff 즉시 실행·L3), 16장 `.skill` 재배포 시점을 릴리스 뒤로 |
| 2026-11-30 | chagok-docs#265 | #212 사후 리뷰 후속(PR B): 11.1 `ai-tools.sh` 설치 검사(내용 해시·링크·실행 파일)·라이선스 고지 복사·`remove --force`·옛 설치 안내, 14장 `--ref`는 승인 증명 아님·덮어쓰기 규칙(같은 이름 개인 파일 보호, 기록 없을 때 백업)·시험 스크립트, 29장 FAQ 문구 |
| 2026-11-28 | chagok-docs#208 | AI 개발 환경 최적화: 11.1 외부 도구(선택·고정 버전·호출 조건, `ai-tools.sh`), 13장 한 명령 최신화(`update-workspace.sh`, 작업 중 레포 건너뜀), 14장 동기화 기준을 승인·릴리스된 `origin/main`으로(`--ref` 승인 버전·복구, 내용 같으면 복사 안 함, 개인 파일 보존, 실패 시 원상), 15장 `--check` 확인, 21·22·24.1 검증 재사용·토큰 습관, 28장 릴리스 후 배포·되돌리기·회신 양식, 29장 복구·토큰·충돌 FAQ, 30장 개인 가이드 링크 |
| 2026-11-24 | chagok-docs#86 | D-66~D-68 반영(2026-11-23 팀 회의 결정, 전원 참석, 기록 최은정): 6.1 브랜치 정리를 확정 규칙(머지 후 유지·형상관리 승인 후 정리)으로, 8장 CodeRabbit 필요 판정, 25장 PR 없는 AI 작업 기록, 27장 결정 대기 → 확정(branch-audit은 계속 미구현) |
| 2026-11-24 | chagok-docs#81 | 개발 착수용 총정리본으로 개편: 상태 표기(확정·결정 대기·미구현·미검증), 지금 단계(M1 통과·기반 머지), 팀 역할(D-14), 브랜치 정리 현행 규칙·#72 결정 대기·STARTER 00·05 불일치·안전 권장(정책 아님), Claude Code 설치·인증 구분, 최초 클론·기존 클론 최신화·개별/일괄 동기화·버전 확인 명령, Claude Code ↔ claude.ai, 스킬 8개·에이전트 4개 상세(지시문 제한 ↔ settings 강제), L0~L3(ai-rules·레포 CLAUDE.md, ErrorCode 표기 차이 ❓), 착수~머지 19단계, 검증 용어, 역할별 순서·명령어, AI 사용 기록(#60, #74 대기), 미구현·미확정, 재배포·회신 양식, FAQ. 테스트 ID는 번호 대신 04·08 원본을 가리키게 함. 「팀 회의에서 정할 것」은 확정(D-20·D-22·D-51·D-14)과 대기·미확인(D-15, 영역별 담당, 시연 DB 이름 💡, Claude Code 사용자 명단, 강사 확인)으로 나눠 1·4·5·27장에 반영. 자가 점검(chagok-pr-reviewer) 지적 반영: settings deny 패턴 범위를 정확히, 에이전트 필수/조건 구분, 보조 역할 추천안 표시 |
| 2026-11-24 | #68 | 격리·인증 테스트 범위를 08 9장 X 전체로 (CONTRIBUTING 7장과 같음) |
| 2026-11-23 | 단계 이름 | 공식 단계 이름 변경: 관문 1 → M1 설계 확정, 중간 점검 → M2 통합 검증, MVP 점검 → M3 MVP 검증, 관문 2 → M4 기능 동결, 발표 → M5 최종 시연. 릴리스 태그 `v0.1-m1-design` · `v0.5-m2-integration` · `v0.8-m3-mvp` · `v0.9-m4-freeze` · `v1.0-m5-demo` (13 changelog) |
| 2026-11-22 | D-49 | GitHub 기본 브랜치 `main` 유지: 팀원 PR 대상 `develop` 명시, `issue-close` 워크플로(`done-verified` 라벨), 릴리스 PR은 `Refs #`만, 브랜치 자동 삭제 끔, Squash 커밋 = PR 제목 |
| 2026-11-22 | v11 | GitHub Free 운영(승인·브랜치 보호 강제 없음, ❌ PR 머지 금지), CodeRabbit 릴리스 중심, 차단·경고 기준, 비밀값·DB 규칙 검사, 시연 시드 분리(`db/seed/`), Gradle Wrapper·CI 3단계, ArchitectureTest, AI 개발 6단계 |
| 2026-11-22 | v10 | 기획안 v10과 버전을 맞춤. Organization `OneMonthproJect`·공개 레포, 예약 상세 패널용 `screen/booking`, 점검 결과·예약 목적·홈·도면 결정 반영 |
| 2026-11-22 | v8 | 레포 3개로 전면 개편: 원본 위치 표, 작업 폴더, `sync-claude.sh` 배포, 레포별 자동 검사 · 문서 PR 링크. MVP = P0 + P1, P2 규칙. Flyway 기준 |
| 2026-11-20 | v7 | 스킬 8개 v7 반영, 배포를 `git pull` 기준으로, claude.ai용 `.skill` 배포 |
| 2026-11-20 | v6 | `.claude/rules/source-of-truth.md` 추가 반영 |
| 2026-11-20 | v5 | 첫 판 |
