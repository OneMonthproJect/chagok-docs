# 차곡 안내 — FAQ와 문제 해결

> [GUIDE 레포 구조 · 협업 규칙 · AI 스킬 안내](GUIDE_레포구조_협업규칙_AI스킬안내.md)의 주제별 안내다. **장 번호(29장)는 GUIDE 원래 번호 그대로**라 다른 문서의 「GUIDE n장」 참조가 그대로 통한다.
> 언제 읽나: 설치·동기화·CI·Git에서 막혔을 때.
> 이 안내와 원본(`CONTRIBUTING.md`·`CONVENTIONS.md`·`.claude/rules/ai-rules.md`·각 `SKILL.md`·에이전트 파일)이 다르면 원본이 기준이다(GUIDE 0장). 상태 표기(확정·결정 대기·미구현·미검증·💡·❓)도 GUIDE 0장과 같다.

---

## 29. FAQ와 문제 해결

**Q. Claude Code를 따로 설치해야 하나요?**
네. `setup-workspace.sh`·`sync-claude.sh`는 레포 clone과 설정 복사만 하고 Claude Code 프로그램은 설치하지 않습니다. 공식 안내대로 설치하고 `claude --version`으로 확인합니다(11장).

**Q. Claude 계정 인증은 어떻게 확인하나요?**
코드 레포 루트에서 `claude`를 실행합니다. 로그인이 안 돼 있으면 첫 실행 때 로그인 안내가 나옵니다. 계정 사용 가능 여부(요금제·조직 권한)는 각자 확인합니다.

**Q. GitHub 인증과 Claude 인증은 같은 것인가요?**
아닙니다. GitHub(`gh auth login`, Git 자격 증명)은 레포 접근, Claude는 AI 사용입니다. 따로 합니다.

**Q. 스킬·에이전트를 쓰는 데 비용이나 계정 준비가 필요한가요?**
스크립트는 무료이지만 Claude Code·claude.ai를 쓰려면 사용 가능한 Claude 계정이 필요합니다. GitHub 권한도 별도입니다.

**Q. 최초 클론은 어느 폴더에서 실행하나요?**
작업 폴더를 만들 상위 폴더에서 Git Bash로 12장 명령을 실행합니다. 결과적으로 `chagok/` 안에 세 레포가 나란히 생깁니다.

**Q. 이미 클론했다면 다시 클론해야 하나요?**
아니요. 13장 한 명령(`update-workspace.sh`)만 합니다. 빠진 레포가 있으면 `setup-workspace.sh`를 다시 실행해도 됩니다(없는 레포만 clone, 다만 세 레포를 develop으로 전환하므로 먼저 `update-workspace.sh --check`로 미커밋 변경을 확인).

**Q. 어느 레포에서 Claude를 실행하나요?**
작업할 코드 레포 루트입니다(`cd chagok-backend && claude`). 문서·결정·스킬 원본 작업은 `chagok-docs`에서. 작업 폴더(`chagok/`)는 레포가 아니라 설정이 적용되지 않습니다.

**Q. 스킬은 따로 설치해야 하나요? ZIP이 필요한가요?**
차곡 스킬 8개는 설치·ZIP이 필요 없습니다. `setup-workspace.sh`(처음) 또는 `update-workspace.sh`(이후)로 복사됩니다. `.skill` 파일은 **claude.ai에서 쓸 때만** 필요합니다(16장). 외부 스킬(Ponytail 등)은 선택이고 11.1의 `ai-tools.sh`로 설치합니다.

**Q. 스킬이 목록에 보이지 않으면?**
① 코드 레포 루트에서 실행했는지 ② `ls .claude/skills`가 비어 있지 않은지(비면 동기화) ③ 15장 확인 명령 ④ 작업 공간 신뢰 확인을 수락했는지 ⑤ Claude Code를 다시 시작. 그래도 안 되면 결과를 형상관리자에게 보냅니다.

