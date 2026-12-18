#!/bin/bash
# Two STARLINK processes play an ONLINE room-code match through the STARLINK server (Cloudflare Worker).
# Default: a local `wrangler dev` server on :8787 (started here if not running). SERVER=https://... tests the real one.
cd "$(dirname "$0")/.."
G=${GODOT:-godot}
SERVER=${SERVER:-http://127.0.0.1:8787}
if [ "$SERVER" = "http://127.0.0.1:8787" ] && ! curl -s $SERVER/ >/dev/null; then
  (cd server && npx wrangler dev --port 8787 > /tmp/wrangler_test.log 2>&1 &)
  for i in $(seq 1 40); do curl -s $SERVER/ >/dev/null && break; sleep 1; done
fi
U=~/.local/share/godot/app_userdata/STARLINK
HS=$U/otest_host.json; CS=$U/otest_client.json
rm -f $HS $CS
CODE=T$(head -c 64 /dev/urandom | tr -dc 'A-HJ-NP-Z2-9' | head -c 4)
export STARLINK_SERVER=$SERVER STARLINK_CODE=$CODE STARLINK_LADDER=test
STARLINK_SAVE=$HS $G --headless -- --net-test=ohost > /tmp/ot_host.txt 2>&1 &
H=$!
sleep 3
STARLINK_SAVE=$CS $G --headless -- --net-test=oclient > /tmp/ot_client.txt 2>&1 &
C=$!
wait $C; RC=$?
wait $H; RH=$?
grep -h "^\[" /tmp/ot_host.txt /tmp/ot_client.txt
echo "online host=$RH client=$RC room=$CODE server=$SERVER"
[ $RH -eq 0 ] && [ $RC -eq 0 ]
