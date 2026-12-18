#!/bin/bash
# Friends' room (room code, 2v2 Territory Control): host + one friend over the STARLINK server, two bots fill
# the empty seats, the match is unranked. SERVER=https://... tests the real server.
cd "$(dirname "$0")/.."
G=${GODOT:-godot}
SERVER=${SERVER:-http://127.0.0.1:8787}
U=~/.local/share/godot/app_userdata/STARLINK
CODE=F$(head -c 64 /dev/urandom | tr -dc 'A-HJ-NP-Z2-9' | head -c 4)
export STARLINK_SERVER=$SERVER STARLINK_CODE=$CODE STARLINK_LADDER=test
rm -f $U/f_host.json $U/f_guest.json
STARLINK_SAVE=$U/f_host.json $G --headless -- --net-test=fhost > /tmp/f_host.txt 2>&1 &
H=$!
sleep 2.5
STARLINK_SAVE=$U/f_guest.json $G --headless -- --net-test=fguest > /tmp/f_guest.txt 2>&1 &
C=$!
wait $C; RC=$?
wait $H; RH=$?
grep -h "^\[" /tmp/f_host.txt /tmp/f_guest.txt
echo "friends room: $([ $RH -eq 0 ] && [ $RC -eq 0 ] && echo PASS || echo FAIL) room=$CODE server=$SERVER"
[ $RH -eq 0 ] && [ $RC -eq 0 ]