**Q. 에이전트는 어떻게 호출하나요?**
대화창에 "chagok-pr-reviewer 에이전트로 이 브랜치 점검해줘"처럼 이름을 적습니다(19.3). 파일을 직접 열 필요는 없습니다. `/agents`로 목록을 볼 수 있습니다. 안 되면 `.claude/agents` 동기화 상태부터 확인합니다.

**Q. 자동 호출과 명시적 호출은 무엇이 다른가요?**
자동은 요청이 스킬·에이전트 설명과 맞아 Claude가 스스로 고르는 것, 명시적은 이름을 적어 지정하는 것입니다. 꼭 써야 하는 경우(L2·L3의 pr-reviewer 등)는 명시적으로 부르고, 결과에서 실제로 돌았는지 확인합니다.

**Q. 스킬과 에이전트는 반드시 함께 써야 하나요?**
아닙니다(17장). 구현·버그는 스킬, 리뷰·계약 점검은 조건에 맞을 때 에이전트입니다.

**Q. 작업 등급은 어떻게 판정하나요?**
건드리는 대상으로 판정합니다(20.1 표). 여러 대상이면 가장 높은 등급, 애매하면 위 등급입니다.

**Q. 어떤 경우 사람의 승인이 필요한가요?**
L1~L3는 구현 전 계획 승인이 필요합니다. L0만 한 줄 알리고 진행합니다. 커밋·push·PR·머지·이슈 생성은 등급과 관계없이 사람이 확인합니다.

**Q. 코드 레포의 스킬을 직접 수정해도 되나요?**
안 됩니다. 복사본이라 다음 동기화 때 덮어써지고, AI의 Edit도 막혀 있습니다. `chagok-docs/.claude/`에서 PR로 고칩니다(28.1).

**Q. 스킬 최신 버전은 어떻게 확인하나요? `.synced-from`은 무엇인가요?**
`.synced-from`은 마지막으로 정상 동기화한 docs 커밋·기준·내용 해시 기록입니다. 최신 여부는 15장 `--check`의 `최신`으로 판단합니다.

**Q. 동기화에 실패하면? / 복구는?**
| 증상 | 해결 |
|---|---|
| `건너뜀: … (판별: '…' — origin이 chagok-backend·chagok-frontend인 레포 최상위·worktree에서만 복사합니다)` | ① `git -C <폴더> remote get-url origin`으로 origin 레포 이름 확인 — 폴더 이름이 `chagok-*`인데 origin이 다르면(fork·미러) 실패(rc=1)로 세고 안내가 한 줄 더 나옴. 차곡 레포 주소로 바꾸려면 `git -C <폴더> remote set-url origin <주소>` ② 레포 최상위(하위 폴더·`.git` 안이 아님)에서 실행했는지 ③ 판별이 「Git이 읽지 못함」이면 `git config --global --add safe.directory <폴더>`(다른 사용자 소유 폴더) |
| `중단: chagok-docs에서 '…'를 찾지 못했습니다` | `git -C chagok-docs fetch origin` 뒤 다시 실행. 아무것도 바뀌지 않은 상태 |
| `중단: … 머지되지 않은 커밋입니다` | `--ref`에 미머지 커밋을 줌. 형상관리자가 공지한 승인 커밋을 씀 |
| `건너뜀: … 사본을 손으로 고쳤거나 원본과 같은 이름으로 만든 파일이 있습니다` | 고친 내용이 필요하면 `chagok-docs` 원본으로 PR. 버려도 되면 `bash chagok-docs/scripts/update-workspace.sh --force`(작업 폴더 `.claude-sync-backup/`에 백업) |
| `실패: … 원래대로 되돌렸습니다. 임시 폴더는 지워도 됩니다` | 그 레포 파일을 연 Claude 세션·편집기를 닫고 다시 실행. 안내된 `.claude-sync-work/…`는 지워도 됨 |
| `실패: … 되돌리기도 끝나지 못했습니다` | **임시 폴더를 지우지 않습니다.** 원래 파일이 `.claude-sync-work/…/old/`에 있습니다. 안내대로 `.claude/`로 옮기거나 형상관리자에게 문의 |
| `No such file or directory` (`../chagok-docs`) | 세 레포가 한 폴더에 나란히 있는지 |
| `bash: command not found` (PowerShell) | `& "C:\Program Files\Git\bin\bash.exe" chagok-docs/scripts/…` |
| 새 설정에 문제가 있음(되돌리기) | 형상관리자가 공지한 이전 승인 커밋으로 `bash chagok-docs/scripts/update-workspace.sh --ref <커밋>`. 외부 스킬은 `ai-tools.sh remove <이름>`, RTK는 `winget uninstall --id rtk-ai.rtk -e`(미검증) |
| 외부 도구 설치 실패 | 아무것도 바뀌지 않은 상태로 끝납니다. 도구 없이 차곡 절차로 계속합니다 |

