package studio.mundymorning.media;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.os.Bundle;

/** Exported only to open an invitation; never consumes arbitrary intent data or opens files. */
public final class InviteActivity extends Activity {
    static final String PREFS = "touch_media_inbox";
    static final String KEY = "pending_invite";

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        String invite = getIntent().getDataString();
        if (InviteQr.valid(invite)) {
            getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, invite).commit();
            Intent game = getPackageManager().getLaunchIntentForPackage(getPackageName());
            if (game != null) startActivity(game.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_SINGLE_TOP));
        }
        finish();
    }
}
