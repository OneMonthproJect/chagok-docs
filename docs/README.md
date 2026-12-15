# 차곡 문서 지도

> 차곡의 문서가 어디에 있고, 각 문서가 무엇을 맡는지 정리한 지도다. 사람과 AI가 문서를 찾을 때 여기서 시작한다.
> 문서끼리 내용이 다르면 `.claude/rules/source-of-truth.md`의 판단 순서를 따른다. 결정 기록(00 10장) → 기준 문서(00·04·07·08) → 나머지 순이다.

## 1. 공식 기획·설계 문서 (00~13)

**00~13과 그 하위 상세 명세가 차곡의 공식 기획·설계 문서다.**

| 번호 | 문서 | 맡는 것 | 원본인 식별자 |
|---|---|---|---|
| 00 | [PRD · 개발 범위 확정서](00_PRD_개발범위확정서_확장기능_제외범위.md) | 서비스 범위, 단계(P0·P1·P1-보완·P2 승인분), 제외 범위, 완료 정의, 마일스톤, **결정 기록(10장)** | 결정 D-xx |
| 01 | [문제 정의](01_problem_문제정의_브레인스토밍.md) | 왜 만드는가 — 문제, 가설, 판단 원칙 | — |
| 02 | [사용자 흐름 · 상태 전이](02_workflow_사용자흐름_상태전이.md) | 업무 흐름, 예약·고객·차량 상태 전이 | — |
| 03 | [요구사항](03_requirements_요구사항.md) | 역할별 기능·비기능 요구사항 | — |
| 04 | [기능 명세서](04_features_기능명세서.md) | 기능별 규칙과 예외, 테스트 기대값 | 기능 F-xx, 테스트 T·R·H·K·L·N-xx |
| 05 | [서비스 정책 명세서](05_policy_서비스정책명세서.md) | 서비스 정책 원문(보관·익명화·동의·감사 등) | 정책 POL-xx |
| 06 | [역할별 권한 명세서](06_permission_역할별권한명세서.md) | 기능 × 역할 권한, 데이터 범위, 거부 응답, 지키는 방법 | — |
| 07 | [ERD · DB 설계서](07_data_ERD_DB설계서.md) | 테이블·칼럼·제약, 정비소 격리, 마이그레이션 이력, 시드 | 테이블명, 마이그레이션 V-n |
| 08 | [API 명세서](08_api_API명세서.md) + [`08_api/`](08_api/) 하위 8개(08-01 인증·계정·정비소관리 ~ 08-08 사업장정보·운영시간) | 본문: 공통 규칙, 오류 코드, 값 목록, API 목록, 격리·인증 테스트 / 하위: API별 요청·응답·JSON 예시 | API 번호, 오류 코드, 격리 테스트 X-xx |
| 09 | [화면 명세서](09_screens_화면명세서.md) | 화면·모달 명세, 공통 상태, 이동 경로 | 화면 S-xx, 모달 M-xx |
| 10 | [요구사항·DB·API 연결표](10_trace_요구사항_DB_API_연결.md) | 기능 → API → 테이블 추적 | — |
| 11 | [기술 스택 · 아키텍처](11_architecture_기술스택_아키텍처.md) | 스택·구조·선택 이유, 운영 배포 전 필수 조건 | — |
| 12 | [작업 분배 · 의존성](12_backlog_작업분배_의존성.md) | 이슈 단위 작업·담당·완료 기준 | — |
| 13 | [기획 변경 이력](13_changelog_기획변경이력.md) | 날짜별 기획 변경 기록과 근거 | — |

기준 문서 00·04·07·08을 바꾸는 PR은 13에 한 줄을 남긴다(PR 템플릿, `pr-check`).

## 2. 실무 안내