**Q. 토큰을 아끼려면?**
`ai-rules.md` 「검증 재사용」대로 같은 검증을 두 번 돌리지 않고, 24.1 「토큰을 아끼는 요청 습관」을 따릅니다. 외부 도구는 필요할 때만(11.1). GUIDE·개인 가이드는 필요한 장만 읽게 합니다(매 세션 자동으로 읽히는 것은 `CLAUDE.md`·`.claude/rules/`와 스킬·에이전트 설명뿐).

**Q. 같은 파일을 다른 팀원·세션이 고치고 있으면?**
충돌은 PR 올린 사람이 해결합니다(CONTRIBUTING 5장). 진행 중인 브랜치에 develop이 필요하면 `git merge origin/develop`으로 받고 rebase·reset·force push는 하지 않습니다(STARTER 05 6장 「최신 develop 받기」, force push는 settings.json deny). 그 밖의 안전 권장(정책 아님)은 [STARTER 08](../etc/STARTER/08_구현_파일_소유_충돌방지.md) 3장 끝.

**Q. Claude Code와 claude.ai는 무엇이 다른가요? `.skill`은 언제 필요한가요?**
16장 표. `.skill`은 claude.ai에서 스킬을 쓸 때만 필요하고, 스킬이 바뀌면 다시 받아 덮어씁니다.

**Q. AI가 자동으로 GitHub에 push하거나 merge해도 되나요?**
안 됩니다. push·PR 생성은 사람이 확인한 뒤이고(settings.json이 확인을 묻습니다), `git push origin main/develop…`·`:main`·`:develop` 대상·`git push --force/-f/+refspec…` 형태는 deny로 막혀 있습니다. 그 밖의 push는 확인 창이 뜨므로 대상 브랜치를 보고 승인·거절합니다. 머지는 사람만 합니다.

**Q. CI와 에이전트 리뷰가 통과하면 바로 머지해도 되나요?**
아닙니다. 팀원이 직접 실행해 확인하고, 완료 정의를 확인한 뒤 `done-verified`를 붙이고 사람이 머지합니다(22장). 에이전트 결과는 제안입니다.

**Q. DB 변경이 필요하면?**
07이 바뀌는 일이면 chagok-docs `결정` 이슈 → 07 문서 PR이 먼저입니다. 마이그레이션은 새 `V{번호}__{설명}.sql`로만(머지된 파일 수정 금지), L3, DB관리 리뷰. 공용 DB를 직접 고치지 않고, AI는 DB를 실행·변경하지 않습니다.

**Q. API 명세와 실제 코드가 다르면?**
08이 기준입니다. 코드를 08에 맞추고, 08이 틀렸다고 보이면 고치지 말고 `chagok-spec-sync` 모드 A → 결정 이슈 → 08 문서 PR 먼저(10장). 대조는 `chagok-contract-checker`.

**Q. 원본(스킬·규칙)을 고치려면?**
`chagok-docs/.claude/`에서 팀 합의 후 PR로. 28.1.

**Q. 사용량 제한으로 Claude 작업이 중단되면?**
중단 전에 24.10의 인수인계 메모를 받아 이슈 댓글로 남깁니다. 이어 할 때는 새 대화에서 메모와 `git status`를 읽게 하고, **승인된 계획 범위 안에서 다시 계획부터** 받습니다. 미검증 항목은 미검증으로 넘깁니다.
