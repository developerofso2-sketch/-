#!/bin/bash
# LAN lobby -> 2 VS 2 room: a host and two phones on the same network (ENet), a Normal bot in the free seat.
cd "$(dirname "$0")/.."
G=${GODOT:-godot}
U=~/.local/share/godot/app_userdata/STARLINK
rm -f $U/l_*.json
STARLINK_SAVE=$U/l_host.json $G --headless -- --net-test=lhost > /tmp/l_host.txt 2>&1 &
H=$!
sleep 2
STARLINK_SAVE=$U/l_c1.json $G --headless -- --net-test=lclient1 > /tmp/l_c1.txt 2>&1 &
A=$!
sleep 3
STARLINK_SAVE=$U/l_c2.json $G --headless -- --net-test=lclient2 > /tmp/l_c2.txt 2>&1 &
B=$!
wait $A; RA=$?; wait $B; RB=$?; wait $H; RH=$?
grep -h "^\[" /tmp/l_host.txt /tmp/l_c1.txt /tmp/l_c2.txt
echo "LAN 2v2: $([ $RH -eq 0 ] && [ $RA -eq 0 ] && [ $RB -eq 0 ] && echo PASS || echo FAIL)"
[ $RH -eq 0 ] && [ $RA -eq 0 ] && [ $RB -eq 0 ]
