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

## Integrated Android playtest (0.1.9 / build 10)

- **Golfer** in Shot View opens the illustrated male/female picker, local camera/import, manual crop guides, tone and reaction previews. The processed face is stored privately on the device; no source photo is uploaded or retained by the game. The saved face is never included in Touch Share updates. An external camera app may handle its own photos separately. A neutral front-facing photo works best; hair and jaw fit are checked in the preview.
- The contact cut is immediate. Timing labels and flight trails describe **contact**, and terrain/portrait feedback describes the **outcome**.
- Storm, wind, moisture, and wildlife use the existing course illustrations. Solo weather changes between shots, never during shot timing or flight. Online rounds derive conditions from the same match seed and shot sequence.
- A settled ball on the green shows the same art closer with arrows from the actual putting slope model. Arcade ranks are separate by course set/round length and never include online rounds.
- **Online** hosts or joins existing Touch Share v2 rooms for two-player stroke play. Share Invite includes a QR image and the same private app link. If a messenger does not make app links tappable, scan its QR or use Paste Link. Only settled shots are sent; photo data is never sent. The authorized live relay is unchanged.
- **Golfer → Mirror Pond art** switches between bundled Original and Compact artwork. Original is the default. The compact preview uses 837×974 pixels rather than 1162×1353, with identical terrain and projection. Neither this APK nor its art needs a network download. Later Play Asset Delivery work should use install-time assets and be tested offline as one install; this APK is not an App Bundle.

Android's camera/QR bridge is prepared with `tools/prepare_android_media.sh` using the official Godot 4.7.2 Android Gradle template. See `platform/android/media/README.md` for requirements. No signing secrets are in the repository.

Additional checks:
```sh
for test in golfer weather_feedback green_arcade touch_share_round; do
  godot --headless --path . -s "tests/$test.gd"
done
```
The last test creates a temporary two-player match on the live Touch Share relay and requires network access.

### Selfie color matching
Golfer setup has separate **Golfer skin** and **Selfie** brightness and warmth sliders. Switching between Classic and Deep-tone applies that preset’s base tint to the selfie automatically, while keeping any fine adjustments. The golfer controls affect the illustrated skin in both the close-up and full-body poses, leaving clothing and scenery alone. **Match selfie to skin** uses the saved photo’s cheek/forehead colors and the current illustrated neck and ear midtones as a starting point. Broad lighting is matched separately from beard and ink texture, the cap shadow is retained, and the cheek/jaw seam is softly feathered. It resets only the selfie’s color adjustments. Existing local portraits also get an initial match on upgrade, so players need not retake them. Color changes and the portrait are stored only on the device.


### Three selfie slots
Watching is the main portrait and shows at impact. Pleased and Disappointed are optional; an empty reaction reuses Watching with a slight head movement, not a face warp. Select a slot, then take/import, drag and pinch to align, preview, and save. The optional crop screen can overlay the aligned Watching reference. Keep the camera angle and lighting the same. Reframing or removing a photo affects only that slot. Each selfie’s brightness/warmth is independent; golfer skin still applies to the drawn golfer. Existing Watching portraits are retained without reimporting, though an old portrait without a saved source cannot be reframed and can be replaced instead. New bounded source frames are stored privately on-device for re-editing and removed with their slot. The app does not cloud-back them up.
