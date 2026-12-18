package studio.mundymorning.media;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.database.Cursor;
import android.database.MatrixCursor;
import android.net.Uri;
import android.os.ParcelFileDescriptor;
import android.provider.OpenableColumns;
import java.io.File;
import java.io.FileNotFoundException;

public final class ShareProvider extends ContentProvider {
    static Uri uri(android.content.Context context, File file) {
        return new Uri.Builder().scheme("content").authority(context.getPackageName() + ".touchmedia")
            .appendPath(file.getName()).build();
    }
    @Override public boolean onCreate() { return true; }
    private File file(Uri uri) throws FileNotFoundException {
        if (uri.getPathSegments().size() != 1) throw new FileNotFoundException();
        return MediaFiles.fromName(getContext(), uri.getLastPathSegment());
    }
    @Override public ParcelFileDescriptor openFile(Uri uri, String mode) throws FileNotFoundException {
        File file = file(uri);
        if (file.getName().startsWith("invite-") && "r".equals(mode))
            return ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY);
        if (file.getName().startsWith("capture-") && file.isFile())
            return ParcelFileDescriptor.open(file, ParcelFileDescriptor.parseMode(mode));
        throw new FileNotFoundException();
    }
    @Override public String getType(Uri uri) {
        String name = uri.getLastPathSegment();
        if (name == null) return null;
        if (name.startsWith("invite-")) return "image/png";
        if (name.startsWith("capture-")) return "image/jpeg";
        return null;
    }
    @Override public Cursor query(Uri uri, String[] projection, String selection, String[] args, String order) {
        try {
            File file = file(uri);
            String[] cols = projection == null ? new String[]{OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE} : projection;
            MatrixCursor c = new MatrixCursor(cols);
            Object[] row = new Object[cols.length];
            for (int i = 0; i < cols.length; i++) {
                if (OpenableColumns.DISPLAY_NAME.equals(cols[i])) row[i] = file.getName().startsWith("invite-") ? "Touch-Fairways-invite.png" : "Camera.jpg";
                else if (OpenableColumns.SIZE.equals(cols[i])) row[i] = file.length();
            }
            c.addRow(row);
            return c;
        } catch (FileNotFoundException e) { return null; }
    }
    @Override public Uri insert(Uri uri, ContentValues values) { throw new UnsupportedOperationException(); }
    @Override public int update(Uri uri, ContentValues values, String selection, String[] args) { throw new UnsupportedOperationException(); }
    @Override public int delete(Uri uri, String selection, String[] args) { throw new UnsupportedOperationException(); }
}
