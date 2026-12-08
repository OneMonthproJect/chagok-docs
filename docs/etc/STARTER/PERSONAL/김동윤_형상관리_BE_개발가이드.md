# 김동윤 — 형상관리 · BE 개발가이드

> 기준: 2026-12-08, 세 레포 이슈 Assignee·develop 코드, CONTRIBUTING 11장. 공통 내용은 [03 환경](../03_공통_클론_개발환경.md)·[04 Claude](../04_Claude_스킬_에이전트_사용안내.md)·[05 협업](../05_공통_협업_개발절차.md)·[08 파일 소유](../08_구현_파일_소유_충돌방지.md)를 본다. 지금 단계는 [00](../00_현재_개발현황.md).
> 착수 때(2026-11-24)의 추천 담당·첫 개발 순서·P0 착수 체크리스트는 [착수 기록 요약](../../../records/STARTER_착수기록_요약.md)과 Git 이력에 있다.

## 1. 내 역할과 책임

| 구분 | 내용 |
|---|---|
| 운영 역할 (확정 D-14) | **주 형상관리자** — 이슈 생성·라벨·마일스톤, PR 검토·develop 머지, 릴리스·`main` 머지·태그, CI·`FEATURE_FREEZE`, `.github/`·`.claude/`·`scripts/`·CONTRIBUTING·CONVENTIONS 주인(세 레포 CODEOWNERS `/.github/` `@dyk816`) |
| 지금 상태 | **부재 — 대행 중**(2026-11-30~, 대행자 `eunjung01230`, chagok-docs#267 PM 합의). 대행 기간의 형상관리 업무는 대행자가 하고, 대행자의 작업은 PM이 승인한다(CONTRIBUTING 11장, D-93) |
| 개발한 영역 | BE `domain/cycle`(F-CYC), `domain/account`(로그인·내 계정·담당 정비사 후보), 계정 상태 확인 필터·정비소 개설·정지·재발급·비밀번호·약관(F-ADM·F-AUTH P1), `screen/visit` 항목 상태, P2-A2 문자 템플릿 BE / FE S-06 차량 추가, S-04 재점검 대상, P2-A2 템플릿 화면 |
| 함께 일하는 사람 | 김예린(PM, 형상관리 몫 승인), 최은정(대행 형상관리·도메인), 이영주·이재성(DB관리 — 마이그레이션·시드 리뷰) |

## 2. 내가 만든 것 (닫힌 이슈 기준)

| 레포 | 이슈 | 내용 | 코드 위치 |
|---|---|---|---|
| backend | #19·#41·#140 | 항목 상태 계산(T1~T15), 거절·점검 표시, 주기 P1 | `domain/cycle` |
| backend | #20·#44 | 로그인·관리자 로그인·내 계정(01~03), 담당 정비사 후보(36) | `domain/account` |
| backend | #25 | 항목 상태·저장 전 미리보기(10) | `screen/visit` |
| backend | #151 | 계정 상태 확인 필터·정비소 개설·정지·재발급·비밀번호 변경·약관 | `global/auth`, `domain/account`·`shop`, `screen/admin` |
| backend | #207 | P2-A2 문자 템플릿 | `domain/contact` |
| frontend | #21 · #27 · #196 | S-06 차량 추가 · S-04 재점검 대상 · P2-A2 템플릿 | `features/customer` · `features/target` · `features/contact` |

열린 일: 내 Assignee 이슈는 모두 닫혔다(chagok-backend#235는 1단계 완료, 나머지는 후속 D-108·chagok-docs#397, #336 닫힘). 지금 남은 것은 아래 3장의 형상관리 인계(chagok-docs#410, FOLLOWUP FU-17). 상세 목록은 [01](../01_P0_핵심기능_담당배정.md) 2·3장.

## 3. 복귀하면 먼저 할 일

1. 대표 이슈 chagok-docs#267의 **대행자 인계 메모**를 읽는다(대행 기간의 결정·리뷰·승인·머지·설정 변경과 링크).
2. 대행자가 올린 **종료 PR**(CONTRIBUTING 11장 「현재 상태」를 「대행 없음」으로, CODEOWNERS에서 대행자 빼기)을 검토한다. 이 PR은 대행자가 작성했으므로 승인자는 PM 또는 나(독립 검토 표).
3. 세 레포 `main` 보호의 push 허용에서 대행자를 뺀다. 필수 리뷰 보호는 그대로 두고 기존 admin 권한은 건드리지 않는다. 정상 승인된 대행 기간의 작업은 다시 승인하지 않는다.
4. 지금 단계를 확인한다: [00](../00_현재_개발현황.md) 1·2·3장(M4 동결 상태, 열린 릴리스 PR chagok-docs#369·chagok-backend#128·chagok-frontend#163, M3 태그 `v0.8-m3-mvp` 누락 — 판정이 커밋을 지정하지 않아 PM 확인 대기).

## 4. 형상관리 업무 (복귀 뒤, 대행 중이면 대행자)

- **PR**: 모든 PR이 CI ✅일 때만 머지되는지 본다(GitHub가 막지 않음). ❌인데 머지됐으면 `git revert` 또는 고치는 PR을 바로 요청한다. 승인 1명 설정은 누가 승인했는지 보지 않으므로 머지 전에 승인자가 독립 검토 표의 사람인지 확인한다.
- **동결**: M4 동결 뒤 `FEATURE_FREEZE=true`(Organization 변수). `feature/` PR이 머지되지 않게 본다. 규칙은 `fix/`·`docs/`만.
- **릴리스**: `chagok-release-check`로 세 레포 점검 보고서 → docs → backend → frontend 순서로 develop → main 릴리스 PR(Merge commit, 본문 `Refs #`만, 닫는 키워드 금지) → 코드 레포는 `release` 라벨로 CodeRabbit 자동 리뷰 1회, 지적 분류·답글 → 세 레포 `main`을 함께 받아 빈 DB에서 시나리오 A·B·격리 시연 → 세 레포 같은 태그 → Generate release notes. 남은 태그: `v0.9-m4-freeze`, `v1.0-m5-demo`(00 8장).
- **M3 태그**: `v0.8-m3-mvp`가 없다. 과거 마일스톤 태그를 최신 커밋에 만들지 않는다. PM이 판정 시점 커밋을 확인한 뒤 annotated 태그를 만들고 메시지에 판정 댓글(chagok-docs#315 issuecomment-7341473645)을 단다.
- **AI 설정 배포**: 팀원 사본은 docs `origin/main` 기준이다. `.claude/`가 바뀐 docs 릴리스를 머지하면 적용 커밋(`origin/main` SHA)과 함께 「`bash chagok-docs/scripts/update-workspace.sh` → 새 세션」을 공지하고, 스킬 본문이 바뀌었으면 claude.ai `.skill`을 재배포한다(GUIDE 01 28.1). 회신은 28.3 양식. 문제가 생기면 이전 승인 커밋을 공지하고 팀원은 `--ref <커밋>`.
- **검증 근거·사후 리뷰**: 자기 검증으로 머지된 L2 PR과 리뷰 없이 머지된 L3 경로 PR은 사후 리뷰 대상이다. 완료는 GitHub 리뷰 또는 「사후 리뷰: 결과 …」 댓글(CONTRIBUTING 5장, D-66).
- **브랜치 정리**: 마일스톤 점검 때 「정리 검토 가능」 원격 브랜치만 승인한다(D-66 ①). `chagok-branch-audit` 스킬은 미구현 — 조회는 GUIDE 04 24.6 읽기 전용 명령.
- **`settings.json`**: deny·ask 보강 검토 이슈(chagok-docs#145·#177·#178)는 L3, 형상관리 몫.

## 5. 구현 정책·주의 (내 영역)

- **cycle**: 서버가 상태의 단일 원본. 기준 기록 = 교체·외부 중 가장 늦은 것(점검·거절 제외). 도래 = 오늘 ≥ 다음 정비일 또는 km ≥ 기준 + 주기(경계 포함), 임박 = 오늘 + 1개월 ≥ 다음 정비일, `plusMonths` 말일 처리. 날짜는 인자로 받는다(Clock 직접 사용 금지). 미확인(기록 없음)은 대상이 아니다. 상태를 칼럼으로 저장하지 않는다. 바꾸면 도메인관리 리뷰.
- **account**: 로그인 실패는 `LOGIN_FAILED` 하나(아이디 없음·비밀번호 틀림 구분 안 함). ADMIN 토큰에는 shopId가 없다. 응답·로그에 비밀번호·토큰 금지. 계정 상태 확인(정지·비활성)은 필터가 한 곳에서 한다. 인증·`SecurityConfig`는 L3.
- **visit**: 기록을 남기지 않는다(미리보기). mileage가 없으면 날짜 기준만, 둘 다 해당하면 `dueReason`=DATE.
- 격리: 다른 정비소 id → 404. shopId는 토큰에서만.
- FE: 상태 배지는 서버 값 그대로. 400은 칸 아래에 보이고 입력을 지우지 않으며 저장 버튼은 요청 중 비활성. feature끼리 import 금지(`pages`에서 조립).

## 6. 테스트·검증

| 영역 | 테스트 | 명령 |
|---|---|---|
| cycle | T1~T15 단위, 말일·경계 km | `./gradlew build` |
| account | 로그인 성공·실패, 401(없음·만료·위조), X9·X10·X18, 계정 상태 403 | `build` + 빈 DB `dbTest` |
| visit | X6, mileage 없음 | `dbTest` |
| FE | 400 표시·입력 보존·중복 제출 방지, S-04 흐름(대상 → 예약 → 「예약 있음」) | `npm run lint && npm test && npm run build` (+ e2e) |

실행하지 못한 검증은 PR에 「미검증 + 이유」로 적는다. CI ✅·AI 보고만으로 완료라고 쓰지 않는다(00 7장).

## 7. AI 사용

- 공통 순서는 [04](../04_Claude_스킬_에이전트_사용안내.md). 형상관리자는 `chagok-pr-review`/`chagok-pr-reviewer`, 마일스톤 때 `chagok-release-check`를 주로 쓴다. 결과는 제안이고 승인·머지는 사람이 한다.
- RTK(선택): 릴리스 점검 때 긴 `git log`·`git diff` 요약에만 `rtk git log …`. 상태를 바꾸는 명령(`git push`·`gh pr merge` 등)에는 붙이지 않는다 — 붙이면 `settings.json` 확인(ask)을 우회하게 된다.

```text
chagok-docs의 .claude/ 변경이 main에 릴리스됐어(릴리스 PR #<번호>). 팀 공지문과 적용 확인 회신 양식, .skill 재배포가 필요한지 만들어줘. 게시는 하지 마.
```
```text
develop PR #<번호>를 사후 리뷰하려고 해. PR 본문의 실행·재사용 근거와 CI를 먼저 보고, 다시 돌려야 하는 범위만 골라 줘. 빌드는 아직 돌리지 마.
```
```text
chagok-release-check로 세 레포 develop → main 릴리스 점검 보고서를 만들어 줘. 머지·태그는 하지 마.
```

## 8. 체크리스트 (복귀·인계 때)

- [ ] chagok-docs#267 인계 메모 확인, 종료 PR 검토, `main` push 허용·CODEOWNERS 정리
- [ ] `bash chagok-docs/scripts/update-workspace.sh --check`로 세 레포·AI 설정 최신 확인
- [ ] 열린 릴리스 PR(docs#369·backend#128·frontend#163)과 M3 태그 처리 방향을 PM과 확인
- [ ] 동결 상태(`FEATURE_FREEZE`)와 열린 `feature/` PR 확인
- [ ] chagok-docs#410 인계 요약(develop SHA·CI·릴리스 PR)과 FOLLOWUP FU-17(RC 확정·CodeRabbit·D6·SHA 고정·chagok-backend#316 독립 리뷰) 확인
