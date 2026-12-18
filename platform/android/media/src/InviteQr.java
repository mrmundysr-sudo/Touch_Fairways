package studio.mundymorning.media;

import com.google.zxing.*;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.common.HybridBinarizer;
import com.google.zxing.qrcode.QRCodeReader;
import com.google.zxing.qrcode.QRCodeWriter;
import com.google.zxing.qrcode.decoder.ErrorCorrectionLevel;
import java.util.Map;
import java.util.HashMap;
import java.util.regex.Pattern;

/** Local-only QR codec. The game still validates and joins each invitation. */
public final class InviteQr {
    private InviteQr() {}
    private static final Pattern INVITE = Pattern.compile(
        "touchfairways://j/touch-fairways/[23456789ABCDEFGHJKMNPQRSTUVWXYZ]{8}/[A-Za-z0-9_-]{22}");
    public static boolean valid(String text) {
        return text != null && text.length() <= 150 && INVITE.matcher(text).matches();
    }

    public static BitMatrix render(String text, int size) throws WriterException {
        if (!valid(text) || size < 96 || size > 1024) throw new IllegalArgumentException();
        Map<EncodeHintType, Object> hints = new HashMap<>();
        hints.put(EncodeHintType.ERROR_CORRECTION, ErrorCorrectionLevel.M);
        hints.put(EncodeHintType.MARGIN, 4);
        return new QRCodeWriter().encode(text, BarcodeFormat.QR_CODE, size, size, hints);
    }

    private static String decode(LuminanceSource source) {
        try {
            Map<DecodeHintType, Object> hints = new HashMap<>();
            hints.put(DecodeHintType.TRY_HARDER, true);
            String result = new QRCodeReader().decode(new BinaryBitmap(new HybridBinarizer(source)), hints).getText();
            return valid(result) ? result : "";
        } catch (ReaderException e) { return ""; }
    }

    public static String pixels(int[] argb, int width, int height) {
        LuminanceSource luminance = new RGBLuminanceSource(width, height, argb);
        String result = decode(luminance);
        return result.isEmpty() ? decode(luminance.invert()) : result;
    }

    public static String nv21(byte[] frame, int width, int height) {
        if (frame == null || width < 1 || height < 1 || frame.length < (long) width * height) return "";
        return decode(new PlanarYUVLuminanceSource(frame, width, height, 0, 0, width, height, false));
    }
}
