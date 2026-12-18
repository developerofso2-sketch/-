class_name Proj
extends RefCounted
## A projectile. Kinds: bolt, orb, heavy, needle, wave, missile, blade, rail, frag, laser, helix, turret, drone.

var id := 0
var kind := "bolt"
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var r := 4.0
var dmg := 5.0
var team := 0
var owner := 0
var col := 0            # ship index for colour (negative = drone palette)
var life := 2.5
var pierce := 0
var bounce := 0
var homing := 0.0
var curve := 0.0        # angular velocity rad/s
var sine := 0.0         # lateral wobble amplitude factor
var phase := 0.0
var slow := 0.0         # slows the target on hit
var ult := false        # fired by an ultimate (drawn differently)
var age := 0.0
var data := {}
var dead := false
var hit_ids := {}       # ships already hit by a piercing shot
