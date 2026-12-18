extends Node
## Presentation only. Timing, target, and physics remain owned by Round.
signal tap_haptic(length_ms: int, strength: float)

const GALE := 1
const RECORD := 2
const SECOND_TAP := 0.15
const MAX_CUE := 7.0
const WARMUP := 0.34
const INTENSITY := 6.0
const RIM_ALPHA_LIMIT := 0.96

var enabled := true
var vibrating := true
var active_reason := 0
var after_contact := false
var pulse := 0.0
var player := AudioStreamPlayer.new()
var clips: Array[AudioStreamWAV] = []
var phase := 0.0
var age := 0.0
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
	age = 0.0

func contact() -> bool:
	if active_reason == 0:
		return false
	after_contact = true
	pulse = 0.0
	# No haptic can be scheduled after this point. Attenuate any thump in progress.
	player.volume_db = -35.0 + linear_to_db(INTENSITY)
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
		if not sound_on or not linger_allowed:
			player.stop()
	elif reason == 0:
		stop()
		return
	elif active_reason == 0:
		if spent:
			return
		dwell += dt
		if dwell < WARMUP and not armed:
			return
		active_reason = reason
		spent = true
		age = 0.0
		phase = 0.0
		_beat(0,armed,sound_on)
	if not after_contact and active_reason != reason:
		stop()
		return
	var period := 0.81 if armed and not after_contact else 1.04
	var next := phase + dt
	if phase < SECOND_TAP and next >= SECOND_TAP and next < period:
		_beat(1,armed,sound_on and (not after_contact or linger_allowed))
	if next >= period:
		next = fmod(next,period)
		_beat(0,armed,sound_on and (not after_contact or linger_allowed))
	phase = next
	age += dt
	if age > MAX_CUE and not after_contact:
		stop()
		return
	if not sound_on:
		player.stop()
	var since := phase if phase < SECOND_TAP else phase - SECOND_TAP
	var strength := 0.26 if armed else 0.18
	pulse = 0.0 if after_contact else minf(RIM_ALPHA_LIMIT,INTENSITY * strength) * (1.0 if phase < SECOND_TAP else 0.67) * pow(maxf(0.0,1.0-since/0.16),1.8)

func _beat(which: int, armed: bool, sound_on: bool) -> void:
	if sound_on and DisplayServer.get_name() != "headless":
		player.volume_db = (-36.5 if after_contact else (-26.0 if armed else -30.0)) - float(which)*2.0 + linear_to_db(INTENSITY)
		player.stream = clips[which]
		player.play()
	if not after_contact and vibrating:
		var strength := 0.24 if armed else 0.18
		tap_haptic.emit(13 if which == 0 else 10,clampf(INTENSITY * strength * (1.0 if which == 0 else 0.74),0.0,1.0))

func paint(canvas: CanvasItem, bounds: Rect2) -> void:
	if pulse <= 0.0:
		return
	var rim := Color("#ffd798")
	for i in 3:
		var opacity := pulse * (1.0 - float(i) * 0.23)
		canvas.draw_rect(bounds.grow(float(i) * 1.35),Color(rim,opacity),false,1.15,true)
