package studio.mundymorning.media;

import com.google.zxing.common.BitMatrix;
import java.util.Arrays;

public final class InviteQrTest {
    public static void main(String[] args) throws Exception {
        String link = "touchfairways://j/touch-fairways/AB7H256M/abcdefghijklmnopqrstuw";
        require(InviteQr.valid(link), "official link");
        require(!InviteQr.valid(link + "/"), "trailing slash");
        require(!InviteQr.valid(link + "?q=file"), "query");
        require(!InviteQr.valid(link.replace("AB7H256M", "ABIH256M")), "invalid alphabet");
        require(!InviteQr.valid(link.replace("touchfairways:", "http:")), "unknown scheme");

        int size = 360;
        BitMatrix qr = InviteQr.render(link, size);
        int width = 720, height = 1024, left = 122, top = 371;
        int[] screenshot = new int[width * height];
        Arrays.fill(screenshot, 0xffeee8db);
        // Non-QR graphics like other items present in a forwarded screenshot.
        for (int y = 90; y < 310; y += 17)
            Arrays.fill(screenshot, y * width + 30, y * width + 550, 0xff43362e);
        for (int y = 0; y < size; y++) for (int x = 0; x < size; x++)
            screenshot[(y + top) * width + x + left] = qr.get(x, y) ? 0xff101010 : 0xffffffff;
        require(link.equals(InviteQr.pixels(screenshot, width, height)), "forwarded screenshot decode");
        javax.imageio.ImageIO.setUseCache(false);
        java.awt.image.BufferedImage capture = new java.awt.image.BufferedImage(width, height,
            java.awt.image.BufferedImage.TYPE_INT_RGB);
        capture.setRGB(0, 0, width, height, screenshot, 0, width);
        java.io.ByteArrayOutputStream compressed = new java.io.ByteArrayOutputStream();
        require(javax.imageio.ImageIO.write(capture, "jpg", compressed), "JPEG encoding");
        capture = javax.imageio.ImageIO.read(new java.io.ByteArrayInputStream(compressed.toByteArray()));
        capture.getRGB(0, 0, width, height, screenshot, 0, width);
        require(link.equals(InviteQr.pixels(screenshot, width, height)), "messenger recompressed screenshot decode");

        byte[] header = new byte[width * height * 3 / 2];
        Arrays.fill(header, (byte) 220);
        for (int y = 0; y < size; y++) for (int x = 0; x < size; x++)
            header[(y + 200) * width + x + 180] = (byte) (qr.get(x, y) ? 30 : 232);
        require(link.equals(InviteQr.nv21(header, width, height)), "native preview frame decode");
        require("".equals(InviteQr.nv21(header, -1, 100)), "invalid preview frame");
        System.out.println("Android media QR codec: link validation, forwarded screenshot, and native preview frame passed.");
    }

    private static void require(boolean value, String label) {
        if (!value) throw new AssertionError(label);
    }
}
