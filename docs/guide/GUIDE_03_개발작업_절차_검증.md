# 차곡 안내 — 코드 구조 · 작업 등급 · 이슈 착수부터 머지까지 · 검증과 완료 판정

> [GUIDE 레포 구조 · 협업 규칙 · AI 스킬 안내](GUIDE_레포구조_협업규칙_AI스킬안내.md)의 주제별 안내다. **장 번호(4·20·21·22장)는 GUIDE 원래 번호 그대로**라 다른 문서의 「GUIDE n장」 참조가 그대로 통한다.
> 언제 읽나: 이슈를 맡아 코드를 쓰기 전, 작업 등급(L0~L3)과 필요한 검증을 정할 때, 완료를 판정할 때.
> 이 안내와 원본(`CONTRIBUTING.md`·`CONVENTIONS.md`·`.claude/rules/ai-rules.md`·각 `SKILL.md`·에이전트 파일)이 다르면 원본이 기준이다(GUIDE 0장). 상태 표기(확정·결정 대기·미구현·미검증·💡·❓)도 GUIDE 0장과 같다.

---

## 4. 코드 구조와 설계 원칙

코드 규칙의 원본은 `CONVENTIONS.md`입니다(백엔드는 1~6·8·9장, 프론트는 7장). 패키지 구조·의존 방향(2·3장)은 M1 설계 확정에서 **확정**됐습니다(D-20, chagok-docs#46). 6장 DB·7장 프론트 구조에는 💡 제안값이 남아 있습니다. 사람이 기억할 것은 아래 7개뿐이고, 나머지는 ArchUnit 테스트 · ESLint · CodeRabbit · pr-check가 지킵니다.

백엔드(`chagok-backend`)는 세 층으로 나눕니다.

| 층 | 하는 일 | 패키지 |
|---|---|---|
| `global/` | 모든 도메인이 쓰는 기반 | 보안 설정, 로그인 정보, 오류, 공통 응답, Clock |
| `domain/` | 업무 도메인. 표를 가짐 | shop · account · customer(+vehicle) · item · maintenance · reservation · cycle(계산만) |
| `screen/` | 화면 조립 전용. 표 없음 | target(재점검 대상 목록) · visit(방문 중 안내) · booking(예약 상세 패널) |

도메인 하나의 안쪽은 `api` · `controller` · `dto` · `service` · `entity` · `repository`입니다. 다른 패키지가 import할 수 있는 건 `api`(interface · record · enum)뿐이라, 도메인 안쪽을 바꿔도 밖은 무너지지 않습니다.

프론트(`chagok-frontend`)도 같은 생각입니다. `shared`(공통) ← `features`(도메인별) ← `pages`(화면 조립)이고, feature끼리는 import하지 않으며 ESLint가 막습니다. 모든 요청은 `shared/api/client.ts` 한 곳을 거치고, 상태는 서버가 준 값을 그대로 보여 주며 프론트에서 다시 계산하지 않습니다. 백엔드가 없을 때는 08 JSON 예시로 만든 `features/<도메인>/mocks/`를 `api.ts`에서만 고릅니다(CONVENTIONS 7장 「Mock」).

| # | 규칙 | 놀이방에서 일어난 일 |
|---|---|---|
| 1 | 다른 도메인은 그 도메인의 `api` 패키지로만 부른다 | 13개 도메인 중 9개가 Service 직접 주입으로 얽힘 |
| 2 | 의존 방향은 한쪽으로만 (외래키 방향 = 코드 방향) | 서로 import하는 순환 → 어느 쪽도 혼자 못 고침 |
| 3 | 같은 규칙은 한 곳에 (상태는 cycle, 소속 확인은 getOwned, 상태 전이는 Entity) | 같은 규칙 사본 5~6곳, 이미 어긋나 있었음 |
| 4 | 여러 도메인을 읽는 화면은 `screen`에서 조립, 아무도 screen을 import 안 함 | 마이페이지 · 관리자 화면이 순환을 만듦 |
| 5 | 오류는 ErrorCode로 던지고 전역 처리기 한 곳에서 | Controller 38개 중 13개가 각자 처리 |
| 6 | 상태(미확인/여유/임박/도래)는 저장하지 않고 조회 때 계산 | 규칙을 바꿀 때 데이터 수정이 필요 없게 |
| 7 | DB 구조는 Flyway 버전 파일이 기준, 이미 공유된 버전 파일은 고치지 않고 새 번호로 | 테스트 172개가 스키마 차이로 실패 |

### 4.1 의존 방향

화살표 = import해도 되는 방향(외래키 방향과 같음). 그 밖의 방향은 ArchUnit이 빌드에서 막습니다.

```mermaid
flowchart TB
  subgraph screen["screen · 화면 조립 전용, 아무도 import하지 않음"]
    target["target · 재점검 대상 목록"]
    visit["visit · 방문 중 추가 점검 안내"]
  end
  subgraph domain["domain · 업무 도메인, 다른 도메인은 api로만"]
    reservation["reservation · 예약·캘린더·방문 완료"]
    maintenance["maintenance · 정비 기록"]
    account["account · staff·platform_admin"]
    customer["customer · 고객 + 차량"]
    item["item · 정비 항목·주기"]
    cycle["cycle · 상태 계산은 여기만"]
    shop["shop · 정비소"]
  end
  global["global · 보안 설정 · 로그인 정보 · 오류 처리 · 공통 응답 · Clock"]

  target --> customer & item & maintenance & reservation & cycle
  visit --> customer & item & maintenance & cycle
  reservation --> customer
  maintenance --> customer
  maintenance --> item
  account --> shop
  domain --> global
```

화살표가 없는 방향(예: customer가 maintenance를 부르기, reservation이 maintenance를 부르기)은 금지입니다. "방문 완료 → 정비 기록 등록"은 코드 호출이 아니라 프론트의 화면 이동입니다. `screen/booking`의 의존은 CONVENTIONS 3장 표를 봅니다.

### 4.2 바꾸거나 더할 때 건드리는 곳

이 구조가 맞는지는 "자주 생길 변경이 몇 곳을 건드리나"로 확인합니다. 표보다 많이 건드리게 되면 구조가 새고 있다는 신호이고, pr-check가 도메인 3개 이상을 건드린 PR에 경고를 띄웁니다. 전체 표는 CONVENTIONS 9장입니다.

| 변경 | 건드리는 곳 | 기존 코드 수정 |
|---|---|---|
| 정비 항목 주기값 변경 | 시드(`db/seed/`), 07 시드표 | 없음 |
| 임박 기준 변경 (1개월 → 2주) | cycle 상수 1개 + 테스트 기대값 | cycle만 |
| 상태 표시 문구 · 색 | 프론트 `StatusBadge` | 1파일 |
| API 응답에 필드 추가 | 그 도메인 dto + 08 + 프론트 types | 그 도메인만 |
| 예약 상세 패널에 항목 추가 | `screen/booking` + 필요한 `api` 메서드 + 08 + 프론트 패널 | booking만, 추가 위주 |
| P0-나머지 외부 정비 · 거절 입력 | maintenance 입력 화면 · 검증 (enum과 cycle 처리는 이미 있음) | maintenance만 |
| P1 월평균 주행거리 추정 | cycle + maintenance.api 메서드 추가 + screen/target | 3곳, 추가 위주 |
| P1 연락 결과 기록 | 새 domain/contact(새 마이그레이션) + screen/target 표시 한 줄 | 새 패키지 + 1줄 |
| P1 신규 · 재방문 집계 | 새 screen/stats | 새 패키지 |
| P1 정비소 개설 · 정지 | shop 내부 + shop.api + 보안 설정 1줄 | shop + 1줄 |
| P1 정비소별 항목 설정 화면 | item 내부 + 화면 1개 | item만 |

P1(MVP)을 더할 때도 대부분 "새 패키지를 만들고 기존 코드에는 한 줄"로 끝나도록 설계했습니다. P2는 기본은 착수하지 않고, M3 뒤 PM이 승인한 A·B 항목(chagok-docs#323, D-96)과 P2 확장 E1~E6(chagok-docs#335, D-101)만 진행합니다(범위·조건은 00 3.5).

## 20. L0~L3 작업 등급과 승인 기준

원본: `.claude/rules/ai-rules.md` 「작업 등급」(**확정**, chagok-docs#61) + 각 레포 `CLAUDE.md`. **등급은 파일 수·줄 수가 아니라 건드린 대상으로 정합니다.** 아래 대상 중 하나라도 건드리면 그 등급 이상이고, **애매하면 위 등급**, 규칙끼리 부딪히거나 보안 우회 위험이 보이면 L3로 올립니다. 팀원이 이름을 대고 요청한 스킬·에이전트는 등급과 관계없이 실행합니다.

### 20.1 대상별 등급

| 대상 | 등급 | 근거 |
|---|---|---|
| 오타·공백·주석·링크 (의미 변화 없음, `.claude/` 포함) | L0 | ai-rules |
| 화면 한 곳의 문구·배치, README·가이드, 국소적인 일반 코드, `.claude/` 설명 문구 | L1 | ai-rules |
| Controller · DTO | L2 | ai-rules |
| **ErrorCode** | **L2 (ai-rules) / L3 (backend `CLAUDE.md`) ❓** | 원본끼리 표기가 다름. "애매하면 위 등급" 원칙이 있음. 후속 정리 후보 |
| `api.ts` · `types.ts` · `mocks/` | L2 | ai-rules, frontend `CLAUDE.md` |
| `shared/api/client.ts` | L2 (인증·오류 처리는 L3) | frontend `CLAUDE.md` |
| `app`의 로그인 가드 | L3 | frontend `CLAUDE.md` |
| `cycle` | L2 | ai-rules |
| Entity · Service의 업무 규칙 | L2 | ai-rules |
| 기준 문서 00 · 04 · 07 · 08의 정책 | L2 | ai-rules |
| AI 스킬 호출 조건 · 작업 절차 (`.claude/rules·skills·agents`의 규칙) | L2 | ai-rules, docs `CLAUDE.md` |
| 인증 (`global/auth` · `SecurityConfig` · 토큰) | L3 | ai-rules, backend `CLAUDE.md` |
| 권한 (역할 · 403) | L3 | ai-rules |
| 개인정보 (연락처 표시 · 마스킹 · 로그 노출) | L3 | ai-rules |
| 정비소 격리 (`getOwned` · Repository의 `shopId` 조건 · X 시험) | L3 | ai-rules, backend `CLAUDE.md` |
| DB 마이그레이션 (`db/migration/`) | L3 | ai-rules |
| 시연 시드 (`db/seed/`) | L3 | ai-rules |
| CI · 보호 규칙 (`.github/workflows` · `scripts`) | L3 | ai-rules |
| **`.github/` 전체**(템플릿·CODEOWNERS 포함) | **L3 (backend·frontend `CLAUDE.md`) / ai-rules는 workflows만 ❓** | 원본끼리 범위가 다름. 후속 정리 후보 |
| `.claude/settings.json` (deny · ask · 훅) | L3 | ai-rules |

### 20.2 등급별로 하는 일

| | L0 | L1 | L2 | L3 |
|---|---|---|---|---|
| 대표 예 | 오타, 주석 | 화면 문구, README, 이 GUIDE | 고객 API·DTO, `types.ts`, cycle 규칙 | 로그인·SecurityConfig, 격리 조건, 마이그레이션, 시드, CI, settings.json |
| 계획 보고 | 한 줄로 알리고 진행 | 3~5줄 요약(범위·파일·테스트·위험) | 2단계 전체 형식(범위·파일·책임 배치·의존·재사용·DB·API·테스트·위험) | L2 + **위험·되돌리는 방법** |
| 사람 승인 | 없음(알림만) | **필요** | **필요** | **필요** |
| 스킬 | 없음 | 해당하면 `issue-coder`·`bug-fix` | `issue-coder`, 명세가 바뀌면 `spec-sync` | L2 + 시드면 `seed-data` |
| 필수 에이전트 | 없음 | 없음 | `pr-reviewer` **필수**, API·`types.ts`·`mocks/`면 `contract-checker` | L2와 같음 |
| 선택 에이전트 | 없음 | `pr-reviewer` | — | — |
| AI가 직접 돌리는 검증 | 바뀐 종류만(코드 주석이면 컴파일, 문서는 없음) | 바뀐 레포만: BE `./gradlew build`, FE `npm run lint && npm test && npm run build` (dbTest는 CI) | `build` + `dbTest`(DB 테스트에 닿으면) + 관련 T·R·X | L2 + 변경 대상의 고위험 검증(아래) |
| CI | 모든 PR에서 pr-check, backend-ci(build + dbTest), frontend-ci(lint·test·build·번들 예산 + e2e) — 등급과 무관 | 같음 | 같음 | 같음 |
| 담당 리뷰 | — | CODEOWNERS 자동 요청 | 남의 패키지 `api`·공용 파일이면 주인 리뷰 | + 마이그레이션·시드는 DB관리, settings.json·CI는 형상관리 |
| 결과 보고 | 한두 줄 | 변경 파일·검증 결과·남은 일 | 6단계 전부(변경·기능·테스트 결과·영향·남은 위험·문서 변경 필요·후속) | L2 + 위험·되돌리기 |

프론트 CI는 `npm test`도 돌립니다. 로컬에서 CI와 같은 순서로 보려면 `npm run lint && npm test && npm run build`. 번들 예산은 build 뒤 `npm run size`, 브라우저 E2E는 `npm run e2e`(Playwright 브라우저가 없으면 `npx playwright install chromium`, 또는 설치된 Chrome으로 `PW_CHANNEL=chrome npm run e2e`)로 따로 봅니다(D-105).

**L3 고위험 검증** (대상에 맞는 것만 고름)

| L3 대상 | 검증 |
|---|---|
| DB·Flyway·시드 | 빈 DB 새 설치 + 같은 DB 재실행(Flyway validate → up to date), 시드 실행기와 07 7.5 기대값, V(n) 정합성 테스트. 공용 DB는 쓰지 않음 |
| 인증 | 로그인·토큰 흐름, 401(토큰 없음·만료·위조), 403(역할), EndpointGuardTest |
| 권한 | 역할별 허용·거부(06 ↔ 08), 08 9장의 역할·인증 X |
| 개인정보 | 마스킹 위치(목록만, D-40), 상세는 전체 번호, 응답·로그·오류 메시지에 번호·토큰이 새지 않는지 |
| 정비소 격리 | A 토큰으로 B id → 404, 목록 섞임 없음 (08 9장의 격리 X 중 해당하는 것) |
| CI·보호 규칙·settings | 규칙이 약해지지 않았는지(deny·ask·pr-check), 우회 경로, 워크플로 실행 결과 |

(ai-rules 원문의 L3 검증 표에는 "X9·X10 계열", "X1~X8, 해당 X"처럼 옛 번호가 남아 있습니다. 08 9장이 원본이므로 번호는 08에서 확인합니다 — 후속 정리 후보.)

### 20.3 작업 흐름 — 분석 → 계획 보고 → 승인 → 구현 → 검증 → 결과 보고 → PR 준비 → 사람의 확인·머지

| 단계 | 하는 일 (ai-rules 「작업 절차」, D-48) |
|---|---|
| 1. 분석 | 이슈, 03·04·05·06·07·08·09, 기존 코드 구조·테스트 확인. 등급 판정 |
| 2. 계획 보고 | 등급에 맞는 형식으로. **코드는 아직 쓰지 않음** |
| 3. 개발자 승인 | 사람이 "진행"이라고 할 때까지 구현하지 않음. 승인 없이 범위를 넓히지 않음 (L0만 예외) |
| 4. 구현 | 승인된 범위만. 테스트를 함께. 관련 없는 리팩터링·임시방편 금지 |
| 5. 검증 | 등급별 검증. **실행하지 못한 검증은 이유와 함께 "미검증"** |
| 6. 결과 보고 | 등급별 형식. 결과 없이 "완료·통과·검증됨"이라고 쓰지 않음 |
| 7. PR 준비 | contract-checker(조건) → pr-reviewer(L2·L3) 결과를 사람에게 보여 줌 → PR 본문 초안 |
| 8. 사람의 확인·머지 | 커밋·push·PR 생성은 사람이 확인한 뒤. CI ✅ + 팀원 확인 + `done-verified` → 사람이 머지 |

## 21. 실제 이슈 착수부터 머지까지

1. **배정 확인**: GitHub에서 본인에게 배정된 이슈, 완료 정의, 테스트 ID를 확인합니다(그 영역을 먼저 구현한 사람은 [STARTER 01](../etc/STARTER/01_P0_핵심기능_담당배정.md) 2·3장 — 정책이 아니라 물어볼 사람 안내).
2. **선행·짝 이슈 확인**: 이슈 「선행 이슈」·「짝 이슈」 칸, 12 4장 선행.
3. **최신 develop·로컬 변경 확인**: 13장 명령.
4. **작업 브랜치 생성** (그 코드 레포에서):
   ```bash
   git switch develop && git pull --ff-only origin develop
   git switch -c feature/#<그 레포 이슈번호>-<영문-소문자-이름>
   ```
5. **스킬로 분석**: `chagok-issue-coder`(버그는 `chagok-bug-fix`)에 이슈 번호를 줍니다.
6. **등급 판정**: AI가 L0~L3를 제안 → 20장 표로 내가 확인.
7. **구현 계획 보고**를 받습니다.
8. **사람이 승인**합니다("진행"). 범위가 다르면 고쳐서 다시 받습니다.
9. **승인된 범위만 구현**.
10. **자체 검증**: BE `./gradlew build`(+ DB에 닿으면 빈 테스트 DB로 `dbTest`), FE `npm run lint && npm test && npm run build`. 결과(명령·통과·실패·SKIPPED)와 커밋 SHA를 기록. 실패하면 원인을 본 뒤 관련 범위만 고쳐 그 범위만 다시 돌립니다(`ai-rules.md` 「검증 재사용」).
11. **contract-checker**: diff에 Controller·DTO·ErrorCode·`api.ts`·`types.ts`·`mocks/`가 있으면.
12. **pr-reviewer**: L2·L3는 필수, L1은 선택. 10단계 실행 기록을 넘겨 에이전트가 빌드·테스트를 다시 돌리지 않게 합니다.
13. **문서 변경 필요 여부**: 07·08·09가 바뀌어야 하면 chagok-docs `결정` 이슈 → 문서 PR 먼저(10장).
14. **결과 보고**를 받고 미검증 항목을 확인합니다.
15. **사람이 확인한 뒤** 커밋 → push → PR(base `develop`, 제목 `[#번호] …`, 본문 첫 줄 `Closes #번호` 또는 일부 완료면 `Refs #번호`, 「문서 PR」, 「AI 사용」).
16. **CI ✅와 팀원 리뷰**: 확인하는 팀원이 다른 코드 레포 develop과 함께 띄워 실행.
17. **완료 정의 확인 → `done-verified`** (확인한 팀원, 작성자가 아닌 사람 권장).
18. **사람이 Squash merge** → `issue-close`가 이슈를 닫음.
19. **AI 사용 기록·인수인계**: PR 본문 「AI 사용」 한 줄(25장), 남은 일은 이슈 댓글로.

## 22. 검증과 완료 판정

| 표기 | 뜻 |
|---|---|
| 구현 완료 (미검증) | 코드는 썼지만 빌드·테스트 실행 근거가 없음. **완료가 아님** |
| 검증 완료 | 실행 근거(로컬 명령 결과 기록 또는 CI 실행)가 있음 |
| PASS | 실제로 실행해 통과함 |
| FAIL | 실행했고 실패함. 머지하지 않음 |
| SKIPPED | 검사 대상이 없어 건너뜀(예: ArchitectureTest 19개 중 18개). **통과로 세지 않음** |
| 미실행 | 돌리지 않음 |
| 미검증 | 확인할 근거가 없음. 반드시 이유를 함께 적음 |
| 재사용 | 같은 커밋·환경·범위의 앞선 실행(PR·CI·실행 기록)을 근거로 씀. 근거 링크를 적음. 그사이 관련 코드·계약·환경이 바뀌었으면 쓰지 않음(CONTRIBUTING 5장 「검증 재사용」) |
| 조건부 (CONDITIONAL) | 막는 항목은 없지만 사람 판단·후속 조건이 남음. 남은 조건을 적음 |
| 머지 가능 | CI ✅ + 팀원 확인(직접 실행) + 완료 정의 + `done-verified`. **AI·에이전트 판정만으로는 머지 가능이 아님** |

**완료의 정의** (00 7장, **확정**): ① 요구사항·정책 ② API 계약(08) ③ 정상·오류·경계 ④ 권한·격리 ⑤ 테스트(T·R·X·ArchitectureTest, CI 통과) ⑥ 회귀 ⑦ BE·FE develop 연결 실행을 다른 팀원이 빈 DB에서 확인 ⑧ 문서 ⑨ 담당자 확인 — **모두** 채워야 완료입니다.

- 08 9장의 X 테스트가 실패하면 머지 금지입니다(CONTRIBUTING 7장).
- 테스트를 통과시키려고 검증 코드·보안 규칙(SecurityConfig)·아키텍처 규칙(ArchitectureTest)을 지우거나 약하게 바꾸지 않습니다(CONVENTIONS 12장). ArchitectureTest가 실패하면 테스트가 아니라 코드를 고칩니다.
