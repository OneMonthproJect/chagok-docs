#!/usr/bin/env bash
# sync-claude.sh·update-workspace.sh·ai-tools.sh 시나리오 시험 (chagok-docs#265, #212 시험을 레포로 옮김).
# 실제 레포·원격·개인 폴더는 바꾸지 않는다. 임시 폴더에 시험용 원격(bare)·작업 폴더·HOME을 만들고,
# 이 레포의 origin/develop·origin/main 위에 "지금 작업 트리의 scripts/"를 머지된 커밋처럼 올려 시험한다.
#
#   bash scripts/tests/sync-tools-test.sh             # 전체(ai-tools 일부는 GitHub에서 고정 커밋을 받음)
#   bash scripts/tests/sync-tools-test.sh --offline   # 네트워크가 필요한 ai-tools 시험은 SKIP(통과로 세지 않음)
#   bash scripts/tests/sync-tools-test.sh --keep      # 끝나도 임시 폴더를 지우지 않음(경로를 찍음)
#
# 필요: Git Bash 또는 Linux bash, git, tar(GNU), sha256sum, python3 또는 python(ai-tools 변형 압축 만들기).
# 실행 전에 git fetch origin (origin/develop·origin/main을 시험 원격의 바탕으로 쓴다).
# 결과: 마지막 줄 "=== PASS n / FAIL n / SKIP n". FAIL이 있으면 종료 코드 1, --offline이 아닌데 SKIP이 있으면 3(통과로 보지 않음).
set -uo pipefail
OFFLINE=0; KEEP=0
for a in "$@"; do case "$a" in --offline) OFFLINE=1 ;; --keep) KEEP=1 ;; *) echo "모르는 옵션: $a" >&2; exit 2 ;; esac; done

REAL="$(cd "$(dirname "$0")/../.." && pwd)"
NEWSCRIPTS="$REAL/scripts"
T="$(mktemp -d)"
[ $KEEP -eq 1 ] && echo "임시 폴더: $T" || trap 'rm -rf "$T"' EXIT
# 개인 설정(~/.gitconfig 서명·훅 등)을 타지 않도록 준비 단계부터 시험용 HOME을 쓴다.
mkdir -p "$T/home"; export HOME="$T/home" GIT_CONFIG_NOSYSTEM=1
W="$T/ws"; D="$W/chagok-docs"; B="$W/chagok-backend"; F="$W/chagok-frontend"
PY=""; for c in python3 python; do command -v "$c" >/dev/null 2>&1 && "$c" -c "import tarfile" >/dev/null 2>&1 && { PY="$c"; break; }; done   # Windows Store 바로가기(실행 안 됨)는 건너뜀
GC=(-c user.name=t -c user.email=t@t)

# --- 준비: 시험 원격·작업 폴더·옛 형식 사본 (#212 setup.sh)
mkdir -p "$T/R" "$W" "$T/home/.claude/skills"
git init -q --bare "$T/R/chagok-docs.git"
git -C "$T/R/chagok-docs.git" fetch -q "$REAL" refs/remotes/origin/develop:refs/heads/develop refs/remotes/origin/main:refs/heads/main \
  || { echo "준비 실패: $REAL 에 origin/develop·origin/main이 없습니다(git fetch origin)" >&2; exit 2; }
git -C "$T/R/chagok-docs.git" symbolic-ref HEAD refs/heads/develop
git clone -q -b develop "$T/R/chagok-docs.git" "$T/seed"
cp "$NEWSCRIPTS"/*.sh "$T/seed/scripts/"
git -C "$T/seed" add scripts && git -C "$T/seed" "${GC[@]}" commit -qm "test: scripts under test" --allow-empty
git -C "$T/R/chagok-docs.git" fetch -q "$T/seed" develop:develop
for r in chagok-backend chagok-frontend; do
  git init -q -b develop "$T/seed-$r"
  printf '/.claude/settings.local.json\n/.claude/rules/\n/.claude/skills/\n/.claude/agents/\n/.claude/.synced-from\n' > "$T/seed-$r/.gitignore"
  echo "$r" > "$T/seed-$r/README.md"
  git -C "$T/seed-$r" add . && git -C "$T/seed-$r" "${GC[@]}" commit -qm init
  git init -q --bare "$T/R/$r.git"
  git -C "$T/R/$r.git" fetch -q "$T/seed-$r" develop:develop
  git -C "$T/R/$r.git" symbolic-ref HEAD refs/heads/develop
  rm -rf "$T/seed-$r"
done
for r in chagok-docs chagok-backend chagok-frontend; do git clone -q -b develop "$T/R/$r.git" "$W/$r"; done
# 옛 상태 재현: a1ef976의 옛 sync-claude.sh(작업 트리 복사, 옛 기록 형식)로 한 번 복사
git -C "$D" show a1ef976:scripts/sync-claude.sh > "$D/scripts/old-sync.sh"
(cd "$W" && bash chagok-docs/scripts/old-sync.sh chagok-backend chagok-frontend >/dev/null)
rm "$D/scripts/old-sync.sh"

pass=0; fail=0; skip=0
ok() { if eval "$2"; then echo "PASS $1"; pass=$((pass+1)); else echo "FAIL $1"; fail=$((fail+1)); fi; }
no() { echo "SKIP $1 ($2)"; skip=$((skip+1)); }
snap() { (cd "$W" && find . -path './chagok-*/.git' -prune -o -type f -print0 | sort -z | xargs -0 sha1sum; for r in chagok-docs chagok-backend chagok-frontend; do git -C $r for-each-ref --format='%(refname) %(objectname)'; git -C $r status --porcelain; done) | sha1sum; }
push_seed() { git -C "$T/R/chagok-docs.git" fetch -q "$T/seed" "$1"; }
seedc() { (cd "$T/seed" && eval "$1" && git add -A && git "${GC[@]}" commit -qm "$2"); }
cd "$W"

