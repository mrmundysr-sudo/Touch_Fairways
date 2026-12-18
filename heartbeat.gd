extends Node
## Presentation only. Timing, target, and physics remain owned by Round.
signal tap_haptic(length_ms: int, strength: float)

const GALE := 1
const RECORD := 2
const SECOND_TAP := 0.15
const WARMUP := 0.34
const TEE_GAIN := 36.0
const PUTT_GAIN := 24.0
const AUDIO_CEILING_DB := -2.0
const RIM_ALPHA_LIMIT := 0.96

var enabled := true
var vibrating := true
var active_reason := 0
var after_contact := false
var pulse := 0.0
var player := AudioStreamPlayer.new()
var clips: Array[AudioStreamWAV] = []
var phase := 0.0
var dwell := 0.0
var key := ""
var spent := false

func _ready() -> void:
	add_child(player)
	clips.assign([_thump(61.0,0.123),_thump(48.0,0.112)])

func _thump(hz: float, seconds: float) -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var count := roundi(seconds * sound.mix_rate)
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	for i in count:
		var t := float(i) / sound.mix_rate
		var env := smoothstep(0.0,0.011,t) * pow(maxf(0.0,1.0-t/seconds),2.4)
		var phase_radians := TAU * hz * t * (1.0 - 1.1*t)
		var sample := env*(sin(phase_radians)*0.65 + sin(phase_radians*2.04)*0.25 + sin(phase_radians*3.02)*0.10)
		pcm.encode_s16(i*2,roundi(sample*26000.0))
	sound.data = pcm
	return sound

func reset() -> void:
	stop()
	key = ""
	spent = false

func stop() -> void:
	player.stop()
	active_reason = 0
	after_contact = false
	pulse = 0.0
	phase = 0.0
	dwell = 0.0

func handoff_to_putt(context_key: String) -> void:
	# Keep the beat position and any running thump; only the shot context changes.
	key = context_key
	active_reason = RECORD
	after_contact = false
	spent = true

func contact() -> bool:
	if active_reason == 0:
		return false
	after_contact = true
	# Keep all feedback in phase; duck audio under the strike without resetting it.
	player.volume_db = _volume(false,0)
	return true

func tick(dt: float, context_key: String, reason: int, armed: bool, sound_on: bool, linger_allowed: bool) -> void:
	if not enabled:
		stop()
		return
	if context_key != key and not after_contact:
		stop()
		key = context_key
		spent = false
	if after_contact:
		if not linger_allowed:
			stop()
			return
		if not sound_on:
			player.stop()
	elif reason == 0:
		var target_changed := active_reason != 0
		stop()
		if target_changed:
			spent = false
		return
	elif active_reason == 0:
		if spent:
			return
		dwell += dt
		if dwell < WARMUP and not armed:
			return
		active_reason = reason
		spent = true
		phase = 0.0
		_beat(0,armed,sound_on)
	if not after_contact and active_reason != reason:
		stop()
		return
	var period := 0.81 if armed or after_contact else 1.04
	var next := phase + dt
	if phase < SECOND_TAP and next >= SECOND_TAP and next < period:
		_beat(1,armed,sound_on and (not after_contact or linger_allowed))
	if next >= period:
		next = fmod(next,period)
		_beat(0,armed,sound_on and (not after_contact or linger_allowed))
	phase = next
	if not sound_on:
		player.stop()
	var since := phase if phase < SECOND_TAP else phase - SECOND_TAP
	var strength := 0.26 if armed or after_contact else 0.18
	pulse = minf(RIM_ALPHA_LIMIT,_gain() * strength) * (1.0 if phase < SECOND_TAP else 0.67) * pow(maxf(0.0,1.0-since/0.16),1.8)

func _gain() -> float:
	return PUTT_GAIN if active_reason == RECORD else TEE_GAIN

func _volume(armed: bool, which: int) -> float:
	var base_db := -34.0 if after_contact else (-26.0 if armed else -30.0)
	return minf(AUDIO_CEILING_DB, base_db - float(which)*2.0 + linear_to_db(_gain()))

func _beat(which: int, armed: bool, sound_on: bool) -> void:
	if sound_on and DisplayServer.get_name() != "headless":
		player.volume_db = _volume(armed,which)
		player.stream = clips[which]
		player.play()
	if vibrating:
		var base_length := 26 if which == 0 else 20
		var strength := 0.24 if armed or after_contact else 0.18
		tap_haptic.emit(base_length * (2 if active_reason == RECORD else 3),clampf(_gain() * strength * (1.0 if which == 0 else 0.74),0.0,1.0))

func paint(canvas: CanvasItem, bounds: Rect2) -> void:
	if pulse <= 0.0:
		return
	var rim := Color("#ffd798")
	var width := 2.30 * (2.0 if active_reason == RECORD else 3.0)
	for i in 3:
		var opacity := pulse * (1.0 - float(i) * 0.23)
		# Keep the thicker halo in the inset margin, away from meter and labels.
		canvas.draw_rect(bounds.grow(float(i) * width * 0.30),Color(rim,opacity),false,width,true)
