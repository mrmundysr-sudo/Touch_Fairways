package studio.mundymorning.media;

import android.content.Context;
import java.io.File;
import java.io.FileNotFoundException;
import java.util.UUID;

final class MediaFiles {
    private MediaFiles() {}
    static boolean validName(String name) {
        return name != null && name.matches("(photo|capture|invite)-[0-9a-f]{32}\\.(jpg|png)");
    }
    static File root(Context context) {
        File dir = new File(context.getCacheDir(), "touch-media");
        if (!dir.isDirectory()) dir.mkdirs();
        return dir;
    }
    static File fresh(Context context, String prefix, String suffix) {
        return new File(root(context), prefix + "-" + UUID.randomUUID().toString().replace("-", "") + suffix);
    }
    static File fromName(Context context, String name) throws FileNotFoundException {
        if (!validName(name)) throw new FileNotFoundException();
        return new File(root(context), name);
    }
    static void purgeOld(Context context) {
        File[] files = root(context).listFiles();
        if (files == null) return;
        long cutoff = System.currentTimeMillis() - 24L * 60 * 60 * 1000;
        for (File file : files) if (validName(file.getName()) && file.lastModified() < cutoff) file.delete();
    }
}
