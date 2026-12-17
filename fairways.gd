extends Node2D
const Round = preload("res://round.gd")
const Ink := Color("#071b22")
const Paper := Color("#f8f2d5")
const Mint := Color("#a5e8ad")
const Light := Color("#8eacac")
const Yellow := Color("#ffe484")
const Pool := Color("#0c2a33")
const Track := Rect2(498,74,426,456)
const View := Rect2(37,222,433,169)
const SwingButton := Rect2(248,448,222,51)
const ClubButton := Rect2(37,448,195,51)
const SoundButton := Rect2(796,34,128,24)
const Meter := Rect2(37,413,433,18)
const Scale := Vector2(1.60,0.82)
const WorldOrigin := Vector2(711,105)
var g = Round.new()
var font: Font = ThemeDB.fallback_font
var stage := Node2D.new()
var clock := 0.0
var footsteps := AudioStreamPlayer.new()
var sounds := {}
var capture_at := -1.0
var capture_path := ""
var save_paused := false

func _ready() -> void:
	stage.z_index = -1
	add_child(stage)
	stage.draw.connect(_scenery)
	add_child(footsteps)
	footsteps.volume_db = -9.0
	sounds = {"strike": _tone(490,0.095,0.41), "land": _tone(153,0.100,0.28),
		"water": _tone(96,0.24,0.32),"cup": _tone(783,0.45,0.11)}
	g.changed.connect(func(): stage.queue_redraw())
	g.contact.connect(func(): _play("strike"))
	g.event.connect(func(e):
		_play(e)
		if e == "cup" and g.state == Round.ROUND_DONE:
			_save_best())
	var cfg := ConfigFile.new()
	if cfg.load("user://fairways.cfg") == OK:
		g.best = int(cfg.get_value("prefs","best",0))
		g.muted = bool(cfg.get_value("prefs","muted",false))
	g.begin()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			capture_path = arg.trim_prefix("--capture=")
			capture_at = 0.9

func _process(dt: float) -> void:
	clock += dt
	g.step(minf(dt,0.05))
	queue_redraw()
	if capture_at > 0.0 and clock > capture_at:
		capture_at = -1.0
		_capture()

func _capture() -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(capture_path)
	get_tree().quit()

func _tone(hz: float, duration: float, grit: float) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 323
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var data := PackedByteArray()
	var count := int(duration*wave.mix_rate)
	data.resize(count*2)
	for i in range(count):
		var time := float(i)/wave.mix_rate
		var env := minf(1,time*300.0)*pow(1.0-time/duration,2)
		var signal_value := (0.50*sin(TAU*hz*time*(1.0-0.24*time/duration)) + rng.randf_range(-grit,grit))*env
		data.encode_s16(i*2,int(clampf(signal_value,-1,1)*32767))
	wave.data = data
	return wave

func _play(key: String) -> void:
	if not g.muted and sounds.has(key):
		footsteps.stream = sounds[key]
		footsteps.play()

func _save_best() -> void:
	var total := 0
	for s: int in g.scores:
		total += s
	if g.best == 0 or total < g.best:
		g.best = total
	_prefs()

