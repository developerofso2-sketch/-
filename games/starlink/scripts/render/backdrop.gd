class_name Backdrop
## Pre-rendered soft backgrounds (gradient sky, nebula glow, distant planets) baked once into a small texture
## and drawn as a single scaled quad. Cheap on mobile GPUs (no overdraw from dozens of big circles).

static var _cache := {}

## per arena: [top, bottom, glow A, glow B, planet colour, accent for dots]
const PAL := [
	[Color("#2b1263"), Color("#0e1446"), Color("#7a3cff"), Color("#2fd0ff"), Color("#5b2fb0"), Color("#3ee6ff")],   # deep space
	[Color("#4a0f66"), Color("#1c0b45"), Color("#ff3fa8"), Color("#a64dff"), Color("#c23a9c"), Color("#ff7ad9")],   # nebula
	[Color("#3a1650"), Color("#24102e"), Color("#ff8a4d"), Color("#b04dff"), Color("#7a4a3a"), Color("#ffc46b")],   # asteroids
	[Color("#103a6b"), Color("#1a0b45"), Color("#2fe0ff"), Color("#6a4dff"), Color("#2a8fc4"), Color("#7af0ff")],   # orbit
	[Color("#2a1f5c"), Color("#120d2e"), Color("#ffc93d"), Color("#7a4dff"), Color("#4a3f7a"), Color("#ffe07a")],   # station
	[Color("#120826"), Color("#030208"), Color("#7d5fff"), Color("#3a1f7a"), Color("#1e1240"), Color("#a48cff")],   # void
	[Color("#3d1680"), Color("#1a0b4a"), Color("#ff3fa8"), Color("#3ee6ff"), Color("#6a2fc0"), Color("#ff7ad9")],   # menu
]

static func palette(i: int) -> Array:
	return PAL[clampi(i, 0, PAL.size() - 1)]

static func texture(i: int, quality_high := true) -> ImageTexture:
	var key := "%d_%s" % [i, quality_high]
	if _cache.has(key): return _cache[key]
	var w := 96 if quality_high else 64
	var h := 208 if quality_high else 138
	var p := palette(i)
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242 + i * 17
	var blobs := []
	for k in 6:
		blobs.append([Vector2(rng.randf_range(0.0, 1.0) * w, rng.randf_range(0.0, 1.0) * h), rng.randf_range(0.18, 0.42) * w, p[2] if k % 2 == 0 else p[3], rng.randf_range(0.10, 0.22)])
	var planets := []
	for k in 2:
		planets.append([Vector2(rng.randf_range(0.15, 0.85) * w, (0.2 + 0.55 * k + rng.randf_range(-0.08, 0.08)) * h), rng.randf_range(0.08, 0.2) * w])
	for y in h:
		var fy := float(y) / (h - 1)
		var base: Color = p[0].lerp(p[1], fy)
		for x in w:
			var c := base
			var pos := Vector2(x, y)
			for b in blobs:
				var d: float = pos.distance_to(b[0]) / b[1]
				if d < 1.0:
					var k: float = (1.0 - d * d)
					c = c.lerp(b[2], k * k * b[3])
			for pl in planets:
				var dist: float = pos.distance_to(pl[0])
				var d2: float = dist / pl[1]
				if d2 < 1.3:
					# soft anti-aliased disc (1.5 texel edge) + rim glow outside
					var inside := clampf((pl[1] - dist) / 1.5 + 0.5, 0.0, 1.0)
					var rim := clampf((1.3 - d2) / 0.3, 0.0, 1.0) * (1.0 - inside)
					c = c.lerp(p[5], rim * rim * 0.45)
					var light := clampf(1.0 - pos.distance_to(pl[0] + Vector2(-0.35, -0.35) * pl[1]) / (pl[1] * 1.4), 0.0, 1.0)
					c = c.lerp(p[4].lerp(Color.WHITE, light * 0.25), (0.55 + 0.25 * light) * inside)
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex
