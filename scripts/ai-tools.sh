#!/usr/bin/env bash
# 차곡 외부 AI 도구(모두 선택) 확인·설치·제거. 기본은 읽기 전용 확인이다.
#
#   bash chagok-docs/scripts/ai-tools.sh                    # check: 설치 상태만 본다(아무것도 바꾸지 않음)
#   bash chagok-docs/scripts/ai-tools.sh install <이름>     # 고른 스킬 하나를 고정 커밋에서 ~/.claude/skills/에 복사
#   bash chagok-docs/scripts/ai-tools.sh remove <이름>      # 이 스크립트로 설치했고 손대지 않은 스킬만 지운다
#   bash chagok-docs/scripts/ai-tools.sh remove --force <이름>  # 손댄 파일이 있어도 지운다(먼저 필요한 파일을 옮길 것)
#   이름: ponytail · caveman · react-best-practices
#
# 스킬 설치는 파일 복사뿐이다. 훅·settings·권한·플러그인·MCP를 바꾸지 않고, 이미 있으면 건너뛴다.
# 설치 전에 고정 커밋의 스킬 폴더를 검사한다: 내용 해시가 아래 고정값과 다르거나, 심볼릭·하드 링크나
# 실행 파일이 있으면 설치하지 않는다. 레포 최상위의 LICENSE*·NOTICE*·COPYING*는 함께 복사한다(이것도 링크면 거부).
# RTK·Context7(별도 CLI·MCP)은 실행하지 않고 공식 설치 명령만 보여 준다. 쓰는 조건은 ai-rules.md 「외부 도구」, GUIDE 11장.
set -euo pipefail

SK="${CHAGOK_SKILLS_DIR:-$HOME/.claude/skills}"
# 시험 전용: 내려받는 대신 이 폴더의 <레포 이름>-<커밋>.tgz를 쓴다(scripts/tests/sync-tools-test.sh).
SRC_DIR="${CHAGOK_AI_TOOLS_SRC:-}"

# 이름|레포|커밋|레포 안 경로|설치 폴더 이름|라이선스|내용 해시(treehash, 고정 커밋의 스킬 폴더 그대로)
# 검토 기록(2026-11-30, eunjung01230, Claude Code 보조, chagok-docs#265): 세 고정 커밋을 codeload에서 받아 스킬 폴더의 파일 목록을 보고
#   링크 0·실행 파일 0·최상위 라이선스 파일을 확인하고, 아래 treehash(filelist의 sha256)를 계산했다. SKILL.md 등 내용 자체의 재검토는
#   하지 않았다(선정·내용 검토는 #208). 고정 커밋이나 해시를 바꾸려면 같은 방법으로 다시 확인하고 형상관리 리뷰(L3)를 받는다.
# 필요: GNU tar(Git Bash 기본), sha256sum.
# 라이선스 근거(2026-11-30 확인): ponytail = 레포 LICENSE(MIT). caveman = LICENSE(Apache-2.0) + NOTICE + LICENSE-MIT(3.0 이전 부분).
#   react-best-practices = 레포에 LICENSE 파일이 없고 SKILL.md 머리말 `license: MIT`·README 「License: MIT」 표기뿐 — 우리가 재배포하지 않고 각자 원본에서 받는다.
PINS=(
  "ponytail|DietrichGebert/ponytail|ebd8654c2c627f721eb8f9c0d1bd4090a29f9e10|skills/ponytail|ponytail|MIT|e61b57dca273228330a67f58dac304f17497e105f106ff661fc6d35168eedcdd"
  "caveman|JuliusBrussee/caveman|e74a11ccdb38b98d15c9f9545787c907dd15f0ab|skills/caveman|caveman|Apache-2.0|bb24a7393b4a0bdcc928a404a55e2bc91fafcd6bf0f7c221a8bee92da86b019b"
  "react-best-practices|vercel-labs/agent-skills|5a37a6329fbad3666c3207392a6a7c0110e92efb|skills/react-best-practices|vercel-react-best-practices|MIT(SKILL.md·README 표기, LICENSE 파일 없음)|9dc0d3a41c17c40cba40cbe5421e007836bfb020e9e7bb4fbf042bcdb8b6ec56"
)
RTK_VER=1.2.1
CTX7_VER=0.13.1

