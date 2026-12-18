#!/bin/bash
# Matchmaking end-to-end: N separate STARLINK processes press PLAY in the ONLINE screen, the server queue
# matches them, they join the room, play, and the online ladder counts the result once.
#   tests/mm_test.sh duel   (2 processes)      tests/mm_test.sh team   (4 processes, 2v2)
# SERVER=https://... uses the real server (tests always play on the separate "test" ladder / queue).
cd "$(dirname "$0")/.."
G=${GODOT:-godot}
MODE=${1:-duel}
N=2; [ "$MODE" = "team" ] && N=4; [ "$MODE" = "capture" ] && N=4
SERVER=${SERVER:-http://127.0.0.1:8787}
if [ "$SERVER" = "http://127.0.0.1:8787" ] && ! curl -s $SERVER/ >/dev/null; then
  (cd server && npx wrangler dev --port 8787 > /tmp/wrangler_test.log 2>&1 &)
  for i in $(seq 1 40); do curl -s $SERVER/ >/dev/null && break; sleep 1; done
fi
U=~/.local/share/godot/app_userdata/STARLINK
export STARLINK_SERVER=$SERVER STARLINK_LADDER=test
PIDS=()
for i in $(seq 0 $((N-1))); do
  rm -f $U/mm_$i.json
  STARLINK_SAVE=$U/mm_$i.json $G --headless -- --net-test=mm:$MODE:$i > /tmp/mm_$i.txt 2>&1 &
  PIDS+=($!)
  sleep 0.7
done
RC=0
for p in "${PIDS[@]}"; do wait $p || RC=1; done
for i in $(seq 0 $((N-1))); do grep -h "^\[" /tmp/mm_$i.txt; done
echo "matchmaking $MODE: $([ $RC -eq 0 ] && echo PASS || echo FAIL) ($N players, server $SERVER)"
exit $RC
