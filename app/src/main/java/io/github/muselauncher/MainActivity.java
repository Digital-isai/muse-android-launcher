package io.github.muselauncher;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.widget.EditText;
import android.widget.Toast;

/** Opens muse.ai in the user's own browser. Never sees logins, cookies or chats. */
public class MainActivity extends Activity {

    private static final Uri MUSE_URL = Uri.parse("https://muse.ai/");
    private static final String CUSTOM_TAB_SESSION = "android.support.customtabs.extra.SESSION";

    private EditText taskInput;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);
        taskInput = findViewById(R.id.task_input);
        findViewById(R.id.open_button).setOnClickListener(v -> copyTaskAndOpen());
        if (savedInstanceState == null) {
            fillFromShare(getIntent());
        }
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        fillFromShare(intent);
    }

    private void fillFromShare(Intent intent) {
        if (!Intent.ACTION_SEND.equals(intent.getAction())) {
            return;
        }
        CharSequence shared = intent.getCharSequenceExtra(Intent.EXTRA_TEXT);
        if (shared != null) {
            taskInput.setText(shared);
            taskInput.setSelection(taskInput.length());
        }
    }

    private void copyTaskAndOpen() {
        String task = taskInput.getText().toString().trim();
        if (!task.isEmpty()) {
            ClipboardManager clipboard = getSystemService(ClipboardManager.class);
            clipboard.setPrimaryClip(ClipData.newPlainText("Muse task", task));
            Toast.makeText(this, R.string.copied, Toast.LENGTH_LONG).show();
        }
        openMuse();
    }

    private void openMuse() {
        // The null session extra asks the browser for a Custom Tab; browsers
        // without Custom Tabs support ignore it and open a normal tab.
        Bundle extras = new Bundle();
        extras.putBinder(CUSTOM_TAB_SESSION, null);
        Intent intent = new Intent(Intent.ACTION_VIEW, MUSE_URL).putExtras(extras);
        try {
            startActivity(intent);
        } catch (ActivityNotFoundException e) {
            Toast.makeText(this, R.string.no_browser, Toast.LENGTH_LONG).show();
        }
    }
}
