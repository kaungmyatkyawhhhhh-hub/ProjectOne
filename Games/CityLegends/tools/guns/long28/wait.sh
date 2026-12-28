#!/bin/sh
# wait.sh <log>: waits at most 170 s for the end of a job
for i in $(seq 17); do grep -q -E "JOBDONE|Traceback|Error" "$1" && break; sleep 10; done; grep -v -E "^(Fra|Blender|Read|Saved| Time|$)|INFO|Info" "$1" | cut -c1-600 | tail -30
