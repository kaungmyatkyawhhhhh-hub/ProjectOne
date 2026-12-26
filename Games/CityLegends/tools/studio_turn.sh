#!/bin/sh
# (26 Dec 2026) One Studio, several sessions: whose turn is it? Two sessions kept stopping each other's Play.
#   sh tools/studio_turn.sh take <name> <minutes> "<what for>"   waits in line, takes the turn, then ends.
#        Start it as a BACKGROUND command: it wakes your session when the Studio is yours. Again with the same name = more time (not while others wait).
#   sh tools/studio_turn.sh free <name>      done: the next in line gets it (Play stopped, test parts out)
#   sh tools/studio_turn.sh show             who has it, until when, who waits
# Needed for start_stop_play, screen_capture, tests in a running Play and save_place. Not for files or reading in Edit.
# A turn is 30 minutes at most and ends by itself, so a session that stopped never blocks the others. Waiting times: build/studio_turn/log.txt
D=$(cd "$(dirname "$0")/.." && pwd)/build/studio_turn
mkdir -p "$D/line"
now() { date +%s; }
left() { # seconds left of the turn, 0 = free
	[ -f "$D/turn/until" ] && t=$(( $(cat "$D/turn/until" 2>/dev/null || echo 0) - $(now) )) || t=0
	[ "$t" -gt 0 ] && echo "$t" || echo 0
}
put() { echo "$1" > "$D/turn/name"; echo "$3" > "$D/turn/what"; echo $(( $(now) + $2 * 60 )) > "$D/turn/until"; }
note() { echo "$(date "+%F %T") $*" >> "$D/log.txt"; }
case "$1" in
take)
	[ -n "$2" ] && [ "$3" -gt 0 ] 2>/dev/null || { echo "use: take <name> <minutes> \"<what for>\""; exit 2; }
	m=$3; [ "$m" -gt 30 ] && { m=30; echo "a turn is at most 30 minutes: you get 30, not $3"; }
	if [ "$(left)" -gt 0 ] && [ "$(cat "$D/turn/name")" = "$2" ]; then
		if [ -n "$(ls "$D/line")" ]; then echo "others wait: finish in your $(( ($(left) + 59) / 60 )) minutes, then free it and get in line again"; exit 1; fi
		put "$2" "$m" "$4"; note "take  $2 $m min more"; echo "still your turn, $m minutes"; exit 0
	fi
	me="$D/line/$(now)_$$_$2"; : > "$me"; trap 'rm -f "$me"' EXIT; trap 'exit 1' INT TERM
	t0=$(now); note "take  $2 $m min"
	stop=$(( t0 + ${STUDIO_WAIT:-3000} ))
	while [ "$(now)" -lt "$stop" ]; do
		touch "$me"
		find "$D/line" -type f -mmin +1 -delete 2>/dev/null # (somebody who stopped waiting)
		if [ "$(ls "$D/line" | sort -n | head -1)" = "$(basename "$me")" ] && [ "$(left)" -eq 0 ]; then
			[ -d "$D/turn" ] && [ -f "$D/turn/until" ] && rm -rf "$D/turn"
			if mkdir "$D/turn" 2>/dev/null; then put "$2" "$m" "$4"; note "start $2 $m min, waited $(( ($(now) - t0 + 30) / 60 )) min"; echo "YOUR TURN in Studio, $m minutes. When done: sh tools/studio_turn.sh free $2"; exit 0; fi
		fi
		sleep "${STUDIO_BEAT:-10}" # (well under the minute after which a line entry is thrown out)
	done
	echo "still not free: $(sh "$0" show)"; exit 1 ;;
free)
	if [ "$(cat "$D/turn/name" 2>/dev/null)" = "$2" ]; then rm -rf "$D/turn"; note "free  $2"; echo "free"; else echo "not your turn: $(sh "$0" show)"; fi ;;
show)
	l=$(left)
	if [ "$l" -gt 0 ]; then echo "$(cat "$D/turn/name"): $(cat "$D/turn/what"), $(( (l + 59) / 60 )) more minutes"; else echo "free"; fi
	ls "$D/line" | sort -n | sed 's/^[0-9]*_[0-9]*_/waits: /' ;;
*) sed -n 2,8p "$0" ;;
esac
