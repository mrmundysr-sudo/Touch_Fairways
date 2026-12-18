# Touch Fairways
An original, offline, three-hole casual golf game, built in Godot 4.7.2. The supplied picture informed the split of shot view, score and course map; no pixels, game art or course layout were copied. This is a separate project from Touch Golf's Rustwater Links.

## Play
- Play in landscape. Tap the course map to aim. Tap the club name to cycle Driver, Iron, Wedge and Putter.
- Tap **SWING**, then **LOCK POWER** when the moving bar meets the white target. Full power is helpful on long shots; aim slightly into the wind. The game recommends a club after each shot.
- Respect the water hazards and out-of-bounds edges (+1 and replay from the previous lie). Rough and bunkers reduce carry and roll. On the green, aim at the flag and putt.
- Finish the three holes for a scorecard. The best complete round and sound preference stay on the device.
- Desktop: Space, C and the left/right arrows can replace the swing, club and aim controls.

Pine Bend uses the approved illustrated course and a separate four-pose golfer atlas in art/. pine_bend.gd maps the illustration to playable yards and traces its painted lies. Godot draws the moving flag, water highlights, ball, aim markers and interactive controls. Mirror Pond and Copper Ridge retain the procedural pen-and-ink renderer. The launcher icon and audio samples are generated in code.

## Build and verify
Use standard Godot 4.7.2 with export templates. Import this folder, not the parent Touch Golf project.
`godot --headless --path . -s tests/play.gd` exercises play from all three tees to the cups, power, penalties and replay.

Android: set Android SDK/JDK in Godot, then export the Android preset. Its ID is `com.mundymorning.touchfairways`, separate from the other Touch Golf app. Arm64 and x86_64 are enabled for phone and emulator testing.

iOS uses the same source, with identifier `com.mundymorning.touchfairways`. On a Mac with Xcode, run `APPLE_TEAM_ID=… GODOT_BIN=… ./tools/build_ios.sh` to export the Xcode project and compile an unsigned device build. Signing/installation or TestFlight distribution must be done separately with the matching Apple team and app record. No iOS compilation, signing or TestFlight distribution has occurred on the Ubuntu build machine.

## Illustrated three-tap preview

This preview starts from the illustrated Live HUD project. The Pine Bend and
golfer images are unchanged. Tap **Swing** to sweep left from the fixed white
tick, **Lock Power** to reverse, and **Strike** at the white tick. Early contact
curves right; late contact curves left relative to your aim. Wind is applied
once to airborne shots. A putter starts rolling immediately on tap two,
without wind or curvature. A stalled full-shot meter never auto-strikes.

Run the touchscreen-dispatch and physics regressions:
`godot --headless --path . -s tests/three_tap.gd`; run the three-hole
round with `godot --headless --path . -s tests/play.gd`. Android uses
a separate preview package so the earlier illustrated build and its saves
are left alone. No iOS binary is included.

Mirror Pond (hole 2) uses the approved illustration and traced polygons from
the separate art handoff. The existing swing/putt controls and Pine Bend are
unchanged. Run `godot --headless --path . -s tests/mirror_pond.gd` for terrain,
aiming, and water-penalty checks.

Copper Ridge (430-yard par 5) completes the illustrated round with its approved
copper cliffs, creek, pool and three bunkers. The shared three-tap swing, wind,
and two-tap putting are unchanged.

Press **Swing** to arm. Then tap anywhere to start the meter, lock power,
and strike. Putting uses two taps after arming. Before Swing, the course
still sets the shot aim and other controls work as usual.

Drag the gold aim circle to set direction and target distance. A tap elsewhere
does not aim. The gold mark is suggested distance power, independent of the
white strike tick. The sweep can still go past it to full power. The wind and
lie affect the recommendation; contact timing and sideways drift still matter.