func _prefs() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("prefs","best",g.best)
	cfg.set_value("prefs","muted",g.muted)
	cfg.save("user://fairways.cfg")

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and event.index == 0:
		tap(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tap(event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE, KEY_ENTER: g.swing_button()
			KEY_C: g.cycle_club()
			KEY_LEFT: g.rotate_aim(-0.065)
			KEY_RIGHT: g.rotate_aim(0.065)
			KEY_ESCAPE:
				if g.state == Round.METER:
					g.state = Round.AIM
					g.message = "Swing cancelled. Aim and try again."

func tap(point: Vector2) -> void:
	if SoundButton.grow(7).has_point(point):
		g.muted = not g.muted
		_prefs()
	elif SwingButton.grow(2).has_point(point):
		g.swing_button()
	elif ClubButton.has_point(point):
		g.cycle_club()
	elif g.state == Round.METER and Meter.grow(9).has_point(point):
		g.swing_button()
	elif Track.has_point(point):
		g.set_aim((point-WorldOrigin)/Scale)

func world(p: Vector2) -> Vector2:
	return WorldOrigin+p*Scale

func text(where: Vector2, s: String, size: int, tint: Color = Paper) -> void:
	draw_string(font,where,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

func right(where: Vector2,s: String,size: int,tint: Color = Paper) -> void:
	text(where-Vector2(font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x,0),s,size,tint)

func panel(n: CanvasItem, r: Rect2, fill: Color, edge: Color, cr: int = 12) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(cr)
	n.draw_style_box(style,r)

func framed(n: CanvasItem, r: Rect2, fill: Color) -> void:
	panel(n,r,fill,Color("#395557"))

func ellipse(n: CanvasItem, at: Vector2, radius: Vector2, tint: Color, jitter: float = 0.0) -> void:
	var ring := PackedVector2Array()
	for i in range(40):
		var a := TAU*float(i)/40
		var warp := 1 + jitter*(sin(a*3+0.53)*0.6 + cos(a*5)*0.4)
		ring.append(at+Vector2(cos(a),sin(a))*radius*warp)
	n.draw_colored_polygon(ring,tint)

func _scenery() -> void:
	stage.draw_rect(Rect2(0,0,960,560),Ink)
	for j in range(28):
		stage.draw_rect(Rect2(0,j*20,960,20),Ink.lerp(Color("#12383a"),float(j)/56))
	stage.draw_rect(Rect2(23,68,914,1),Color("#527675"))
	framed(stage,Rect2(37,80,433,126),Color("#0c252c"))
	framed(stage,View,Color("#17363d"))
	framed(stage,Track,Color("#0e2930"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 821+g.hole_index*841
	var themes := [
		[Color("#183e3b"),Color("#245349"),Color("#437955"),Color("#7baa5c"),Color("#91be68")],
		[Color("#0c3b45"),Color("#1a5660"),Color("#477b61"),Color("#85a95c"),Color("#9eba6a")],
		[Color("#4b3736"),Color("#624c44"),Color("#677753"),Color("#879254"),Color("#9eab61")]
	]
	var c: Array = themes[g.hole_index]
	var band := Rect2(509,106,403,389)
	stage.draw_rect(band,c[0])
	for j in range(73):
		var x := rng.randf_range(band.position.x+8,band.end.x-8)
		var y := rng.randf_range(band.position.y+8,band.end.y-8)
		var col: Color = c[1] if j%3 == 0 else c[0].lightened(0.09)
		stage.draw_line(Vector2(x-6,y),Vector2(x+5,y+1),col,1.2)
	for layer in range(3):
		var left := PackedVector2Array()
		var rgt := PackedVector2Array()
		var widen := [20.0,10.0,0.0][layer] as float
		var start := (g.hole()["route"] as Array).front() as Vector3
		var end := (g.hole()["route"] as Array).back() as Vector3
		for i in range(96):
			var y := lerpf(start.y,end.y,i/95.0)
			var half := g.corridor(y)
			var tip: float = smoothstep(0.0,0.07,i/95.0)*smoothstep(0.0,0.07,1.0-i/95.0)
			var w := (half.y+widen)*lerpf(0.24,1.0,tip)
			var wav := sin(i*0.7)*1.4 + cos(i*0.31)
			left.push_back(world(Vector2(half.x-w+wav,y)))
			rgt.push_back(world(Vector2(half.x+w+wav,y)))
		rgt.reverse()
		left.append_array(rgt)
		stage.draw_colored_polygon(left,c[2+layer%2] if layer < 2 else c[4])
	# Fine fairway mowing stripes are synthetic geometry, clipped to the fairway width.
	for j in range(22):
		var y := 40.0+j*20
		var strip := g.corridor(y)
		if strip.y < 8.0:
			continue
		stage.draw_line(world(Vector2(strip.x-strip.y*0.82,y)),world(Vector2(strip.x+strip.y*0.82,y)),Color(0.83,0.94,0.49,0.15),1.5)
	var pin: Vector2 = g.cup()
	ellipse(stage,world(pin)+Vector2(1,2),Vector2(24,23)*Scale,Color("#537a49"),0.10)
	ellipse(stage,world(pin),Vector2(22,21)*Scale,Color("#a3cd73"),0.10)
	ellipse(stage,world(pin)+Vector2(4,0),Vector2(16,13)*Scale,Color(0.85,0.96,0.61,0.20),0.09)
	for shape: Vector4 in g.hole()["water"]:
		var at := world(Vector2(shape.x,shape.y))
		var edges := Vector2(shape.z,shape.w)*Scale
		ellipse(stage,at,edges+Vector2(5,3),Color("#163e43"))
		ellipse(stage,at,edges,Color("#22768a"))
		ellipse(stage,at+Vector2(2,-2),edges*0.91,Color("#1d576d"))
		for j in range(18):
			var p := at+Vector2(rng.randf_range(-0.65,0.65),rng.randf_range(-0.65,0.65))*edges
			stage.draw_line(p,p+Vector2(rng.randf_range(3,11),0),Color(0.57,0.86,0.85,0.27),1)
	for shape: Vector4 in g.hole()["sand"]:
		var at := world(Vector2(shape.x,shape.y))
		var r := Vector2(shape.z,shape.w)*Scale
		ellipse(stage,at+Vector2(1,2),r+Vector2(2,2),Color("#937d4f"))
		ellipse(stage,at,r,Color("#e6ce86"))
		for j in range(11):
			var p := at+Vector2(rng.randf_range(-0.58,0.56),rng.randf_range(-0.62,0.57))*r
			stage.draw_line(p,p+Vector2(2,0),Color("#be9e60"),1)
	# Tree clusters keep landing areas clean while framing the fairway.
	var tree_dark: Color = c[1].darkened(0.33)
	var tree_light: Color = c[2].lightened(0.05)
	for _i in range(315):
		var p := Vector2(rng.randf_range(-111,111),rng.randf_range(28,466))
		if g.surface(p) != "Rough" or p.distance_to(pin)<27:
			continue
		var row := g.corridor(p.y)
		if row.y>0 and absf(p.x-row.x)<row.y+8:
			continue
		if sin(p.x/13.3)+cos(p.y/26.0)<-0.75:
			continue
		var t := world(p)
		var b := rng.randf_range(3.1,8.7)
		stage.draw_colored_polygon(PackedVector2Array([t+Vector2(b*.9,2),t+Vector2(0,-b*1.9),t+Vector2(-b,1)]),tree_dark)
		stage.draw_colored_polygon(PackedVector2Array([t+Vector2(0,-b*1.55),t+Vector2(-b*.67,0),t+Vector2(b*.18,-b*.10)]),tree_light)
	var tee := world(g.hole()["tee"])
	ellipse(stage,tee,Vector2(26,8),Color("#63884c"))
	for x in [-1,1]:
		stage.draw_circle(tee+Vector2(x*11,0),2,Yellow)

func _draw() -> void:
	text(Vector2(37,55),"TOUCH FAIRWAYS",28)
	text(Vector2(326,54),"QUICK ROUND",13,Mint)
	right(Vector2(922,55),"SOUND OFF" if g.muted else "SOUND ON",14,Light)
	text(Vector2(54,111),"HOLE %02d  /  %02d" % [g.hole_index+1,Round.HOLES.size()],14,Mint)
	text(Vector2(54,145),g.hole()["name"],27)
	text(Vector2(54,178),"PAR %d      STROKES %d" % [g.hole()["par"],g.strokes],16,Light)
	right(Vector2(453,121),"%d yd" % int(round(g.distance())),27)
	right(Vector2(453,147),g.surface(g.ball).to_upper(),13,Mint)
	right(Vector2(453,178),"WIND  %d mph" % roundi(g.wind().length()),13,Light)
	var end := Vector2(330,173) + g.wind().normalized()*14
	draw_line(Vector2(330,173),end,Mint,2,true)
	draw_circle(end,2,Mint)
	text(Vector2(519,99),"COURSE MAP",15)
	right(Vector2(906,99),"TAP TO AIM",12,Mint)
	_draw_course()
	_draw_golfer()
	_draw_controls()
	if g.state == Round.HOLED or g.state == Round.ROUND_DONE:
		_draw_score()

func _draw_course() -> void:
	var pin := world(g.cup())
	draw_circle(pin+Vector2(0,1),4.2,Ink)
	draw_line(pin,pin-Vector2(0,19),Paper,2,true)
	var flap := 11+sin(clock*4)*2.2
	draw_colored_polygon(PackedVector2Array([pin-Vector2(0,19),pin+Vector2(flap,-15),pin-Vector2(0,10)]),Color("#e87564"))
	var ground := world(g.ball)
	if g.state == Round.AIM or g.state == Round.METER:
		var finish: Vector2 = g.ball+g.aim*minf(g.club_range(),g.distance()/(1.0+float(Round.CLUBS[g.club]["roll"])))
		var ghost := world(finish)
		for i in range(1,26):
			var p := ground.lerp(ghost,float(i)/26)
			if Track.grow(-6).has_point(p):
				draw_circle(p,1.4,Color(1,1,.81,.63))
		if Track.grow(-9).has_point(ghost):
			draw_arc(ghost,6.0,0,TAU,24,Yellow,1.4,true)
	elif g.state == Round.FLIGHT or g.state == Round.ROLL:
		for i in range(1,17):
			var p := world(g.shot_start.lerp(g.ball,float(i)/17))
			if Track.grow(-8).has_point(p):
				draw_circle(p,1.5,Color(1,1,0.84,0.30))
	if g.state != Round.HOLED and g.state != Round.ROUND_DONE:
		draw_circle(ground+Vector2(1.4,1.8),4.4,Color(0.02,0.07,0.05,.63))
		var lift: float = minf(34,g.height*0.84)
		draw_circle(ground-Vector2(0,lift),5.2 if lift>0 else 4.2,Paper)
		draw_circle(ground-Vector2(0,lift)-Vector2(1,1),1.5,Color.WHITE)
	text(Vector2(519,518),"⦿  ball    ·    ▲  pin",13,Light)
	right(Vector2(909,518),("PUTTING" if g.club == 3 else "STROKE PLAY"),13,Light)

func _draw_golfer() -> void:
	# Code-drawn landscape and golfer. There are no image/sprite assets.
	var putt: bool = g.club == 3
	var t: float = g.swing_time if g.state in [Round.SWING,Round.FLIGHT,Round.ROLL] else 0.0
	var p := View.position+Vector2(3,3)
	draw_rect(Rect2(p,View.size-Vector2(6,6)),Color("#72a9b7") if not putt else Color("#426e68"))
	for i in range(20):
		draw_rect(Rect2(p+Vector2(0,i*4),Vector2(View.size.x-6,4)),Color("#3d687f").lerp(Color("#96c1bb"),i/21.0))
	ellipse(self,p+Vector2(349,28),Vector2(16,16),Color("#f6dfa1"))
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,88),p+Vector2(55,50),p+Vector2(91,66),p+Vector2(158,42),p+Vector2(229,64),p+Vector2(276,55),p+Vector2(332,77),p+Vector2(427,41),p+Vector2(427,107),p+Vector2(0,107)]),Color("#416e6e"))
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,101),p+Vector2(70,80),p+Vector2(133,98),p+Vector2(185,68),p+Vector2(246,90),p+Vector2(326,71),p+Vector2(427,92),p+Vector2(427,163),p+Vector2(0,163)]),Color("#689356"))
	draw_rect(Rect2(p+Vector2(0,105),Vector2(427,58)),Color("#80a962") if putt else Color("#678c52"))
	for i in range(6):
		draw_line(p+Vector2(0,108+i*8),p+Vector2(427,103+i*8),Color(0.72,0.85,.46,.18),2)
	var foot := p+Vector2(151,151)
	var swing := 0.0
	if t <= .27:
		swing = -1.04*smoothstep(0.0,.27,t)
	elif t <= .39:
		swing = -1.04*(1-smoothstep(.27,.39,t))
	else:
		swing = (0.60 if putt else 1.45)*smoothstep(.39,.69,t)
	var hip := foot+Vector2(0,-35)
	var shoulder := foot+Vector2(9,-68)+Vector2(sin(swing)*8,absf(swing)*-2)
	var knee_a := foot+Vector2(-9,-15)
	var knee_b := foot+Vector2(14,-16)
	var head := shoulder+Vector2(8,-16)
	var local_ball := foot+Vector2(38,-5)
	var grip := foot+Vector2(25,-38)+Vector2(sin(swing)*13,-absf(swing)*17)
	var club_head := grip+(local_ball-(foot+Vector2(25,-38))).rotated(-swing*1.72)
	ellipse(self,foot+Vector2(14,0),Vector2(41,5),Color(0.09,0.23,.12,.30))
	var trousers := Color("#203c55")
	var plum := Color("#204d5a")
	draw_polyline(PackedVector2Array([foot+Vector2(-15,0),knee_a,hip]),trousers,10,true)
	draw_polyline(PackedVector2Array([hip,knee_b,foot+Vector2(21,0)]),plum,10,true)
	draw_line(foot+Vector2(-19,0),foot+Vector2(-10,0),Paper,5,true)
	draw_line(foot+Vector2(18,0),foot+Vector2(27,0),Paper,5,true)
	draw_colored_polygon(PackedVector2Array([hip+Vector2(-9,5),hip+Vector2(11,3),shoulder+Vector2(10,-3),shoulder+Vector2(-9,-8)]),Color("#ffcb73"))
	draw_line(shoulder+Vector2(-4,-5),head,Color("#e1a47a"),7,true)
	draw_circle(head,10,Color("#f2b981"))
	draw_rect(Rect2(head-Vector2(9,10),Vector2(19,4)),Paper)
	draw_line(head+Vector2(0,-6),head+Vector2(15,-4),Paper,3)
	draw_circle(head+Vector2(6,0),1.25,Ink)
	var elbow := shoulder+Vector2(13,14)+Vector2(swing*-8,-absf(swing)*6)
	draw_polyline(PackedVector2Array([shoulder,elbow,grip]),Color("#e6a979"),7,true)
	draw_circle(grip,4,Paper)
	draw_line(grip,club_head,Color("#293945"),2.5,true)
	draw_line(club_head-Vector2(2,0),club_head+Vector2(6,1),Ink,4,true)
	if t < .39:
		draw_circle(local_ball,3,Paper)
	elif t < .88:
		var flight := float(t-.39)
		draw_circle(local_ball+Vector2(flight*176,-(0.0 if putt else sin(flight*3.3)*38)),3,Paper)
	if putt:
		draw_line(p+Vector2(345,149),p+Vector2(345,102),Paper,2)
		draw_colored_polygon(PackedVector2Array([p+Vector2(345,102),p+Vector2(366,108),p+Vector2(345,115)]),Color("#e17764"))
	text(p+Vector2(11,19),"GREEN SIDE" if putt else "SHOT VIEW",13,Ink)

