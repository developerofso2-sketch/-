#!/bin/bash
# Two separate STARLINK processes talk over ENet on this machine (127.0.0.1 / LAN IP).
# Proves: discovery, handshake, version rejection, lobby, calibration, match traffic, reconnect.
# Does NOT prove real two-phone Wi-Fi behaviour - see docs/LAN_TEST_PROCEDURE.md.
cd "$(dirname "$0")/.."
G=${GODOT:-godot}
U=~/.local/share/godot/app_userdata/STARLINK
rm -f $U/selftest_*.log
$G --headless -- --net-test=host > /tmp/st_host.txt 2>&1 &
H=$!
sleep 2
$G --headless -- --net-test=client > /tmp/st_client.txt 2>&1 &
C=$!
wait $C; RC=$?
wait $H; RH=$?
$G --headless -- --net-test=host > /tmp/st_host2.txt 2>&1 &
H2=$!
sleep 2
timeout 30 $G --headless -- --net-test=badclient > /tmp/st_bad.txt 2>&1; RB=$?
kill $H2 2>/dev/null
grep -h "^\[" /tmp/st_host.txt /tmp/st_client.txt /tmp/st_bad.txt
echo "host=$RH client=$RC version_check=$RB"
[ $RH -eq 0 ] && [ $RC -eq 0 ] && [ $RB -eq 0 ]
