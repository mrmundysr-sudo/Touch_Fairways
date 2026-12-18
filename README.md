# Touch Fairways

An original, offline, illustrated Godot 4.7.2 golf game, separate from Rustwater Links.

| Hole | Course | Par | Notes |
| --- | --- | --- | --- |
| 1 | Pine Bend | 4 | Original illustrated opener |
| 2 | Mirror Pond | 3 | 174 yards, water on the right |
| 3 | Copper Ridge | 5 | 430 yards, copper cliffs, creek and pool |
| 4 | Alder Crossing | 4 | 320 yards, downhill from the north bluff; cliff face is out of bounds and creek is water |
| 5 | Quarry Shelf | 3 | 152 yards, open left approach and two bunkers |
| 6 | Hemlock Fork | 4 | 390 yards, two fairway routes around wooded rough; pond guards the narrower right route |

## Controls
Play in landscape. Drag the gold circle to aim and choose distance; tapping the course does not move aim. Tap the club name to cycle clubs. The gold meter mark recommends power for your target and lie, accounting for headwind or tailwind; full power remains available. The white tick is the contact point, not the power recommendation.

Press **Swing** to arm, then tap anywhere to start the backswing, tap to lock power, and tap at the white tick to strike. Early contact slices right and late contact hooks left relative to aim. Wind acts on full shots, not putts. On the green, putting takes two taps after arming: start, then lock and putt. Water and out of bounds add one penalty stroke and restore the previous lie.

After hole six the scorecard shows all six scores against par 23. Play Again returns to Pine Bend. Sound preference is retained on update; six-hole best rounds are tracked separately from the old three-hole best.

## Verify and build
Import this directory, not the parent project, in Godot 4.7.2. Import textures before running scripts. The following tests run headless from this directory:

```sh
godot --headless --editor --import --path .
for test in new_layouts play drag_power_guide mirror_pond tap_anywhere three_tap; do
  godot --headless --path . -s "tests/$test.gd"
done
```

The six-hole test plays from the tees through the real Swing control and taps, confirms every hole is holed (not picked up), checks the score entries and uses Play Again. The terrain test checks tee/cup projections, hazards and both Hemlock fairway routes against the approved art. The Android preview uses the same app ID, `com.mundymorning.touchfairways.striketest`, as the previous Strike Test. Android export requires Godot templates, JDK and Android SDK. The iOS source is shared and `tools/build_ios.sh` is available on a Mac; this release delivers Android only.
