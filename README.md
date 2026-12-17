# Touch Fairways
An original, offline, three-hole casual golf game, built in Godot 4.7.2. The supplied picture informed the split of shot view, score and course map; no pixels, game art or course layout were copied. This is a separate project from Touch Golf's Rustwater Links.

## Play
- Play in landscape. Tap the course map to aim. Tap the club name to cycle Driver, Iron, Wedge and Putter.
- Tap **SWING**, then **LOCK POWER** when the moving bar meets the white target. Full power is helpful on long shots; aim slightly into the wind. The game recommends a club after each shot.
- Respect the water hazards and out-of-bounds edges (+1 and replay from the previous lie). Rough and bunkers reduce carry and roll. On the green, aim at the flag and putt.
- Finish the three holes for a scorecard. The best complete round and sound preference stay on the device.
- Desktop: Space, C and the left/right arrows can replace the swing, club and aim controls.

The course polygons, greens, sand, water, trees, keyframed golfer, club, shot trail, overlays and audio samples are generated in code. The launcher icon is SVG geometry. There are no downloaded images, sound files, external links, advertisements, multiplayer services or account sign-ins.

## Build and verify
Use standard Godot 4.7.2 with export templates. Import this folder, not the parent Touch Golf project.
`godot --headless --path . -s tests/play.gd` exercises play from all three tees to the cups, power, penalties and replay.

Android: set Android SDK/JDK in Godot, then export the Android preset. Its ID is `com.mundymorning.touchfairways`, separate from the other Touch Golf app. Arm64 and x86_64 are enabled for phone and emulator testing.

iOS uses the same source, with identifier `com.mundymorning.touchfairways`. On a Mac with Xcode, run `APPLE_TEAM_ID=… GODOT_BIN=… ./tools/build_ios.sh` to export the Xcode project and compile an unsigned device build. Signing/installation or TestFlight distribution must be done separately with the matching Apple team and app record. No iOS compilation, signing or TestFlight distribution has occurred on the Ubuntu build machine.
