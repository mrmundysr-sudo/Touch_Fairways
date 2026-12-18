package studio.mundymorning.media;

import android.app.Activity;
import android.content.Intent;
import android.hardware.Camera;
import android.os.Bundle;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.Surface;
import android.view.SurfaceHolder;
import android.view.SurfaceView;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.TextView;
import android.widget.Toast;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicBoolean;

/** Private permission-checked QR preview. Frames are evaluated in memory, never saved. */
@SuppressWarnings("deprecation")
public final class ScanActivity extends Activity implements SurfaceHolder.Callback {
    private Camera camera;
    private SurfaceHolder surface;
    private final AtomicBoolean decoding = new AtomicBoolean();
    private final ExecutorService reader = Executors.newSingleThreadExecutor();
    private long lastScan;
    private boolean resumed;
    private boolean done;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        FrameLayout frame = new FrameLayout(this);
        SurfaceView preview = new SurfaceView(this);
        frame.addView(preview, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        preview.getHolder().addCallback(this);
        TextView hint = new TextView(this);
        hint.setText("Position the Touch Fairways invitation QR in view");
        hint.setTextColor(0xffffffff);
        hint.setTextSize(17);
        hint.setPadding(16, 10, 16, 10);
        hint.setBackgroundColor(0xc520221c);
        FrameLayout.LayoutParams top = new FrameLayout.LayoutParams(-2, -2, Gravity.TOP | Gravity.CENTER_HORIZONTAL);
        top.topMargin = 24;
        frame.addView(hint, top);
        Button close = new Button(this);
        close.setText("Cancel");
        close.setOnClickListener(v -> finish());
        FrameLayout.LayoutParams button = new FrameLayout.LayoutParams(-2, -2, Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL);
        button.bottomMargin = 24;
        frame.addView(close, button);
        setContentView(frame);
    }
    @Override protected void onResume() { super.onResume(); resumed = true; start(); }
    @Override protected void onPause() { resumed = false; stop(); super.onPause(); }
    @Override protected void onDestroy() { reader.shutdownNow(); super.onDestroy(); }
    @Override public void surfaceCreated(SurfaceHolder holder) { surface = holder; start(); }
    @Override public void surfaceDestroyed(SurfaceHolder holder) { surface = null; stop(); }
    @Override public void surfaceChanged(SurfaceHolder holder, int format, int width, int height) {}
    private void stop() {
        if (camera == null) return;
        camera.setPreviewCallback(null);
        camera.stopPreview();
        camera.release();
        camera = null;
    }
    private void start() {
        if (!resumed || camera != null || surface == null || done) return;
        try {
            int cameraId = -1;
            Camera.CameraInfo info = new Camera.CameraInfo();
            for (int i = 0; i < Camera.getNumberOfCameras(); i++) {
                Camera.getCameraInfo(i, info);
                if (info.facing == Camera.CameraInfo.CAMERA_FACING_BACK) { cameraId = i; break; }
            }
            if (cameraId < 0) throw new IllegalStateException();
            camera = Camera.open(cameraId);
            int rotation = getWindowManager().getDefaultDisplay().getRotation();
            int angle = rotation == Surface.ROTATION_90 ? 90 : rotation == Surface.ROTATION_180 ? 180 : rotation == Surface.ROTATION_270 ? 270 : 0;
            camera.setDisplayOrientation((info.orientation - angle + 360) % 360);
            Camera.Parameters p = camera.getParameters();
            java.util.List<String> focus = p.getSupportedFocusModes();
            if (focus != null && focus.contains(Camera.Parameters.FOCUS_MODE_CONTINUOUS_PICTURE))
                p.setFocusMode(Camera.Parameters.FOCUS_MODE_CONTINUOUS_PICTURE);
            if (p.getSupportedPreviewFormats().contains(android.graphics.ImageFormat.NV21))
                p.setPreviewFormat(android.graphics.ImageFormat.NV21);
            Camera.Size best = p.getPreviewSize();
            for (Camera.Size size : p.getSupportedPreviewSizes())
                if (Math.abs(size.width - 960) < Math.abs(best.width - 960)) best = size;
            p.setPreviewSize(best.width, best.height);
            camera.setParameters(p);
            Camera.Size active = camera.getParameters().getPreviewSize();
            camera.setPreviewDisplay(surface);
            camera.setPreviewCallback((data, source) -> frame(data, active.width, active.height));
            camera.startPreview();
        } catch (Exception e) {
            stop();
            Toast.makeText(this, "Camera unavailable. Try a QR screenshot instead.", Toast.LENGTH_LONG).show();
            finish();
        }
    }
    private void frame(byte[] data, int width, int height) {
        long now = SystemClock.elapsedRealtime();
        if (done || data == null || now - lastScan < 150 || !decoding.compareAndSet(false, true)) return;
        lastScan = now;
        byte[] copy = data.clone();
        if (reader.isShutdown()) return;
        reader.execute(() -> {
            try {
                String result = InviteQr.nv21(copy, width, height);
                if (!result.isEmpty()) runOnUiThread(() -> {
                    if (done || !resumed) return;
                    done = true;
                    setResult(Activity.RESULT_OK, new Intent().putExtra("qr", result));
                    finish();
                });
            } finally { decoding.set(false); }
        });
    }
}
