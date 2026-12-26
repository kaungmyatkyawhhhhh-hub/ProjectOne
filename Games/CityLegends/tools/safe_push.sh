#!/bin/sh
# safe_push.sh: push master while helpers have files open (24 Dec 2026).
# Why: a plain `git merge origin/master` with uncommitted files makes a hidden stash and RESETS the folder when it fails halfway.
# On 24 Dec at 19:58 that put older copies over 12 files that helpers were editing (all got back from the dangling stash commit).
# Here the merge is made inside git (merge-tree) and the folder is only moved forward (--ff-only): a file somebody is editing is
# never written, and if a changed file is in the way git stops before it touches anything.
#   sh tools/safe_push.sh        (commit your own files by exact path first)
cd "$(git rev-parse --show-toplevel)" || exit 1
t0=$(date +%s); step() { t=$(date +%s); echo "$1 $((t - t0)) s"; t0=$t; }
# No fixed time limits: one cut off a big push that was still moving. Git itself stops after 20 s without data.
net() { git -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=20 "$@"; }
for i in 1 2 3; do
	net fetch -q origin master || { step "NOT PUSHED: fetch failed after"; exit 1; }
	step fetched
	if ! git merge-base --is-ancestor origin/master HEAD; then
		# (before the merge is made: whoever holds the lock may be committing)
		n=0; while [ -e "$(git rev-parse --git-path index.lock)" ] && [ $n -lt 20 ]; do sleep 1; n=$((n + 1)); done
		[ $n -gt 0 ] && step "waited for another git command"
		was=$(git rev-parse HEAD) # (one fixed commit: with HEAD twice, a commit made in between would be undone by the merge)
		tree=$(git merge-tree --write-tree "$was" origin/master) || { echo "CONFLICT: merge by hand"; echo "$tree" | tail -5; exit 1; }
		c=$(git commit-tree "$tree" -p "$was" -p origin/master -m "Merge origin/master")
		if ! says=$(git -c merge.autostash=false merge --ff-only -q "$c" 2>&1); then
			[ "$(git rev-parse HEAD)" != "$was" ] && { step "somebody committed meanwhile, again"; continue; }
			echo "NOT PUSHED, the merge failed. Git says:"; echo "$says"
			echo "(Never stash or reset here. A changed file in the way: wait until its session has committed it, then run this again.)"; exit 1
		fi
		step merged
	fi
	# Rules files stay short (owner, 26 Dec 2026): one grew to 38,000 words, read in every session.
	for f in CLAUDE.md "GYM ARC/CLAUDE.md" Games/CityLegends/CLAUDE.md Games/LegendsTD/CLAUDE.md; do
		n=$(git show "HEAD:$f" 2>/dev/null | wc -w)
		[ "$n" -gt 1500 ] && { echo "NOT PUSHED: $f has $n words, the limit is 1500. Move details to a dated note, replace old lines instead of adding."; exit 1; }
	done
	net push -q origin HEAD:master && { step "pushed $(git rev-parse --short HEAD)"; exit 0; }
	step "push failed after"
done
echo "not pushed"; exit 1
