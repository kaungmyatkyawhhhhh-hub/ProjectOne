#!/usr/bin/env bash
# One command to save notes online (GitHub master) and on this PC. Never touches anybody else's files.
#   vault.sh put "message" file [file...]   save whole files
#   vault.sh line "note.md" "one line"      add ONE line on top of a shared log (lock, state, buffer); old lines fall off
#   vault.sh get file [file...]             fetch the newest online version to this PC
#   vault.sh show "note.md" [lines]         print the newest online version (first 15 lines)
# Old lines and versions stay in git: git log -p refs/vault/online -- "GYM ARC/Founder lock.md"
set -u
# the status settings make a commit here take 0.2 s instead of 12 (no search through loose files and pictures)
# lowSpeed: git stops after 20 s without data from GitHub, instead of hanging
git(){ command git -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=20 -c core.safecrlf=false -c status.showUntrackedFiles=no -c status.renames=false "$@"; }
cd "${VAULT:-$(dirname "$0")/../..}" && [ -d "GYM ARC" ] || { echo "STOP: run the copy in the vault, Roblox Playbook/Tools/vault.sh"; exit 1; }
R=refs/vault/online.$$; trap 'git update-ref -d $R 2>/dev/null; rm -f "${IDX:-}" "${TMPF:-}"' EXIT
TRAIL="Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>"
fetch(){ git fetch -q --no-tags origin "+refs/heads/master:$R"; }
blob(){ git rev-parse -q --verify "$1:$2" 2>/dev/null; }
keep(){ case "$1" in *"Founder lock.md") echo 8;; *"Current State.md") echo 8;; *"Patterns buffer.md") echo 40;; *) echo 0;; esac; }
limit(){ case "$1" in CLAUDE.md|*/CLAUDE.md) echo 1500;; Active-Projects.md) echo 400;; *"Founder lock.md"|*"Current State.md") echo 1500;; *"Patterns buffer.md") echo 3000;; *) echo 0;; esac; }
toolong(){ local l w; l=$(limit "$1"); w=$(wc -w < "$2"); [ "$l" -gt 0 ] && [ "$w" -gt "$l" ] && echo "STOP: $1 has $w words, limit $l. Shorten it; details go in a dated note."; }
mirror(){ # same content on this PC, only if nobody has unsaved changes in it here
  local f D=(); for f in "$@"; do git diff --quiet HEAD -- "$f" 2>/dev/null || { echo "this PC keeps its own unsaved copy of: $f"; continue; }
  mkdir -p "$(dirname "$f")"; git show "$NEW:$f" > "$f"; D+=("$f"); done; [ ${#D[@]} -eq 0 ] || pc "${D[@]}"; }
onlyhere(){ # is the version saved here unknown online? (27 Dec: get wiped a lesson that had never been pushed)
  local h; [ -z "${FORCE:-}" ] || return 1; h=$(blob HEAD "$1") || return 1; [ "$h" = "$(blob $R "$1")" ] && return 1
  cmp -s <(git show "HEAD:$1" | tr -d '\r') <(git show "$R:$1" | tr -d '\r') && return 1
  [ -z "$(git log -1 --format=%h --find-object="$h" $R -- "$1")" ]; }
pc(){ local i; for i in 1 2 3; do git add -- "$@" 2>/dev/null; git diff --quiet HEAD -- "$@" 2>/dev/null && return; git commit -q -m "$MSG" -- "$@" >/dev/null 2>&1 && return; sleep 1; done; echo "not saved in this PC's git (busy), online is fine: $*"; }
send(){ # path=blob ... on top of the newest online version
  IDX=$(mktemp -u); export GIT_INDEX_FILE="$IDX"; git read-tree "$P" || return 1
  local x; for x in "$@"; do printf '100644 %s\t%s\n' "${x##*=}" "${x%=*}"; done | git update-index --add --index-info || return 1
  local t; t=$(git write-tree); unset GIT_INDEX_FILE
  [ "$t" = "$(git rev-parse "$P^{tree}")" ] && { NEW=$P; return 0; }
  NEW=$(git commit-tree "$t" -p "$P" -m "$MSG" -m "$TRAIL"); git push -q origin "$NEW:refs/heads/master" 2>/dev/null; }
cmd=${1:-}; shift || true
case "$cmd" in
show) fetch && git show "$R:$1" | head -n "${2:-15}";;
get) fetch || exit 1; NEW=$R; MSG="Newest online version"; for f in "$@"; do blob $R "$f" >/dev/null || { echo "not online: $f"; continue; }; onlyhere "$f" && { echo "STOP: this PC has a saved version of $f that was never online; get would wipe it. Compare with: git diff HEAD $(git rev-parse $R) -- \"$f\", put both together and save, or FORCE=1."; continue; }; mirror "$f"; done;;
put) MSG=$1; shift
  for f in "$@"; do [ -f "$f" ] || { echo "STOP: no file $f"; exit 1; }; m=$(toolong "$f" "$f"); [ -n "$m" ] && { echo "$m"; exit 1; }; done
  # one git call for all files, not several per file
  mapfile -t H < <(printf '%s\n' "$@" | git hash-object -w --stdin-paths); [ ${#H[@]} -eq $# ] || { echo "STOP: could not read all files"; exit 1; }
  L=(); n=0; for f in "$@"; do L+=("$f=${H[$n]}"); n=$((n+1)); done
  for i in 1 2 3 4; do fetch || exit 1; P=$(git rev-parse $R); declare -A ON=() HERE=()
    while IFS=$'\t' read -r -d '' a f; do ON[$f]=${a##* }; done < <(git ls-tree -r -z "$P" -- "$@")
    while IFS=$'\t' read -r -d '' a f; do HERE[$f]=${a##* }; done < <(git ls-tree -r -z HEAD -- "$@")
    n=0; for f in "$@"; do on=${ON[$f]:-}; [ -n "$on" ] && [ "$on" != "${H[$n]}" ] && [ "$on" != "${HERE[$f]:-}" ] && [ -z "${FORCE:-}" ] && { echo "STOP: $f is newer online. Look with: vault.sh show \"$f\" 9999, put your change into it, then FORCE=1."; exit 1; }; n=$((n+1)); done
    send "${L[@]}" && { pc "$@"; echo "saved online: ${NEW:0:9}"; exit 0; }; done; echo "STOP: could not push after 4 tries"; exit 1;;
line) f=$1; t=$2; k=$(keep "$f"); [ "$k" -gt 0 ] || { echo "STOP: 'line' is only for the lock, state and buffer notes"; exit 1; }
  [ "$(wc -w <<<"$t")" -gt 120 ] && { echo "STOP: the line has over 120 words. Put details in a dated note."; exit 1; }
  MSG="$(basename "$f" .md): ${t:0:70}"; TMPF=$(mktemp)
  for i in 1 2 3 4; do fetch || exit 1; P=$(git rev-parse $R)
    git show "$P:$f" | tr -d '\r' | awk -v k="$k" -v t="$(sed 's/\\/\\\\/g' <<<"$t")" '/^<!-- log -->$/{print; print t; on=1; next} on&&NF{if(++n<k)print; next} !on{print}' > "$TMPF"
    grep -qF '<!-- log -->' "$TMPF" || { echo "STOP: $f has no '<!-- log -->' marker"; exit 1; }
    send "$f=$(git hash-object -w "$TMPF")" && { mirror "$f"; echo "saved online: ${NEW:0:9}"; exit 0; }; done; echo "STOP: could not push after 4 tries"; exit 1;;
*) sed -n '2,8p' "$0"; exit 1;;
esac