| 위치 | 문서 | 언제 읽나 |
|---|---|---|
| 레포 최상위 | [`CONTRIBUTING.md`](../CONTRIBUTING.md) | 브랜치·이슈·커밋·PR·리뷰·릴리스·형상관리 규칙 (세 레포 공통 원본) |
| 레포 최상위 | [`CONVENTIONS.md`](../CONVENTIONS.md) | 백엔드·프론트 코드 구조 규칙 |
| `guide/` | [GUIDE 레포 구조 · 협업 규칙 · AI 스킬 안내](guide/GUIDE_레포구조_협업규칙_AI스킬안내.md) | 처음 합류했을 때, 규칙의 이유와 사용법을 알고 싶을 때 |
| `guide/` | [GUIDE 06 운영 백업·복원·롤백](guide/GUIDE_06_운영_백업복원_롤백.md) | 배포·업그레이드 전 백업, 문제가 생겨 되돌릴 때(운영 배포 전 필수, B2-5) |
| `etc/STARTER/` | [STARTER](etc/STARTER/) 00~08, `PERSONAL/` 팀원별 안내 | 새 PC·새 세션에서 바로 시작할 때. 00~02·07·08은 착수 당시 기록을 포함한다 |

## 3. 기록 (보존 자료)

작성 시점의 내용을 그대로 보존한다. 현재 범위·정책은 1장의 공식 문서가 맞다.

| 폴더 | 문서 | 성격 |
|---|---|---|
| `planning/` | [기획안 v15](planning/PLAN_차곡_기획안_v15.md) · [상세 기획안 v15](planning/PLAN_차곡_상세_기획안_v15.md) | 2026-11-24 기획 원본(발표·근거) |
| `planning/` | [유사서비스 20개](planning/RESEARCH_유사서비스_20개_2026-11-23.md) · [유사서비스 상세 비교·사용자 후기](planning/RESEARCH_유사서비스_사용자후기.md) | 조사 원문 |
| `quality/` | [테스트 명세서](quality/TEST_테스트명세서.md) | 테스트 실행 방법, ID별 실행 현황, 통합검증 기록 (ID·기대값 원본은 04·08) |
| `quality/` | [CI 기준 보고서 2026-11-22](quality/CI_BASELINE_2026-11-22.md) · [통합 품질·보안 점검](quality/CHECK_통합품질보안체크리스트_2026-11-28.md) · [설계·유지보수 품질 점검](quality/CHECK_설계유지보수품질체크리스트_2026-11-29.md) · [개선 결과](quality/CHECK_설계유지보수품질_개선결과_2026-11-29.md) | 날짜가 박힌 점검 보고 |
| `quality/` | [폴더 안내·개선가이드 자료 정리](quality/README.md) · [M4 최종 통합검증 결과 2026-12-08](quality/FINAL_최종통합검증_결과_2026-12-08.md) | 1~3회차·수정 PR·보안·품질 도구·성능 요약·남은 위험, 로컬 증적을 Git의 어디에 반영했는지 (성능 상세는 코드 레포 `docs/performance/`) |
| `legal/` | [서비스 이용약관 초안](legal/TERMS_서비스이용약관_초안.md) · [개인정보 처리방침 초안](legal/PRIVACY_개인정보처리방침_초안.md) | 시연 범위 초안(운영 배포 전 확정, 담당 PM) |
| `records/` | [AI 활용 기록](records/AI_USAGE_AI활용기록.md) · [CodeRabbit 리뷰 기록](records/DEV_REVIEW_CodeRabbit.md) · [트러블슈팅 기록](records/DEV_REVIEW_트러블슈팅.md) · [후속 개발 항목](records/FOLLOWUP_후속개발항목.md) · [STARTER 착수 기록 요약](records/STARTER_착수기록_요약.md) | 개발 중 계속 쌓는 기록 |
| `records/` | [회고 — 놀이방과 차곡의 시작과 진행](records/RETRO_놀이방_차곡_시작과진행_회고.md) · [프로젝트 킥오프 체크리스트](records/CHECKLIST_프로젝트_킥오프.md) | 2026-12-15 회고와, 다음 프로젝트 시작용 체크리스트(규칙 아님) |

## 4. 이럴 땐 이 문서