pin() { local p; for p in "${PINS[@]}"; do [ "${p%%|*}" = "$1" ] && { echo "$p"; return 0; }; done; return 1; }

# 폴더 안 파일마다 "sha256 상대경로" 한 줄(정렬). 최상위 .chagok-pin만 뺀다(하위 폴더의 같은 이름은 검사 대상). OS와 관계없이 같은 값이 나오게 표준 입력으로 해시한다.
filelist() { (cd "$1" && find . -type f ! -path ./.chagok-pin -print0 | LC_ALL=C sort -z | while IFS= read -r -d '' f; do printf '%s %s\n' "$(sha256sum < "$f" | cut -c1-64)" "${f#./}"; done); }
treehash() { filelist "$1" | sha256sum | cut -c1-64; }
# 설치 때 기록한 파일 목록과 지금 폴더를 비교해 달라진 파일(바뀜·추가·삭제)의 경로를 찍는다.
# diff는 차이가 있으면 1을 돌려주므로(set -e·pipefail) 종료 코드를 무시한다.
changed_files() { { diff <(sed -n 's/^file //p' "$1/.chagok-pin") <(filelist "$1") || true; } | sed -n 's/^[<>] [0-9a-f]* //p' | LC_ALL=C sort -u; }

check() {
  echo "   스킬 (개인 폴더 $SK, Claude Code가 description만 읽고 필요할 때 부름)"
  local p name repo sha sub dir lic hash st n
  for p in "${PINS[@]}"; do
    IFS='|' read -r name repo sha sub dir lic hash <<< "$p"
    if [ -f "$SK/$dir/.chagok-pin" ]; then
      if grep -q "$sha" "$SK/$dir/.chagok-pin"; then st="있음(고정 버전 ${sha:0:7})"; else st="있음(다른 고정 버전 — remove 후 install로 교체)"; fi
      if ! grep -q '^file ' "$SK/$dir/.chagok-pin"; then st="$st, 옛 설치 기록(파일 목록·라이선스 고지 없을 수 있음 — remove --force 후 install 권장)"
      else
        n="$(changed_files "$SK/$dir" | wc -l | tr -d ' ')"
        [ "$n" -gt 0 ] && st="$st, 설치 뒤 손댄 파일 ${n}개"
      fi
    elif [ -d "$SK/$dir" ]; then st="있음(직접 설치한 것, 버전 모름 — 그대로 써도 됨)"
    else st="없음 → 필요하면: bash chagok-docs/scripts/ai-tools.sh install $name"; fi
    printf '     %-22s %s\n' "$name" "$st"
  done
  echo "     web-design-guidelines  보류(출처 레포·스킬에 라이선스 표기 없음)"
  echo "     webapp-testing         쓰지 않음(Playwright MCP와 중복)"
  if ls -d "$SK"/chagok-* >/dev/null 2>&1; then echo "   주의: $SK에 chagok-* 스킬이 있습니다. 레포 스킬보다 우선하니 지우세요."; fi

  echo "   CLI·MCP (설치는 직접, 아래 명령)"
  if command -v rtk >/dev/null 2>&1; then
    st="$(rtk --version 2>/dev/null | head -1)"
    if grep -qs 'rtk' "$HOME/.claude/settings.json"; then st="$st, 주의: ~/.claude/settings.json에 rtk 훅이 있음(차곡은 수동 사용, rtk init 하지 않음)"; fi
    printf '     %-22s %s\n' rtk "$st"
  else
    printf '     %-22s %s\n' rtk "없음 → 필요하면: winget install --id rtk-ai.rtk -e --version $RTK_VER (훅을 거는 rtk init은 하지 않음)"
  fi
  if grep -qs 'context7' "$HOME/.claude.json" || ls -d "$SK"/*context7* >/dev/null 2>&1; then st="있음"
  else st="없음 → 필요하면: npx ctx7@$CTX7_VER setup --claude (OAuth·외부 통신, 제거 npx ctx7@$CTX7_VER remove)"; fi
  printf '     %-22s %s\n' context7 "$st"
  if grep -qs '"playwright@claude-plugins-official": *true' "$HOME/.claude/settings.json"; then st="켜짐"; else st="없음(UI 확인이 필요할 때 /plugin에서 playwright 설치)"; fi
  printf '     %-22s %s\n' playwright "$st"
  echo "     /security-review·skill-creator: Claude Code·claude.ai 기본 제공(설치 없음)"
}

install_one() (
  local p name repo sha sub dir lic hash tmp top got bad f
  p="$(pin "$1")" || { echo "모르는 이름: $1 (ponytail·caveman·react-best-practices)" >&2; return 2; }
  IFS='|' read -r name repo sha sub dir lic hash <<< "$p"
  if [ -e "$SK/$dir" ]; then echo "이미 있음: $SK/$dir — 건너뜀(교체하려면 remove 후 install)"; return 0; fi
  tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
  top="${repo#*/}-$sha"
  echo "받는 중: $repo @ ${sha:0:12} ($sub, $lic)"
  if [ -n "$SRC_DIR" ]; then
    cp "$SRC_DIR/$top.tgz" "$tmp/src.tgz" 2>/dev/null || { echo "실패: 시험용 압축 $SRC_DIR/$top.tgz 없음(아무것도 바뀌지 않음)" >&2; return 1; }
  else
    curl -fsSL "https://codeload.github.com/$repo/tar.gz/$sha" -o "$tmp/src.tgz" || { echo "실패: 내려받지 못했습니다(아무것도 바뀌지 않음)" >&2; return 1; }
  fi
  # 1) 풀기 전에 목록으로 검사: 링크(l·h)·실행 권한(x)이 있으면 거부. Windows에서도 tar 목록의 형식 문자로 판단한다.
  bad="$(tar -tvzf "$tmp/src.tgz" "$top/$sub" 2>/dev/null | awk '$1 ~ /^[lh]/ || ($1 ~ /^-/ && $1 ~ /x/) {print}')" \
    || { echo "실패: 압축에서 $sub를 찾지 못했습니다(아무것도 바뀌지 않음)" >&2; return 1; }
  if [ -n "$bad" ]; then echo "실패: 링크나 실행 파일이 있어 설치하지 않습니다(아무것도 바뀌지 않음):" >&2; printf '  %s\n' "$bad" >&2; return 1; fi
  (cd "$tmp" && tar -xzf src.tgz "$top/$sub") || { echo "실패: 압축에서 $sub를 찾지 못했습니다(아무것도 바뀌지 않음)" >&2; return 1; }
  [ -f "$tmp/$top/$sub/SKILL.md" ] || { echo "실패: SKILL.md 없음(아무것도 바뀌지 않음)" >&2; return 1; }
  # 2) 내용 해시: 고정 커밋의 스킬 폴더가 차곡이 검토한 것과 같은지
  got="$(treehash "$tmp/$top/$sub")"
  [ "$got" = "$hash" ] || { echo "실패: 내용 해시가 고정값과 다릅니다(아무것도 바뀌지 않음). 기대 ${hash:0:12}…, 받은 것 ${got:0:12}… — 형상관리자에게 알려 주세요" >&2; return 1; }
  # 3) 레포 최상위 라이선스 고지(LICENSE*·NOTICE*·COPYING*)를 같이 둔다. 스킬 폴더에 같은 이름이 있으면 그것을 쓴다.
  # 목록에서 최상위 파일만 골라 이름 그대로 푼다(--wildcards 같은 GNU 전용 옵션 없이).
  tar -tzf "$tmp/src.tgz" | grep -E "^$top/(LICENSE|NOTICE|COPYING)[^/]*$" > "$tmp/lic.list" || true
  if [ -s "$tmp/lic.list" ]; then
    # 라이선스 파일도 풀기 전에 목록으로 링크(l·h)를 거부한다(1)과 같은 기준). 푼 뒤에도 [ -L ]로 한 번 더 거른다.
    badlic="$(tar -tvzf "$tmp/src.tgz" -T "$tmp/lic.list" 2>/dev/null | awk '$1 ~ /^[lh]/ {print}')"
    if [ -n "$badlic" ]; then echo "실패: 라이선스 파일이 링크라 설치하지 않습니다(아무것도 바뀌지 않음):" >&2; printf '  %s\n' "$badlic" >&2; return 1; fi
    (cd "$tmp" && tar -xzf src.tgz -T lic.list) || { echo "실패: 라이선스 파일을 풀지 못했습니다(아무것도 바뀌지 않음)" >&2; return 1; }
  fi
  for f in "$tmp/$top"/LICENSE* "$tmp/$top"/NOTICE* "$tmp/$top"/COPYING*; do
    [ -f "$f" ] && [ ! -L "$f" ] && [ ! -e "$tmp/$top/$sub/$(basename "$f")" ] && cp "$f" "$tmp/$top/$sub/"
  done
  { printf 'repo %s\nsha %s\npath %s\nlicense %s\ntreehash %s\ninstalled-by chagok-docs/scripts/ai-tools.sh\n' "$repo" "$sha" "$sub" "$lic" "$hash"
    filelist "$tmp/$top/$sub" | sed 's/^/file /'; } > "$tmp/$top/$sub/.chagok-pin"
  mkdir -p "$SK"
  mv "$tmp/$top/$sub" "$SK/$dir"
  echo "설치함: $SK/$dir — Claude Code 새 세션부터 보입니다. 쓰는 조건은 ai-rules.md 「외부 도구」"
)

