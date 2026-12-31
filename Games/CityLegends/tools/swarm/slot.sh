#!/bin/sh
# One queue for heavy jobs (Blender, big Python): at most 2 run at the same time on this PC (32 GB, Studio open next to it).
#   sh tools/swarm/slot.sh <command and its arguments>      waits for its turn, runs, gives the place back. First come, first served
#   QUICK=1 sh tools/swarm/slot.sh <command>              under about a minute: own lane. Picture checks (upload_check.py) take it by themselves
#   sh tools/swarm/slot.sh show                             who holds a place, who waits
# A holder or waiter that is gone is passed over. SLOTS=2 sh tools/swarm/slot.sh ... for fewer places.
home="${SLOT_HOME:-$(cd "$(dirname "$0")/../.." && pwd)/build/swarm/slots}"
n="${SLOTS:-2}" # (31 Dec: 4 beside a 21 GB Studio took the PC down)
# (28 Dec) short jobs do not stand behind hour-long renders: a picture check, or QUICK=1 for anything under about a minute, has a lane of its own with one place
# It also takes a normal place that stands empty while nobody waits for one (28 Dec: 22 short jobs waited next to a free place)
main=""
case "$QUICK $*" in 1*|*"tools/upload_check.py "*) [ "$1" = show ] || { main="$home"; many="$n"; home="$home.quick"; n=1; } ;; esac
line="$home.wait"
mkdir -p "$home" "$line"
if [ "$1" = show ]; then
	for d in "$home"/*/; do [ -f "$d/who" ] && echo "$(basename "$d"): $(cat "$d/who")"; done
	for t in "$line"/*; do [ -f "$t" ] && kill -0 "${t##*-}" 2>/dev/null && echo "waits: $(cat "$t")"; done
	[ -f "$home.quick/1/who" ] && echo "quick lane: $(cat "$home.quick/1/who")"
	for t in "$home.quick.wait"/*; do [ -f "$t" ] && kill -0 "${t##*-}" 2>/dev/null && echo "quick lane waits: $(cat "$t")"; done
	exit 0
fi
mine=""
what="$*"
ticket="$line/$(date +%s%N)-$$"
echo "$$ $(date +%H:%M) $*" | cut -c1-200 > "$ticket"
trap 'rm -f "$ticket"; [ -n "$mine" ] && rm -f "$mine/who" && rmdir "$mine"' EXIT
trap 'exit 130' INT TERM HUP
first() { # nobody alive came before me
	for t in "$line"/*; do
		[ "$t" = "$ticket" ] && return 0
		[ -f "$t" ] || continue
		kill -0 "${t##*-}" 2>/dev/null && return 1
		rm -f "$t"
	done
	return 0
}
take() { # take <folder> <places>: the first free place there, or nothing
	i=1
	while [ "$i" -le "$2" ]; do
		d="$1/$i"
		if mkdir "$d" 2>/dev/null; then
			echo "$$ $(date +%H:%M) $what" | cut -c1-200 > "$d/who"
			mine="$d"
			return
		fi
		pid="$(cut -d' ' -f1 "$d/who" 2>/dev/null)"
		if [ -n "$pid" ] && ! kill -0 "$pid" 2>/dev/null; then
			rm -f "$d/who"; rmdir "$d" 2>/dev/null
			continue
		fi
		i=$((i + 1))
	done
}
calm() { # nobody alive waits for a normal place
	for t in "$main.wait"/*; do [ -f "$t" ] && kill -0 "${t##*-}" 2>/dev/null && return 1; done
	return 0
}
waited=0
while [ -z "$mine" ]; do
	first && take "$home" "$n"
	[ -z "$mine" ] && [ -n "$main" ] && calm && take "$main" "$many"
	[ -n "$mine" ] && break
	[ "$waited" = 0 ] && echo "waiting for my turn (3D queue)"
	waited=$((waited + 3))
	sleep 3
done
rm -f "$ticket"
[ "$waited" -gt 0 ] && echo "waited about $waited s"
"$@"
