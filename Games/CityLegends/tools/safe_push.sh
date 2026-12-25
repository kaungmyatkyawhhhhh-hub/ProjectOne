#!/bin/sh
# safe_push.sh: push master while helpers have files open (24 Dec 2026).
# Why: a plain `git merge origin/master` with uncommitted files makes a hidden stash and RESETS the folder when it fails halfway.
# On 24 Dec at 19:58 that put older copies over 12 files that helpers were editing (all got back from the dangling stash commit).
# Here the merge is made inside git (merge-tree) and the folder is only moved forward (--ff-only): a file somebody is editing is
# never written, and if a changed file is in the way git stops before it touches anything.
#   sh tools/safe_push.sh        (commit your own files by exact path first)
cd "$(git rev-parse --show-toplevel)" || exit 1
for i in 1 2 3; do
	timeout 40 git fetch -q origin master || exit 1
	if ! git merge-base --is-ancestor origin/master HEAD; then
		tree=$(git merge-tree --write-tree HEAD origin/master) || { echo "CONFLICT: merge by hand"; echo "$tree" | tail -5; exit 1; }
		c=$(git commit-tree "$tree" -p HEAD -p origin/master -m "Merge origin/master")
		timeout 50 git -c merge.autostash=false merge --ff-only -q "$c" || { echo "a changed file is in the way: nothing was touched"; exit 1; }
	fi
	# Rules files stay short (owner, 26 Dec 2026): one grew to 38,000 words, read in every session.
	for f in CLAUDE.md "GYM ARC/CLAUDE.md" Games/CityLegends/CLAUDE.md Games/LegendsTD/CLAUDE.md; do
		n=$(git show "HEAD:$f" 2>/dev/null | wc -w)
		[ "$n" -gt 1500 ] && { echo "NOT PUSHED: $f has $n words, the limit is 1500. Move details to a dated note, replace old lines instead of adding."; exit 1; }
	done
	timeout 50 git push -q origin HEAD:master && { echo "pushed $(git rev-parse --short HEAD)"; exit 0; }
done
echo "not pushed"; exit 1