remove_one() (
  local p name repo sha sub dir lic hash ch
  p="$(pin "$1")" || { echo "모르는 이름: $1" >&2; return 2; }
  IFS='|' read -r name repo sha sub dir lic hash <<< "$p"
  if [ ! -e "$SK/$dir" ]; then echo "없음: $SK/$dir"; return 0; fi
  if [ ! -f "$SK/$dir/.chagok-pin" ]; then echo "지우지 않음: $SK/$dir 는 이 스크립트가 설치한 것이 아닙니다(직접 지우세요)" >&2; return 1; fi
  if [ "$FORCE" -eq 0 ]; then
    if ! grep -q '^file ' "$SK/$dir/.chagok-pin"; then
      echo "지우지 않음: $SK/$dir 는 옛 버전으로 설치돼 파일 목록이 없어 손댔는지 알 수 없습니다. 필요한 파일을 옮긴 뒤 remove --force $name" >&2; return 1
    fi
    ch="$(changed_files "$SK/$dir")"
    if [ -n "$ch" ]; then
      echo "지우지 않음: $SK/$dir 에 설치 뒤 바뀌거나 추가·삭제된 파일이 있습니다: $(echo $ch)" >&2
      echo "             필요한 파일을 옮긴 뒤 remove --force $name" >&2; return 1
    fi
  fi
  rm -rf "${SK:?}/$dir"; echo "지움: $SK/$dir"
)

FORCE=0
case "${1:-check}" in
  check) check ;;
  install) shift; [ $# -ge 1 ] || { echo "install 뒤에 이름" >&2; exit 2; }; for n in "$@"; do install_one "$n"; done ;;
  remove) shift; [ "${1:-}" = --force ] && { FORCE=1; shift; }
    [ $# -ge 1 ] || { echo "remove 뒤에 이름" >&2; exit 2; }; for n in "$@"; do remove_one "$n"; done ;;
  -h|--help) sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//' ;;
  *) echo "모르는 명령: $1 (check·install·remove)" >&2; exit 2 ;;
esac
