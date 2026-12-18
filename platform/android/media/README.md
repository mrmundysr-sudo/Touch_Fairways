# Touch Fairways Android media bridge

This optional Godot 4.7.2 v2 plugin keeps all selfie pixels, QR camera frames,
and screenshots on-device. The app writes a temporary sampled JPEG after
capturing or selecting a selfie; Godot must call `discard_selfie(path)`
after loading the image. Canceling capture deletes its temporary file and
revokes the camera's URI grant. App data uses Android's no-cloud-backup
configuration from the official template. QR camera frames are not written;
invitation PNGs remain in the app cache for sharing and expire on a later
start. The private content provider grants Android Photos/Camera or a user's
chosen share target access only to the particular temporary image.

Enable the bridge by preparing the Gradle template with
`tools/prepare_android_media.sh` before exporting the Android preset. Use
the usual app SDK and debug keystore for update compatibility. The prep tool
does not set or read signing credentials. Generated Android files are not
committed. Android-only capabilities are exposed by `FairwaysMedia`; gate
calls with `Engine.has_singleton("FairwaysMedia")` and provide local
desktop fallback for file import and invite text when practical.

- `take_selfie()` and `pick_selfie()` return asynchronously with signal
  `selfie_ready(path: String)`; cancellation leaves the active golfer alone.
- `discard_selfie(path: String)` deletes only a temporary photo created by
  this bridge.
- `make_qr(link: String) -> String` generates a 456 px PNG containing the
  same invitation URI. Returns an app cache path or an empty string.
- `scan_qr()` opens a live back-camera scanner; `pick_qr()` opens the
  Android photo picker for screenshot decoding. Both signal
  `qr_read(link: String)` only when a valid Touch Fairways invite is found.
- `share_qr(link: String)` supplies a PNG and the same URI as
  `EXTRA_STREAM` and `EXTRA_TEXT` respectively. Some share receivers
  suppress one field and some messengers do not linkify a custom scheme;
  Scan screenshot and paste are always available as alternatives.
- `take_invite() -> String` consumes one approved-format link dispatched to
  the installed Android app by Android's custom-scheme handler. The callback
  passes only a structurally valid URI; Touch Share still owns game join/auth.
- `media_error(message: String)` describes actionable camera/provider errors
  without leaking photo paths or invitation secrets.

The Camera activity uses a native preview with in-memory QR luminance
analysis instead of asking the user to take a picture. Existing Android
camera app capture is used for selfies (the app may ignore the front-camera
hint; switch to the front camera there). Android's ImageDecoder on Android
9+ respects photo EXIF orientation and bounds the decoded bitmap. Older
Android versions use a sampled BitmapFactory decode; rotation may need
correction in the crop UI.

Third-party library: [ZXing 3.5.3](https://github.com/zxing/zxing/tree/zxing-3.5.3),
Apache 2.0; see `studio_licenses/ZXING-APACHE-2.0.txt`. ZXing core is
pinned by SHA-256. No network service is involved in the media/QR bridge.

## Verification

After preparation, use the cached pinned ZXing JAR to run the JVM smoke test:

```bash
jar="${XDG_CACHE_HOME:-$HOME/.cache}/touch-fairways/zxing-core-3.5.3.jar"
work=$(mktemp -d "$HOME/.cache/fairways-qr-test.XXXXXX")
javac --release 17 -cp "$jar" -d "$work" \
  platform/android/media/src/InviteQr.java platform/android/media/tests/InviteQrTest.java
java -cp "$work:$jar" studio.mundymorning.media.InviteQrTest
```

The harness covers valid/invalid links, a QR inside a plain and
JPEG-recompressed screenshot, and the scanner's NV21 input. It does not
exercise the physical camera's focus, Android intent dispatch, selfie
processing, or a share receiver.