echo "--- S1 --check 은 파일·Git 상태를 바꾸지 않는다 (옛 기록 형식)"
s0=$(snap); out=$(bash chagok-docs/scripts/update-workspace.sh --check 2>&1); rc=$?; s1=$(snap)
echo "$out" | sed 's/^/    /'
ok "S1 무변경" '[ "$s0" = "$s1" ]'

echo "--- S2 첫 적용: 옛 형식 → 새 형식, 파일은 이미 같음"
out=$(bash chagok-docs/scripts/update-workspace.sh --ref origin/develop 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
ok "S2 rc=0" '[ $rc -eq 0 ]'
ok "S2 기록 새 형식" 'grep -q "^tree " "$B/.claude/.synced-from"'
ok "S2 사본=원본" 'diff -rq "$D/.claude/rules" "$B/.claude/rules" >/dev/null && diff -rq "$D/.claude/skills" "$F/.claude/skills" >/dev/null'

echo "--- S3 다시 실행: 아무것도 바뀌지 않음(같은 버전 반복 복사 없음)"
s0=$(snap); out=$(bash chagok-docs/scripts/update-workspace.sh --ref origin/develop 2>&1); rc=$?; s1=$(snap)
echo "$out" | grep -E '최신|복사|기록' | sed 's/^/    /'
ok "S3 무변경" '[ "$s0" = "$s1" ]'

echo "--- S4 docs에 .claude 아닌 문서만 바뀜 → 복사 안 함"
seedc 'echo x >> README.md' "docs only"; push_seed develop:develop
s0b=$(sha1sum "$B/.claude/.synced-from"); out=$(bash chagok-docs/scripts/update-workspace.sh --ref origin/develop 2>&1); rc=$?
echo "$out" | grep -E 'chagok-(backend|frontend):' | sed 's/^/    /'
ok "S4 기록 그대로" '[ "$s0b" = "$(sha1sum "$B/.claude/.synced-from")" ]'

echo "--- S5 개인 파일 보존 + 새 버전(규칙 수정·에이전트 삭제·스킬 추가) 반영"
echo personal > "$B/.claude/skills/my-note.md"; mkdir -p "$B/.claude/skills/my-skill"; echo s > "$B/.claude/skills/my-skill/SKILL.md"
seedc 'echo "- 시험 줄" >> .claude/rules/ai-rules.md && git rm -q .claude/agents/chagok-seed-builder.md && mkdir -p .claude/skills/chagok-new && echo n > .claude/skills/chagok-new/SKILL.md' "claude change"; push_seed develop:develop
out=$(bash chagok-docs/scripts/update-workspace.sh --ref origin/develop 2>&1); rc=$?; echo "$out" | grep -E 'chagok-(backend|frontend)|관리 대상' | sed 's/^/    /'
ok "S5 rc=0" '[ $rc -eq 0 ]'
ok "S5 규칙 반영" 'grep -q "시험 줄" "$B/.claude/rules/ai-rules.md"'
ok "S5 삭제된 에이전트 제거" '[ ! -e "$B/.claude/agents/chagok-seed-builder.md" ]'
ok "S5 새 스킬 추가" '[ -f "$F/.claude/skills/chagok-new/SKILL.md" ]'
ok "S5 개인 파일 보존" '[ -f "$B/.claude/skills/my-note.md" ] && [ -f "$B/.claude/skills/my-skill/SKILL.md" ]'
ok "S5 임시 폴더 정리" '[ ! -e "$W/.claude-sync-work" ]'

echo "--- S6 사본을 손으로 고침 → 그 레포만 건너뜀, --force면 백업 후 적용"
echo "로컬수정" >> "$B/.claude/rules/source-of-truth.md"
seedc 'echo "- 둘째 줄" >> .claude/rules/ai-rules.md' "claude change 2"; push_seed develop:develop
out=$(bash chagok-docs/scripts/update-workspace.sh --ref origin/develop 2>&1); rc=$?; echo "$out" | grep -E '건너뜀|복사함|손' | sed 's/^/    /'
ok "S6 rc=1" '[ $rc -eq 1 ]'
ok "S6 backend 그대로" '! grep -q "둘째 줄" "$B/.claude/rules/ai-rules.md" && grep -q 로컬수정 "$B/.claude/rules/source-of-truth.md"'
ok "S6 frontend는 적용" 'grep -q "둘째 줄" "$F/.claude/rules/ai-rules.md"'
out=$(bash chagok-docs/scripts/sync-claude.sh --ref origin/develop --check chagok-backend 2>&1); echo "$out" | sed 's/^/    /'
ok "S6 check가 손댄 사본 보고" 'echo "$out" | grep -q "손댄 사본"'
out=$(bash chagok-docs/scripts/sync-claude.sh --ref origin/develop --force chagok-backend 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
ok "S6 force 적용" '[ $rc -eq 0 ] && grep -q "둘째 줄" "$B/.claude/rules/ai-rules.md" && ! grep -q 로컬수정 "$B/.claude/rules/source-of-truth.md"'
ok "S6 백업 있음" 'grep -rq 로컬수정 "$W/.claude-sync-backup"'

echo "--- S7 버전 지정 복구(--ref 이전 커밋) / 미머지 커밋 거부 / 없는 ref 거부"
old=$(git -C "$D" rev-parse origin/develop~2)
out=$(bash chagok-docs/scripts/update-workspace.sh --ref "$old" 2>&1); rc=$?; echo "$out" | grep -E 'chagok-(backend|frontend):' | sed 's/^/    /'
ok "S7 복구됨" '[ $rc -eq 0 ] && ! grep -q "시험 줄" "$B/.claude/rules/ai-rules.md" && [ -f "$B/.claude/agents/chagok-seed-builder.md" ] && [ ! -e "$F/.claude/skills/chagok-new" ]'
ok "S7 개인 파일 여전히 보존" '[ -f "$B/.claude/skills/my-note.md" ]'
git -C "$D" switch -q -c feat/x && echo y >> "$D/.claude/rules/ai-rules.md" && git -C "$D" "${GC[@]}" commit -qam unmerged
s0=$(snap); out=$(bash chagok-docs/scripts/sync-claude.sh --ref HEAD chagok-backend 2>&1); rc=$?; s1=$(snap); echo "$out" | sed 's/^/    /'
ok "S7 미머지 거부·무변경" '[ $rc -ne 0 ] && [ "$s0" = "$s1" ]'
out=$(bash chagok-docs/scripts/sync-claude.sh --ref nope chagok-backend 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
ok "S7 없는 ref 거부" '[ $rc -ne 0 ]'

echo "--- S8 작업 중인 레포 보호: docs는 작업 브랜치(전환 안 함), frontend 미커밋, backend develop 갈라짐"
echo dirty >> "$F/README.md"
git -C "$B" "${GC[@]}" commit -q --allow-empty -m "local only"
seedc 'true' "remote new" 2>/dev/null || (cd "$T/seed" && git "${GC[@]}" commit -q --allow-empty -m "remote new"); push_seed develop:develop
out=$(bash chagok-docs/scripts/update-workspace.sh --ref origin/develop 2>&1); rc=$?; echo "$out" | sed -n '1,6p' | sed 's/^/    /'
ok "S8 rc=1" '[ $rc -eq 1 ]'
ok "S8 docs 브랜치 유지" '[ "$(git -C "$D" branch --show-current)" = feat/x ]'
ok "S8 frontend 미커밋 보존" 'grep -q dirty "$F/README.md"'
ok "S8 backend 로컬 커밋 보존" '[ "$(git -C "$B" log -1 --format=%s)" = "local only" ]'
ok "S8 동기화는 origin/develop 기준으로 진행" 'grep -q "둘째 줄" "$F/.claude/rules/ai-rules.md"'

echo "--- S9 동기화 중 폴더 교체 실패 시 원상 유지"
git -C "$D" switch -q develop; git -C "$F" checkout -q -- README.md
seedc 'echo "- 셋째 줄" >> .claude/rules/ai-rules.md' "claude change 3"; push_seed develop:develop
git -C "$D" fetch -q origin
before=$(cd "$F/.claude" && find rules skills agents -type f | sort | xargs sha1sum | sha1sum); recb=$(sha1sum < "$F/.claude/.synced-from")
REALMV="$(command -v mv)"
mkdir -p "$T/fakebin"; cat > "$T/fakebin/mv" <<EOS
#!/usr/bin/env bash
case "\$*" in *stage/agents*) echo "mv: 실패 흉내" >&2; exit 1;; esac
exec "$REALMV" "\$@"
EOS
chmod +x "$T/fakebin/mv"
out=$(PATH="$T/fakebin:$PATH" bash chagok-docs/scripts/sync-claude.sh --ref origin/develop chagok-frontend 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
after=$(cd "$F/.claude" && find rules skills agents -type f | sort | xargs sha1sum | sha1sum)
ok "S9 rc≠0, 사본·기록 원상" '[ $rc -ne 0 ] && [ "$before" = "$after" ] && [ "$recb" = "$(sha1sum < "$F/.claude/.synced-from")" ]'
rm -rf "$W/.claude-sync-work"

echo "--- S10 기본값은 origin/main: develop에만 있는 변경은 배포하지 않고, main에 머지되면 배포 (#212 S11)"
git -C "$B" reset -q --hard origin/develop 2>/dev/null; git -C "$D" switch -q develop
seedc 'echo "- 릴리스 전 줄" >> .claude/rules/ai-rules.md' "dev only"; push_seed develop:develop
out=$(bash chagok-docs/scripts/update-workspace.sh 2>&1); rc=$?; echo "$out" | grep -E 'chagok-(backend|frontend):|기준' | sed 's/^/    /'
ok "S10 develop 전용 변경 미배포" '! grep -q "릴리스 전 줄" "$F/.claude/rules/ai-rules.md"'
ok "S10 main 기준 기록" 'head -1 "$F/.claude/.synced-from" | grep -q "origin/main"'
push_seed +develop:main
out=$(bash chagok-docs/scripts/update-workspace.sh 2>&1); rc=$?; echo "$out" | grep -E 'chagok-(backend|frontend):' | sed 's/^/    /'
ok "S10 main 머지 후 배포" '[ $rc -eq 0 ] && grep -q "릴리스 전 줄" "$F/.claude/rules/ai-rules.md" && grep -q "릴리스 전 줄" "$B/.claude/rules/ai-rules.md"'

echo "--- S11 update-workspace --force: 손댄 사본도 백업 후 적용 (#212 S12)"
echo "손댐2" >> "$B/.claude/rules/source-of-truth.md"
seedc 'echo "- 넷째 줄" >> .claude/rules/ai-rules.md' "claude change 4"; push_seed +develop:main
out=$(bash chagok-docs/scripts/update-workspace.sh 2>&1); rc=$?
ok "S11 force 없으면 backend 건너뜀" '[ $rc -eq 1 ] && ! grep -q "넷째 줄" "$B/.claude/rules/ai-rules.md"'
out=$(bash chagok-docs/scripts/update-workspace.sh --force 2>&1); rc=$?; echo "$out" | grep -E '백업|복사함' | sed 's/^/    /'
ok "S11 --force 적용·백업" '[ $rc -eq 0 ] && grep -q "넷째 줄" "$B/.claude/rules/ai-rules.md" && grep -rq 손댐2 "$W/.claude-sync-backup"'

echo "--- S12 되돌리기 중 실패 → 원본 보존 안내(임시 폴더 지우지 말라) (#212 S13)"
seedc 'echo "- 다섯째 줄" >> .claude/rules/ai-rules.md' "claude change 5"; push_seed +develop:main
git -C "$D" fetch -q origin
cat > "$T/fakebin/mv" <<EOS
#!/usr/bin/env bash
case "\$*" in *stage/agents*) echo "mv: 실패 흉내" >&2; exit 1;; esac
case "\$1" in *old/rules) echo "mv: 되돌리기 실패 흉내" >&2; exit 1;; esac
exec "$REALMV" "\$@"
EOS
out=$(PATH="$T/fakebin:$PATH" bash chagok-docs/scripts/sync-claude.sh chagok-frontend 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
ok "S12 rc≠0·보존 안내·old에 원본" '[ $rc -ne 0 ] && echo "$out" | grep -q "지우지 말고" && ls -d "$W"/.claude-sync-work/chagok-frontend-*/old/rules >/dev/null 2>&1'
# 시험이 남긴 반쯤 바뀐 사본을 되돌려 다음 시나리오를 깨끗하게 시작한다
wk=$(ls -d "$W"/.claude-sync-work/chagok-frontend-* | head -1); rm -rf "$F/.claude/rules"; "$REALMV" "$wk/old/rules" "$F/.claude/rules"; rm -rf "$W/.claude-sync-work"
bash chagok-docs/scripts/sync-claude.sh --force chagok-frontend >/dev/null 2>&1

echo "--- S13 (#265 6번) 원본에 새로 생긴 파일과 같은 이름의 개인 파일 → 보호, --force면 백업 후 덮어씀"
mkdir -p "$B/.claude/skills/chagok-same"; echo "내 개인 메모" > "$B/.claude/skills/chagok-same/SKILL.md"
seedc 'mkdir -p .claude/skills/chagok-same && echo "원본 스킬" > .claude/skills/chagok-same/SKILL.md' "new skill same name"; push_seed +develop:main
git -C "$D" fetch -q origin
out=$(bash chagok-docs/scripts/sync-claude.sh chagok-backend 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
ok "S13 force 없으면 건너뜀·개인 파일 그대로" '[ $rc -eq 1 ] && grep -q "내 개인 메모" "$B/.claude/skills/chagok-same/SKILL.md" && echo "$out" | grep -q "chagok-same/SKILL.md"'
out=$(bash chagok-docs/scripts/sync-claude.sh --check chagok-backend 2>&1)
ok "S13 check가 손댄 사본으로 보고" 'echo "$out" | grep -q "손댄 사본"'
rm -rf "$W/.claude-sync-backup"
out=$(bash chagok-docs/scripts/sync-claude.sh --force chagok-backend 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
ok "S13 --force: 원본으로 바뀌고 개인 파일은 백업" '[ $rc -eq 0 ] && grep -q "원본 스킬" "$B/.claude/skills/chagok-same/SKILL.md" && grep -rq "내 개인 메모" "$W/.claude-sync-backup"'

echo "--- S14 (#265 6번) 이전 기록 없음(known=0): 원본과 다른 기존 파일은 백업한 뒤 덮어쓰고, 그 밖의 파일은 남김"
rm -f "$F/.claude/.synced-from"; echo "기록없이손댐" >> "$F/.claude/rules/ai-rules.md"; echo keepme > "$F/.claude/skills/my-own.md"
rm -rf "$W/.claude-sync-backup"
out=$(bash chagok-docs/scripts/sync-claude.sh chagok-frontend 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
ok "S14 rc=0·덮어씀" '[ $rc -eq 0 ] && ! grep -q 기록없이손댐 "$F/.claude/rules/ai-rules.md"'
ok "S14 백업·안내" 'grep -rq 기록없이손댐 "$W/.claude-sync-backup" && echo "$out" | grep -q "이전 동기화 기록이 없어"'
ok "S14 관리 대상 아닌 파일 보존" '[ -f "$F/.claude/skills/my-own.md" ]'

echo "--- S19 (#211 2번) 대상 판별 = origin 주소: worktree·다른 폴더 이름은 받고, 이름만 같은 다른 레포·레포 안 하위 폴더는 건너뜀, origin 없으면 폴더 이름"
git -C "$F" worktree add -q -b wt-test "$W/.wt-fe" origin/develop
out=$(bash chagok-docs/scripts/sync-claude.sh .wt-fe 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
ok "S19 worktree 받음(원본과 같음)" '[ $rc -eq 0 ] && diff -rq "$F/.claude/rules" "$W/.wt-fe/.claude/rules" >/dev/null && diff -rq "$F/.claude/agents" "$W/.wt-fe/.claude/agents" >/dev/null'
ok "S19 worktree 표시·기록" 'echo "$out" | grep -q "\.wt-fe(chagok-frontend)" && grep -q "^tree " "$W/.wt-fe/.claude/.synced-from"'
ok "S19 worktree 사본은 커밋 대상 아님" '[ -z "$(git -C "$W/.wt-fe" status --porcelain)" ]'
out=$(bash chagok-docs/scripts/sync-claude.sh --check .wt-fe 2>&1); rc=$?
ok "S19 worktree check 최신" '[ $rc -eq 0 ] && echo "$out" | grep -q "^최신"'
mkdir -p "$T/x" "$T/y" "$T/s"
git init -q "$T/x/chagok-frontend"; git -C "$T/x/chagok-frontend" remote add origin https://example.invalid/someone/not-chagok.git
out=$(bash chagok-docs/scripts/sync-claude.sh "$T/x/chagok-frontend" 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
ok "S19 이름만 같은 다른 레포 건너뜀·실패로 셈" '[ $rc -ne 0 ] && echo "$out" | grep -q "건너뜀.*not-chagok" && [ ! -e "$T/x/chagok-frontend/.claude" ]'
ok "S19 이름만 같은 다른 레포는 origin 확인 방법을 안내" 'echo "$out" | grep -q "remote get-url origin" && echo "$out" | grep -q "remote set-url origin"'
mkdir -p "$T/x/chagok-frontend/.claude/rules"; echo "내 것" > "$T/x/chagok-frontend/.claude/rules/ai-rules.md"
out=$(bash chagok-docs/scripts/sync-claude.sh --force "$T/x/chagok-frontend" 2>&1); rc=$?
ok "S19 이름만 같은 다른 레포의 기존 .claude는 --force여도 덮어쓰지 않음" '[ $rc -ne 0 ] && [ "$(cat "$T/x/chagok-frontend/.claude/rules/ai-rules.md")" = "내 것" ] && [ ! -e "$T/x/chagok-frontend/.claude/.synced-from" ]'
git init -q "$T/s/upstream-only"; git -C "$T/s/upstream-only" remote add upstream https://github.com/org/chagok-backend.git
out=$(bash chagok-docs/scripts/sync-claude.sh "$T/s/upstream-only" 2>&1); rc=$?
ok "S19 origin이 아닌 이름의 remote는 보지 않음(폴더 이름으로 판별 → 건너뜀)" 'echo "$out" | grep -q "건너뜀.*upstream-only" && [ ! -e "$T/s/upstream-only/.claude" ]'
git init -q "$T/s/win-trail"; git -C "$T/s/win-trail" remote add origin 'C:\repos\CHAGOK-BACKEND.GIT\'
out=$(bash chagok-docs/scripts/sync-claude.sh "$T/s/win-trail" 2>&1); rc=$?
ok "S19 끝의 \\·대문자 .GIT 주소도 판별" '[ $rc -eq 0 ] && [ -s "$T/s/win-trail/.claude/rules/ai-rules.md" ]'
mkdir -p "$B/sub/chagok-frontend"
out=$(bash chagok-docs/scripts/sync-claude.sh chagok-backend/sub/chagok-frontend 2>&1); echo "$out" | sed 's/^/    /'
ok "S19 레포 안 하위 폴더 건너뜀" 'echo "$out" | grep -q 건너뜀 && [ ! -e "$B/sub/chagok-frontend/.claude" ]'
rm -rf "$B/sub"
out=$(bash chagok-docs/scripts/sync-claude.sh chagok-frontend/.git 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
ok "S19 .git 폴더 건너뜀" 'echo "$out" | grep -q 건너뜀 && [ ! -e "$F/.git/.claude" ]'
git clone -q --bare "$T/R/chagok-frontend.git" "$T/x/chagok-frontend.git"
out=$(bash chagok-docs/scripts/sync-claude.sh "$T/x/chagok-frontend.git" 2>&1); echo "$out" | sed 's/^/    /'
ok "S19 bare 레포 건너뜀" 'echo "$out" | grep -q 건너뜀 && [ ! -e "$T/x/chagok-frontend.git/.claude" ]'
git init -q "$T/y/chagok-backend"
out=$(bash chagok-docs/scripts/sync-claude.sh "$T/y/chagok-backend" 2>&1); rc=$?
ok "S19 origin 없으면 폴더 이름으로 판별" '[ $rc -eq 0 ] && [ -s "$T/y/chagok-backend/.claude/rules/ai-rules.md" ]'
git init -q "$T/s/any-name"; git -C "$T/s/any-name" remote add origin git@github.com:org/chagok-backend.git
out=$(bash chagok-docs/scripts/sync-claude.sh "$T/s/any-name" 2>&1); rc=$?
ok "S19 SSH 주소·다른 폴더 이름도 origin으로 판별" '[ $rc -eq 0 ] && [ -s "$T/s/any-name/.claude/rules/ai-rules.md" ]'
git init -q "$T/s/win-path"; git -C "$T/s/win-path" remote add origin 'C:\repos\ChaGok-Frontend'
out=$(bash chagok-docs/scripts/sync-claude.sh "$T/s/win-path" 2>&1); rc=$?
ok "S19 Windows 경로·대소문자 다른 origin 판별" '[ $rc -eq 0 ] && [ -s "$T/s/win-path/.claude/rules/ai-rules.md" ]'
git init -q "$T/s/scp-short"; git -C "$T/s/scp-short" remote add origin 'gh:chagok-backend.git'
out=$(bash chagok-docs/scripts/sync-claude.sh "$T/s/scp-short" 2>&1); rc=$?
ok "S19 host:repo.git 형식 origin 판별" '[ $rc -eq 0 ] && [ -s "$T/s/scp-short/.claude/rules/ai-rules.md" ]'
rm -rf "$W/.claude-sync-work"

echo "=== 동기화 PASS $pass / FAIL $fail"

# --- ai-tools
echo "--- S15 ai-tools: check 무변경, 직접 설치한 것은 remove 거부"
export CHAGOK_SKILLS_DIR="$T/home/.claude/skills"
mkdir -p "$CHAGOK_SKILLS_DIR/caveman"; echo mine > "$CHAGOK_SKILLS_DIR/caveman/SKILL.md"
hs() { find "$T/home" -type f | sort | xargs sha1sum | sha1sum; }
s0=$(hs); out=$(bash chagok-docs/scripts/ai-tools.sh 2>&1); s1=$(hs); echo "$out" | sed -n '1,5p' | sed 's/^/    /'
ok "S15 check 무변경" '[ "$s0" = "$s1" ]'
out=$(bash chagok-docs/scripts/ai-tools.sh remove caveman 2>&1); rc=$?
ok "S15 직접 설치한 것 remove 거부" '[ $rc -ne 0 ] && [ -f "$CHAGOK_SKILLS_DIR/caveman/SKILL.md" ]'
rm -rf "$CHAGOK_SKILLS_DIR/caveman"

SRC="$T/src"; mkdir -p "$SRC"
pinline() { grep -o "\"$1|[^\"]*\"" "$D/scripts/ai-tools.sh" | tr -d '"'; }
if [ $OFFLINE -eq 0 ]; then
  for n in ponytail caveman react-best-practices; do
    IFS='|' read -r _ repo sha _ <<< "$(pinline "$n")"
    curl -fsSL "https://codeload.github.com/$repo/tar.gz/$sha" -o "$SRC/${repo#*/}-$sha.tgz" || rm -f "$SRC/${repo#*/}-$sha.tgz"
  done
fi
have() { IFS='|' read -r _ repo sha _ <<< "$(pinline "$1")"; [ -s "$SRC/${repo#*/}-$sha.tgz" ]; }

echo "--- S16 ai-tools install: 고정 커밋·내용 해시 확인, 라이선스 고지 복사, 중복 설치 건너뜀"
if have ponytail && have caveman && have react-best-practices; then
  out=$(bash chagok-docs/scripts/ai-tools.sh install ponytail 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
  ok "S16 install(네트워크 직접)" '[ $rc -eq 0 ] && [ -f "$CHAGOK_SKILLS_DIR/ponytail/SKILL.md" ] && [ -f "$CHAGOK_SKILLS_DIR/ponytail/LICENSE" ] && grep -q ebd8654c "$CHAGOK_SKILLS_DIR/ponytail/.chagok-pin" && grep -q "^file " "$CHAGOK_SKILLS_DIR/ponytail/.chagok-pin"'
  out=$(bash chagok-docs/scripts/ai-tools.sh install ponytail 2>&1)
  ok "S16 중복 설치 건너뜀" 'echo "$out" | grep -q "이미 있음"'
  export CHAGOK_AI_TOOLS_SRC="$SRC"
  out=$(bash chagok-docs/scripts/ai-tools.sh install caveman 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
  ok "S16 caveman: LICENSE·NOTICE·LICENSE-MIT 복사" '[ $rc -eq 0 ] && [ -f "$CHAGOK_SKILLS_DIR/caveman/LICENSE" ] && [ -f "$CHAGOK_SKILLS_DIR/caveman/NOTICE" ] && [ -f "$CHAGOK_SKILLS_DIR/caveman/LICENSE-MIT" ]'
  out=$(bash chagok-docs/scripts/ai-tools.sh install react-best-practices 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
  ok "S16 react-best-practices(폴더 이름 변환)" '[ $rc -eq 0 ] && grep -q "name: vercel-react-best-practices" "$CHAGOK_SKILLS_DIR/vercel-react-best-practices/SKILL.md"'

  echo "--- S17 ai-tools remove: 손대지 않았으면 지움, 손댔으면 거부(--force로만), 옛 설치 기록은 거부"
  out=$(bash chagok-docs/scripts/ai-tools.sh remove ponytail 2>&1); rc=$?
  ok "S17 손대지 않은 것 remove" '[ $rc -eq 0 ] && [ ! -e "$CHAGOK_SKILLS_DIR/ponytail" ]'
  echo "내 메모" >> "$CHAGOK_SKILLS_DIR/caveman/SKILL.md"; echo extra > "$CHAGOK_SKILLS_DIR/caveman/mine.md"
  out=$(bash chagok-docs/scripts/ai-tools.sh 2>&1)
  ok "S17 check가 손댄 파일 수 보고" 'echo "$out" | grep -q "caveman.*손댄 파일 2개"'
  out=$(bash chagok-docs/scripts/ai-tools.sh remove caveman 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
  ok "S17 손댄 것 remove 거부" '[ $rc -ne 0 ] && grep -q "내 메모" "$CHAGOK_SKILLS_DIR/caveman/SKILL.md" && echo "$out" | grep -q "SKILL.md" && echo "$out" | grep -q "mine.md"'
  out=$(bash chagok-docs/scripts/ai-tools.sh remove --force caveman 2>&1); rc=$?
  ok "S17 remove --force" '[ $rc -eq 0 ] && [ ! -e "$CHAGOK_SKILLS_DIR/caveman" ]'
  sed -i '/^file /d' "$CHAGOK_SKILLS_DIR/vercel-react-best-practices/.chagok-pin"
  out=$(bash chagok-docs/scripts/ai-tools.sh remove react-best-practices 2>&1); rc=$?
  out2=$(bash chagok-docs/scripts/ai-tools.sh 2>&1)
  ok "S17 check가 옛 설치 기록 안내" 'echo "$out2" | grep -q "react-best-practices.*옛 설치 기록"'
  ok "S17 옛 설치 기록(파일 목록 없음) remove 거부" '[ $rc -ne 0 ] && [ -d "$CHAGOK_SKILLS_DIR/vercel-react-best-practices" ] && echo "$out" | grep -q "옛 버전"'
  rm -rf "$CHAGOK_SKILLS_DIR/vercel-react-best-practices"

  echo "--- S18 ai-tools 거부: 심볼릭 링크, 실행 파일, 내용 해시 불일치 → 아무것도 바뀌지 않음"
  if [ -n "$PY" ]; then
    IFS='|' read -r _ repo sha sub _ <<< "$(pinline ponytail)"; top="${repo#*/}-$sha"; orig="$SRC/$top.tgz"
    wp() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else echo "$1"; fi; }   # Windows python은 /tmp 같은 MSYS 경로를 못 읽음
    mk() { mkdir -p "$T/src-$1"; "$PY" -I - "$(wp "$orig")" "$(wp "$T/src-$1/$top.tgz")" "$top/$sub" "$1" <<'EOP'
import io, sys, tarfile
src, dst, sub, kind = sys.argv[1:5]
with tarfile.open(src, "r:gz") as a, tarfile.open(dst, "w:gz") as b:
    for m in a.getmembers():
        data = a.extractfile(m).read() if m.isfile() else None
        if kind == "exec" and m.isfile() and m.name == sub + "/SKILL.md": m.mode = 0o755
        if kind == "modify" and m.isfile() and m.name == sub + "/SKILL.md": data += b"\n# changed\n"; m.size = len(data)
        b.addfile(m, io.BytesIO(data) if data is not None else None)
    if kind == "symlink":
        l = tarfile.TarInfo(sub + "/evil"); l.type = tarfile.SYMTYPE; l.linkname = "../../../../etc/passwd"; b.addfile(l)
    if kind == "hardlink":
        l = tarfile.TarInfo(sub + "/hard"); l.type = tarfile.LNKTYPE; l.linkname = sub + "/SKILL.md"; b.addfile(l)
    # 최상위 라이선스 파일 자리에 링크를 더한다(스킬 폴더 밖이라 1) 목록 검사에 걸리지 않는 경로)
    top = sub.split("/")[0]
    if kind == "licsymlink":
        l = tarfile.TarInfo(top + "/LICENSE-EVIL"); l.type = tarfile.SYMTYPE; l.linkname = "../../../../etc/passwd"; b.addfile(l)
    if kind == "lichardlink":
        l = tarfile.TarInfo(top + "/NOTICE-EVIL"); l.type = tarfile.LNKTYPE; l.linkname = sub + "/SKILL.md"; b.addfile(l)
EOP
    }
    for k in symlink hardlink exec modify licsymlink lichardlink; do
      mk $k; s0=$(hs)
      out=$(CHAGOK_AI_TOOLS_SRC="$T/src-$k" bash chagok-docs/scripts/ai-tools.sh install ponytail 2>&1); rc=$?; echo "$out" | sed 's/^/    /'
      case $k in modify) why="내용 해시" ;; lic*) why="라이선스 파일이 링크" ;; *) why="링크나 실행 파일" ;; esac
      ok "S18 $k 거부·무변경(이유: $why)" '[ -s "$T/src-$k/$top.tgz" ] && [ $rc -ne 0 ] && echo "$out" | grep -q "$why" && [ ! -e "$CHAGOK_SKILLS_DIR/ponytail" ] && [ "$s0" = "$(hs)" ]'
    done
  else
    for k in symlink hardlink exec modify licsymlink lichardlink; do no "S18 $k" "python 없음"; done
  fi
  unset CHAGOK_AI_TOOLS_SRC
else
  for t in "S16 install" "S16 중복" "S16 caveman" "S16 react" "S17 remove" "S17 check" "S17 거부" "S17 force" "S17 옛 기록 안내" "S17 옛 기록" "S18 symlink" "S18 hardlink" "S18 exec" "S18 modify" "S18 licsymlink" "S18 lichardlink"; do
    no "$t" "$([ $OFFLINE -eq 1 ] && echo --offline || echo '고정 커밋을 받지 못함')"
  done
fi

echo "=== PASS $pass / FAIL $fail / SKIP $skip"
[ $fail -eq 0 ] || exit 1
[ $OFFLINE -eq 0 ] && [ $skip -gt 0 ] && { echo "SKIP이 있어 통과로 보지 않습니다(네트워크·python 확인)" >&2; exit 3; }
exit 0