func _draw_controls() -> void:
	draw_rect(Meter,Color("#17383f"))
	for i in range(50):
		draw_rect(Rect2(Meter.position+Vector2(i*8.65,2),Vector2(6.5,14)),Color("#355a56"))
	var marker: float = g.advice()*Meter.size.x
	draw_rect(Rect2(Meter.position+Vector2(marker-1,0),Vector2(3,18)),Paper)
	var amount: float = g.meter() if g.state == Round.METER else g.power if g.state in [Round.SWING,Round.FLIGHT,Round.ROLL] else 0.0
	if amount > 0:
		draw_rect(Rect2(Meter.position,Vector2(Meter.size.x*amount,18)),Color(0.96,0.74,0.31,0.78))
		draw_line(Meter.position+Vector2(marker,0),Meter.position+Vector2(marker,18),Paper,2)
	panel(self,ClubButton,Pool,Color("#527b71"))
	text(ClubButton.position+Vector2(14,20),"CLUB  /  TAP TO CHANGE",11,Mint)
	text(ClubButton.position+Vector2(14,42),str(Round.CLUBS[g.club]["name"]),19)
	var enabled: bool = g.state in [Round.AIM,Round.METER,Round.HOLED,Round.ROUND_DONE]
	panel(self,SwingButton,Yellow if enabled else Color("#355351"),Color("#a99059") if enabled else Color("#527468"))
	var action := "SWING"
	match g.state:
		Round.METER: action = "LOCK POWER"
		Round.HOLED: action = "NEXT HOLE"
		Round.ROUND_DONE: action = "PLAY AGAIN"
		Round.SWING, Round.FLIGHT, Round.ROLL: action = "IN PLAY"
	var sz := font.get_string_size(action,HORIZONTAL_ALIGNMENT_LEFT,-1,22)
	text(SwingButton.get_center()+Vector2(-sz.x/2,8),action,22,Ink if enabled else Mint)
	text(Vector2(37,523),g.message,14,Paper)
	if g.best > 0:
		right(Vector2(470,547),"BEST  %d STROKES" % g.best,12,Light)

func _draw_score() -> void:
	panel(self,Rect2(518,146,386,283),Color("#0a2229"),Color("#9bbe87"),18)
	text(Vector2(542,181),g.message.to_upper(),24,Yellow)
	text(Vector2(542,208),"SCORECARD",14,Mint)
	var total := 0
	var total_par := 0
	for i in range(g.scores.size()):
		var score: int = g.scores[i]
		var h := Round.HOLES[i]
		var y := 244.0+i*37.0
		text(Vector2(542,y),"%d   %s" % [i+1,h["name"]],17)
		right(Vector2(875,y),"%d  /  PAR %d" % [score,h["par"]],15,Light)
		total += score
		total_par += h["par"]
	var delta := total-total_par
	text(Vector2(542,391),"TOTAL   %d   ·   %s" % [total,"EVEN" if delta == 0 else ("%+d" % delta)],20,Mint)
