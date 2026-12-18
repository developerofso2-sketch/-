#!/bin/bash
# Two separate STARLINK processes talk over ENet on this machine (127.0.0.1 / LAN IP), each with its own save.
# Proves: discovery, handshake, version rejection, lobby + ship selection sync, calibration, match traffic,
# disconnect + reconnect, ranked result handshake (+25 / -15 exactly once), persistence after a restart.
# Does NOT prove real two-phone Wi-Fi behaviour - see docs/LAN_TEST_PROCEDURE.md.
cd "$(dirname "$0")/.."
G=${GODOT:-godot}
U=~/.local/share/godot/app_userdata/STARLINK
HS=$U/test_host_save.json; CS=$U/test_client_save.json
rm -f $HS $CS
STARLINK_SAVE=$HS $G --headless -- --net-test=host > /tmp/st_host.txt 2>&1 &
H=$!
sleep 2
STARLINK_SAVE=$CS $G --headless -- --net-test=client > /tmp/st_client.txt 2>&1 &
C=$!
wait $C; RC=$?
wait $H; RH=$?
# restart both "phones" and read the rating back from disk
STARLINK_SAVE=$HS $G --headless -- --rank-check=125 > /tmp/st_rk1.txt 2>&1; RK1=$?
STARLINK_SAVE=$CS $G --headless -- --rank-check=85 > /tmp/st_rk2.txt 2>&1; RK2=$?
STARLINK_SAVE=$U/test_host2.json $G --headless -- --net-test=host > /tmp/st_host2.txt 2>&1 &
H2=$!
sleep 2
STARLINK_SAVE=$U/test_bad.json timeout 30 $G --headless -- --net-test=badclient > /tmp/st_bad.txt 2>&1; RB=$?
kill $H2 2>/dev/null
grep -h "^\[" /tmp/st_host.txt /tmp/st_client.txt /tmp/st_bad.txt
grep -h "RANK CHECK" /tmp/st_rk1.txt /tmp/st_rk2.txt
echo "host=$RH client=$RC restart_host=$RK1 restart_client=$RK2 version_check=$RB"
[ $RH -eq 0 ] && [ $RC -eq 0 ] && [ $RB -eq 0 ] && [ $RK1 -eq 0 ] && [ $RK2 -eq 0 ]
