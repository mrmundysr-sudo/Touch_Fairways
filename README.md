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
| 7 | Pinewater Isle | 3 | 163 yards from the top tee to an island green; short in the lake costs a stroke and returns the ball to the tee |
| 8 | Cedar Run | 4 | 365 yards, the wide left lane avoids the long diagonal bunker; the fairway-facing shot off the tee clears the near-tee canopy |
| 9 | Gale Bluff | 4 | 288 yards, 90-foot drop, strong crosswind; drive the green with compensation or play two shots via the left shore |
| 10 | Crater Shelf | 4 | 329 yards, uphill carry from an isolated tee to the fairway, then around a raised volcanic lake |
| 11 | Stonebridge Crossing | 4 | 323 yards, near-bank landing area and a river carry to an elevated green beside a three-arch bridge |
| 12 | Open Water | 3 | 174 yards, all carry to a narrow island green with a wider landing area on the left |
| 13 | Sandstone Divide | 5 | 474 yards uphill, split fairways around a slate-and-copper ridge, with a long bunker guarding the narrow right route |
| 14 | Downlook Ridge | 4 | 325 yards toward the camera, 80 feet downhill from a bluff tee across a dry ravine to the foreground green |
| 15 | Needle Gate | 4 | 387 yards with a low shortcut through a natural stone arch, or a wider fairway around the right pillar |
| 16 | Catch Basin | 3 | 159 yards over a semicircular bunker to a punchbowl green with banks that feed shots toward the floor |
| 17 | Switchback Shelf | 5 | 490 yards down terraced fairways beside a waterfall |
| 18 | Final Carry | 5 | 532 yards with two gorge carries, a narrowing fairway shelf and an elevated finishing green |

## Controls
Play in landscape. Drag the gold circle to aim and choose distance; tapping the course does not move aim. Tap the club name to cycle clubs. The gold power mark is a flat, dry, clean-lie reference for the chosen distance, not a promise. Adjust for the separate elevation and wind readouts and any carry penalty shown. Full power remains available. The white tick is the contact point, not the power recommendation.

Press **Swing** to hide the aim circle and arm the right-hand course. Tap the course to start the backswing, tap it to lock power, and tap it at the white tick to strike. **Aim** cancels timing without a stroke and restores the target. Early contact slices right and late contact hooks left relative to aim. Wind acts on full shots, not putts. On the green, putting takes two taps after arming: start, then lock and putt. Water and out of bounds add one penalty stroke and restore the previous lie.

Water at touchdown is resolved before rollout. At full power the driver gains or loses about one yard per three feet of landing drop or rise, with a smaller effect at lower power. Steeper downhill arrivals can roll less. Putting uses the contour field, reflected in the Green Read arrows, not airborne elevation.

Bunker carry penalties are 10/20/30% for clean/partly buried/buried. Rough penalties are 5/10/20% for light/regular/deep. They are applied before wind and elevation. The Shot View shows the approved bunker or lime green plate based on the current settled lie; the photo reaction still takes over at contact. Tree clusters have traced footprints and canopy heights. Above-canopy shots clear, shallow clips reduce carry, and harder hits drop the ball. Marked under-branch lanes can pass lower trajectories.

After hole eighteen the scorecard shows all eighteen scores against par 71. Play Again returns to Pine Bend. Settings and selfies are retained. Eighteen-hole scores have their own board. Both online players need the eighteen-hole build.

## Verify and build
Import this directory, not the parent project, in Godot 4.7.2. Import textures before running scripts. The following tests run headless from this directory:

```sh
godot --headless --editor --import --path .
for test in cedar_tee nine_terrain nine_routes nine_physics nine_ui play drag_power_guide mirror_pond tap_anywhere three_tap green_arcade touch_share_local; do
  godot --headless --path . -s "tests/$test.gd"
done
```

The full-round test plays from the tees through the real Swing control and taps, confirms every hole is holed (not picked up), checks the score entries and uses Play Again. Terrain tests check tee/cup projections, hazards, uphill and downhill carry, tree encounters, and Gale Bluff’s direct and safe routes. The Android preview uses the same app ID, `com.mundymorning.touchfairways.striketest`, as the previous Strike Test. Android export requires Godot templates, JDK and Android SDK. The iOS source is shared and `tools/build_ios.sh` is available on a Mac; this release delivers Android only.

## Integrated Android playtest (0.1.9 / build 10)

- **Golfer** in Shot View opens the illustrated male/female picker, local camera/import, manual crop guides, tone and reaction previews. The processed face is stored privately on the device; no source photo is uploaded; bounded source frames are stored privately for later recropping. The saved face is never included in Touch Share updates. An external camera app may handle its own photos separately. A neutral front-facing photo works best; hair and jaw fit are checked in the preview.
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

### Heartbeat Effects
The optional heartbeat starts before the first shot on Gale Bluff only, independent of aim or club. The sound, vibration, and Shot View border pulse stay on while dragging or re-aiming. When the first shot comes to rest on the green, play continues with the same beat at putting intensity. The green lie still qualifies if the effect was interrupted during the drive. The cue ends on a missed green or when the second shot drops or misses. Backgrounding or opening a menu quiets it. **Golfer → Heartbeat Effects** switches the cue off. Sound and **Golfer → Vibration** control those channels independently. No ball physics or camera effects are changed. Test with `tests/heartbeat_effects.gd`.

### Camera Effects
Use **Golfer → Test Camera** to preview the flash and shutter without taking a shot. **Golfer → Camera Effects** turns both off. Sound can be muted independently. A credible ace or eagle line, or any shot tracking very close to the cup, gets an immediate contact flash and shutter based on its predicted ground path. That cue does not predict the final score. A confirmed ace or eagle plays the cup rattle before the brighter flash and reaction. A confirmed lip-out or a ball resting within about six inches of the playable cup boundary gets a softer cue and a disappointed reaction. The capture radius and trajectory are unchanged. Regressions: `tests/camera_effects.gd`.

Test Camera also reports the last shot’s contact-cue status as a local diagnostic. A foreground resume or screen touch restores live effects after an app interruption; an online turn lock stops new input but does not silence an already accepted shot.
