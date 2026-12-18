extends Node2D
## A local presentation overlay only. It never blocks input or steps Round.
signal flashed(kind: StringName)
signal react_now(outcome: StringName)

const DURATION := 0.108
const MIN_DARK := 0.30
var enabled := true
var shot_view := Rect2(19,187,288,198)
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
	player.volume_db = -18.0
	player.stream = shutter()

func shutter() -> AudioStreamWAV:
	return _mechanical([0.004,0.019,0.044],[1460.0,780.0,1190.0],0.105,31)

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
	remaining = 0.0
	player.stop()
	queue_redraw()

func contact(opportunity: bool, sound_on: bool) -> void:
	cancel()
	if enabled and opportunity and since_flash >= MIN_DARK:
		_flash(&"chance",sound_on)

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
		if delay <= 0.0 and since_flash >= MIN_DARK:
			var kind := pending_kind
			var outcome := pending_reaction
			pending_kind = &""
			pending_reaction = &""
			if enabled:
				_flash(kind,sound_on)
			react_now.emit(outcome)

func _flash(kind: StringName, sound_on: bool) -> void:
	peak = 0.44 if kind == &"celebration" else 0.17 if kind == &"near_miss" else 0.28
	remaining = DURATION
	since_flash = 0.0
	flashed.emit(kind)
	if sound_on and DisplayServer.get_name() != "headless":
		player.volume_db = -23.0 if kind == &"near_miss" else -18.0
		player.play()
	queue_redraw()

func _draw() -> void:
	if remaining > 0.0:
		var opacity := peak * pow(remaining / DURATION,1.9)
		draw_rect(shot_view,Color(1.0,0.962,0.86,opacity))
