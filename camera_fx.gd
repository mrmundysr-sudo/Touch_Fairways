extends Node2D
## A local presentation overlay only. It never blocks input or steps Round.
signal flashed(kind: StringName)
signal react_now(outcome: StringName)

const DURATION := 0.16
const BRIGHT_HOLD := 0.04
const MIN_DARK := 0.38
var enabled := true
var shot_view := Rect2(19,187,288,198)
var preview_rect := Rect2()
var pending_kind: StringName
var pending_reaction: StringName
var delay := 0.0
var remaining := 0.0
var peak := 0.0
var since_flash := 10.0
var player := AudioStreamPlayer.new()

func _ready() -> void:
	z_index = 8
	add_child(player)
	player.volume_db = -9.0
	player.stream = shutter()

func shutter() -> AudioStreamWAV:
	return _mechanical([0.003,0.026,0.058],[1740.0,980.0,1330.0],0.125,31)

static func cup_rattle() -> AudioStreamWAV:
	return _mechanical([0.008,0.053,0.096,0.162],[760.0,490.0,993.0,610.0],0.25,89)

static func _mechanical(hits: Array, pitches: Array, duration: float, seed_value: int) -> AudioStreamWAV:
	var sample := AudioStreamWAV.new()
	sample.mix_rate = 22050
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	var data := PackedByteArray()
	var count := roundi(duration * sample.mix_rate)
	data.resize(count*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in count:
		var t := float(i) / sample.mix_rate
		var value := 0.0
		for k in hits.size():
			var elapsed: float = t - hits[k]
			if elapsed < 0.0 or elapsed > 0.075:
				continue
			var env := smoothstep(0.0,0.002,elapsed)*exp(-elapsed*(68.0+float(k)*8.0))
			value += (0.7*sin(TAU*float(pitches[k])*elapsed)+0.3*rng.randf_range(-1.0,1.0))*env/(1.0+float(k)*0.32)
		data.encode_s16(i*2,roundi(clampf(value,-1.0,1.0)*21800.0))
	sample.data = data
	return sample

func cancel() -> void:
	pending_kind = &""
	pending_reaction = &""
	preview_rect = Rect2()
	remaining = 0.0
	player.stop()
	queue_redraw()

func contact(opportunity: StringName, sound_on: bool) -> bool:
	cancel()
	if enabled and opportunity != &"" and since_flash >= MIN_DARK:
		_flash(opportunity,sound_on)
		return true
	return false

func preview(shot_rect: Rect2, sound_on: bool) -> bool:
	if not enabled or since_flash < MIN_DARK or not shot_rect.has_area():
		return false
	preview_rect = shot_rect
	_flash(&"preview",sound_on)
	return true

func result(kind: StringName, outcome: StringName, wait_seconds: float) -> void:
	if not enabled:
		react_now.emit(outcome)
		return
	pending_kind = kind
	pending_reaction = outcome
	delay = wait_seconds

func tick(dt: float, sound_on: bool) -> void:
	since_flash += dt
	if remaining > 0.0:
		remaining = maxf(0.0,remaining-dt)
		queue_redraw()
	if not sound_on and player.playing:
		player.stop()
	if pending_kind != &"":
		delay -= dt
		# Settlement flashes (celebration / near_miss) always fire so a make and a near miss feel different.
		# Contact and preview still respect the dark interval.
		var settlement := pending_kind in [&"celebration",&"near_miss"]
		if delay <= 0.0 and (settlement or since_flash >= MIN_DARK):
			var kind := pending_kind
			var outcome := pending_reaction
			pending_kind = &""
			pending_reaction = &""
			if enabled:
				_flash(kind,sound_on)
			react_now.emit(outcome)

func _flash(kind: StringName, sound_on: bool) -> void:
	# High peaks so the flash actually whites the screen. Near-miss is softer.
	peak = 0.98 if kind in [&"celebration",&"preview"] else 0.62 if kind == &"near_miss" else 0.78 if kind == &"close_chance" else 0.85
	remaining = DURATION
	since_flash = 0.0
	flashed.emit(kind)
	if sound_on and DisplayServer.get_name() != "headless":
		player.volume_db = -14.0 if kind == &"near_miss" else -9.0
		player.play()
	queue_redraw()

func _draw() -> void:
	if remaining > 0.0:
		var bounds := preview_rect if preview_rect.has_area() else get_viewport_rect()
		var opacity := peak * pow(clampf(remaining / (DURATION-BRIGHT_HOLD),0.0,1.0),1.35)
		draw_rect(bounds,Color(1.0,0.98,0.94,opacity))
