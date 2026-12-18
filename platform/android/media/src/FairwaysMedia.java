package studio.mundymorning.media;

import android.app.Activity;
import android.content.ClipData;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.ImageDecoder;
import android.net.Uri;
import android.os.Build;
import android.provider.MediaStore;
import com.google.zxing.common.BitMatrix;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Set;
import java.util.HashSet;
import java.util.Arrays;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

public final class FairwaysMedia extends GodotPlugin {
    private static final int CAMERA_SELFIE = 39121, PICK_SELFIE = 39122, CAMERA_QR = 39123, PICK_QR = 39124;
    private static final int CAMERA_PERMISSION = 39125;
    private final ExecutorService images = Executors.newSingleThreadExecutor();
    private File capture;
    private Uri captureUri;
    private int request;
    private int cameraAfterPermission;
    private String lastQr;
    private File lastQrFile;

    public FairwaysMedia(Godot godot) { super(godot); }
    @Override public String getPluginName() { return "FairwaysMedia"; }
    @Override public Set<SignalInfo> getPluginSignals() {
        return new HashSet<>(Arrays.asList(new SignalInfo("selfie_ready", String.class),
            new SignalInfo("qr_read", String.class), new SignalInfo("media_error", String.class)));
    }
    @Override public android.view.View onMainCreate(Activity activity) {
        MediaFiles.purgeOld(activity);
        return null;
    }
    @Override public void onMainDestroy() {
        images.shutdownNow();
    }
    private void error(String message) { emitSignal("media_error", message); }
    private void open(Intent intent, int code) {
        if (request != 0) { error("Finish the current camera or photo selection first."); return; }
        Activity activity = getActivity();
        if (activity == null) return;
        try {
            request = code;
            activity.startActivityForResult(intent, code);
        } catch (RuntimeException e) {
            request = 0;
            error("No suitable camera or file picker is available.");
            if (code == CAMERA_SELFIE) cleanCapture();
        }
    }
    private void pick(int code) {
        runOnUiThread(() -> open(new Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE).setType("image/*"), code));
    }
    @UsedByGodot public void pick_selfie() { pick(PICK_SELFIE); }
    @UsedByGodot public void pick_qr() { pick(PICK_QR); }

    @UsedByGodot public void scan_qr() { runOnUiThread(() -> launchCamera(CAMERA_QR)); }
    @UsedByGodot public void take_selfie() { runOnUiThread(() -> launchCamera(CAMERA_SELFIE)); }

    private void launchCamera(int code) {
        Activity activity = getActivity();
        if (activity == null || request != 0 || cameraAfterPermission != 0) return;
        if (activity.checkSelfPermission(android.Manifest.permission.CAMERA) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
            cameraAfterPermission = code;
            try {
                activity.requestPermissions(new String[]{android.Manifest.permission.CAMERA}, CAMERA_PERMISSION);
            } catch (RuntimeException e) {
                cameraAfterPermission = 0; error("Camera access is unavailable.");
            }
            return;
        }
        if (code == CAMERA_QR) {
            open(new Intent(activity, ScanActivity.class), CAMERA_QR);
            return;
        }
        try {
            capture = MediaFiles.fresh(activity, "capture", ".jpg");
            if (!capture.createNewFile()) throw new IOException();
            captureUri = ShareProvider.uri(activity, capture);
            Intent camera = new Intent(MediaStore.ACTION_IMAGE_CAPTURE)
                .putExtra(MediaStore.EXTRA_OUTPUT, captureUri)
                .putExtra("android.intent.extras.CAMERA_FACING", 1)
                .addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION | Intent.FLAG_GRANT_READ_URI_PERMISSION);
            camera.setClipData(ClipData.newRawUri("Selfie", captureUri));
            open(camera, CAMERA_SELFIE);
        } catch (IOException | RuntimeException e) {
            cleanCapture();
            error("The camera could not prepare a private selfie.");
        }
    }
    @Override public void onMainRequestPermissionsResult(int code, String[] permissions, int[] results) {
        if (code != CAMERA_PERMISSION) return;
        int next = cameraAfterPermission;
        cameraAfterPermission = 0;
        if (results.length > 0 && results[0] == android.content.pm.PackageManager.PERMISSION_GRANTED) launchCamera(next);
        else error("Camera permission was denied. You can import a photo instead.");
    }
    private void cleanCapture() {
        Activity activity = getActivity();
        if (activity != null && captureUri != null)
            activity.revokeUriPermission(captureUri, Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_WRITE_URI_PERMISSION);
        if (capture != null) capture.delete();
        capture = null;
        captureUri = null;
    }
    @Override public void onMainActivityResult(int code, int result, Intent intent) {
        if (code != request || request == 0) return;
        request = 0;
        if (result != Activity.RESULT_OK) {
            if (code == CAMERA_SELFIE) cleanCapture();
            return;
        }
        Activity activity = getActivity();
        if (activity == null) return;
        if (code == CAMERA_QR) {
            String link = intent == null ? null : intent.getStringExtra("qr");
            if (InviteQr.valid(link)) emitSignal("qr_read", link);
            return;
        }
        boolean camera = code == CAMERA_SELFIE;
        Uri uri = camera ? captureUri : intent == null ? null : intent.getData();
        File originalCapture = camera ? capture : null;
        if (camera) {
            capture = null;
            captureUri = null;
        }
        if (uri == null) { error("That photo could not be opened."); return; }
        Context app = activity.getApplicationContext();
        images.execute(() -> {
            Bitmap bitmap = null;
            try {
                bitmap = load(app, uri, code == PICK_QR ? 2200 : 1600);
                if (bitmap == null) throw new IOException("Unreadable image");
                if (code == PICK_QR) {
                    int w = bitmap.getWidth(), h = bitmap.getHeight();
                    int[] pixels = new int[w * h];
                    bitmap.getPixels(pixels, 0, w, 0, 0, w, h);
                    String value = InviteQr.pixels(pixels, w, h);
                    if (value.isEmpty()) error("No Touch Fairways invite found in that image.");
                    else emitSignal("qr_read", value);
                } else {
                    File photo = MediaFiles.fresh(app, "photo", ".jpg");
                    try (FileOutputStream output = new FileOutputStream(photo)) {
                        if (!bitmap.compress(Bitmap.CompressFormat.JPEG, 91, output)) throw new IOException();
                    } catch (IOException e) { photo.delete(); throw e; }
                    emitSignal("selfie_ready", photo.getAbsolutePath());
                }
            } catch (IOException | RuntimeException e) {
                error("Couldn't read that image. Try a JPEG or PNG.");
            } finally {
                if (bitmap != null) bitmap.recycle();
                if (camera) {
                    app.revokeUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_WRITE_URI_PERMISSION);
                    if (originalCapture != null) originalCapture.delete();
                }
            }
        });
    }
    private static Bitmap load(Context context, Uri uri, int limit) throws IOException {
        if (Build.VERSION.SDK_INT >= 28) {
            return ImageDecoder.decodeBitmap(ImageDecoder.createSource(context.getContentResolver(), uri),
                (decoder, info, src) -> {
                    decoder.setAllocator(ImageDecoder.ALLOCATOR_SOFTWARE);
                    decoder.setTargetSampleSize(Math.max(1, (Math.max(info.getSize().getWidth(), info.getSize().getHeight()) + limit - 1) / limit));
                });
        }
        BitmapFactory.Options bounds = new BitmapFactory.Options();
        bounds.inJustDecodeBounds = true;
        try (InputStream input = context.getContentResolver().openInputStream(uri)) { BitmapFactory.decodeStream(input, null, bounds); }
        if (bounds.outWidth < 1 || bounds.outHeight < 1) return null;
        BitmapFactory.Options sample = new BitmapFactory.Options();
        sample.inSampleSize = 1;
        while (Math.max(bounds.outWidth, bounds.outHeight) / sample.inSampleSize > limit) sample.inSampleSize *= 2;
        try (InputStream input = context.getContentResolver().openInputStream(uri)) { return BitmapFactory.decodeStream(input, null, sample); }
    }

    @UsedByGodot public void discard_selfie(String path) {
        Context context = getContext();
        if (context == null || path == null) return;
        File file = new File(path);
        if (MediaFiles.validName(file.getName()) && file.getName().startsWith("photo-")
                && MediaFiles.root(context).equals(file.getParentFile())) file.delete();
    }
    @UsedByGodot public synchronized String make_qr(String link) {
        if (!InviteQr.valid(link) || getContext() == null) return "";
        if (link.equals(lastQr) && lastQrFile != null && lastQrFile.isFile()) return lastQrFile.getAbsolutePath();
        File file = MediaFiles.fresh(getContext(), "invite", ".png");
        Bitmap image = null;
        try {
            int size = 456;
            BitMatrix qr = InviteQr.render(link, size);
            int[] pixels = new int[size * size];
            for (int y = 0; y < size; y++) for (int x = 0; x < size; x++)
                pixels[y * size + x] = qr.get(x, y) ? 0xff000000 : 0xffffffff;
            image = Bitmap.createBitmap(pixels, size, size, Bitmap.Config.ARGB_8888);
            try (FileOutputStream stream = new FileOutputStream(file)) {
                if (!image.compress(Bitmap.CompressFormat.PNG, 100, stream)) throw new IOException();
            }
            lastQr = link;
            lastQrFile = file;
            return file.getAbsolutePath();
        } catch (IOException | RuntimeException | com.google.zxing.WriterException e) {
            file.delete();
            return "";
        } finally {
            if (image != null) image.recycle();
        }
    }
    @UsedByGodot public void share_qr(String link) {
        String file = make_qr(link);
        if (file.isEmpty()) { error("Unable to share that invitation."); return; }
        runOnUiThread(() -> {
            Activity activity = getActivity();
            if (activity == null) return;
            Uri uri = ShareProvider.uri(activity, new File(file));
            Intent send = new Intent(Intent.ACTION_SEND).setType("image/png")
                .putExtra(Intent.EXTRA_STREAM, uri).putExtra(Intent.EXTRA_TEXT, link)
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            send.setClipData(ClipData.newRawUri("Touch Fairways invite", uri));
            try { activity.startActivity(Intent.createChooser(send, "Share Touch Fairways invite")); }
            catch (RuntimeException e) { error("No share apps are available."); }
        });
    }
    @UsedByGodot public synchronized String take_invite() {
        Context context = getContext();
        if (context == null) return "";
        SharedPreferences inbox = context.getSharedPreferences(InviteActivity.PREFS, Context.MODE_PRIVATE);
        String link = inbox.getString(InviteActivity.KEY, "");
        if (!link.isEmpty()) inbox.edit().remove(InviteActivity.KEY).apply();
        return InviteQr.valid(link) ? link : "";
    }
}