| 알고 싶은 것 | 먼저 볼 곳 | 이어서 |
|---|---|---|
| 이 기능을 만들기로 했나, 어느 단계인가 | 00 3장·10장 | 13 |
| 기능의 규칙·예외 | 04 해당 F-xx | 05 POL-xx |
| 누가 할 수 있나 | 06 2장 | 08 해당 API의 권한 |
| API 요청·응답·오류 | 08 1장 목록 → 해당 절 | 08 0장 공통 |
| 테이블·칼럼·마이그레이션 | 07 3장·6장 | 10 |
| 화면 구성·문구 | 09 해당 S-xx | 프론트 `design/` |
| 왜 이렇게 정했나 | 00 10장 결정 | 13 해당 날짜 줄, 연결 이슈 |
| 브랜치·PR·리뷰·릴리스 | CONTRIBUTING | GUIDE |
| 코드 구조·패키지 경계 | CONVENTIONS | 11 |
| 테스트를 어떻게 돌리나 | quality/TEST 1장 | 각 코드 레포 README |
| AI 스킬·에이전트 사용법 | GUIDE 17~19장 | STARTER 04 |
| 오류를 겪었을 때 | records/DEV_REVIEW_트러블슈팅 | GUIDE |
| 운영 배포 전에 할 일 | 11 5장 | 00 D-87·D-97·D-106 |

## 5. 경로 변경 기록

옛 경로를 가리키는 이슈·PR을 따라갈 때 쓴다.

| 날짜 | 옛 경로 | 새 경로 |
|---|---|---|
| 2026-12-08 | `docs/etc/GUIDE_레포구조_협업규칙_AI스킬안내.md` | `docs/guide/GUIDE_레포구조_협업규칙_AI스킬안내.md` |
| 2026-12-08 | `docs/etc/TEST_테스트명세서.md` | `docs/quality/TEST_테스트명세서.md` |
| 2026-12-08 | `docs/etc/CI_BASELINE_2026-11-22.md` | `docs/quality/CI_BASELINE_2026-11-22.md` |
| 2026-12-08 | `docs/etc/CHECK_통합품질보안체크리스트_2026-11-28.md` | `docs/quality/CHECK_통합품질보안체크리스트_2026-11-28.md` |
| 2026-12-08 | `docs/etc/CHECK_설계유지보수품질체크리스트_2026-11-29.md` | `docs/quality/CHECK_설계유지보수품질체크리스트_2026-11-29.md` |
| 2026-12-08 | `docs/etc/CHECK_설계유지보수품질_개선결과_2026-11-29.md` | `docs/quality/CHECK_설계유지보수품질_개선결과_2026-11-29.md` |
| 2026-12-08 | `docs/etc/PLAN_차곡_기획안_v15.md` | `docs/planning/PLAN_차곡_기획안_v15.md` |
| 2026-12-08 | `docs/etc/PLAN_차곡_상세_기획안_v15.md` | `docs/planning/PLAN_차곡_상세_기획안_v15.md` |
| 2026-12-08 | `docs/etc/RESEARCH_유사서비스_20개_2026-11-23.md` | `docs/planning/RESEARCH_유사서비스_20개_2026-11-23.md` |
| 2026-12-08 | `docs/etc/RESEARCH_유사서비스_사용자후기.md` | `docs/planning/RESEARCH_유사서비스_사용자후기.md` |
| 2026-12-08 | `docs/etc/TERMS_서비스이용약관_초안.md` | `docs/legal/TERMS_서비스이용약관_초안.md` |
| 2026-12-08 | `docs/etc/PRIVACY_개인정보처리방침_초안.md` | `docs/legal/PRIVACY_개인정보처리방침_초안.md` |
| 2026-12-08 | `docs/etc/AI_USAGE_AI활용기록.md` | `docs/records/AI_USAGE_AI활용기록.md` |
| 2026-12-08 | `docs/etc/DEV_REVIEW_CodeRabbit.md` | `docs/records/DEV_REVIEW_CodeRabbit.md` |
| 2026-12-08 | `docs/etc/DEV_REVIEW_트러블슈팅.md` | `docs/records/DEV_REVIEW_트러블슈팅.md` |

`docs/etc/STARTER/`는 경로를 바꾸지 않았다.
