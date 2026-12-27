# Launcher for Muse (Android)

A small, unofficial Android app that opens [muse.ai](https://muse.ai) from your home screen.

Not made by, endorsed by or linked to Meta. "Muse" is Meta's product. When Meta's own Android app reaches your country, use that instead.

## What it does

- Opens Muse in a tab of your own browser, so an existing sign-in is reused.
- Lets you type a task first. The app copies it and opens Muse, and you paste it there.
- Adds "Send to Muse" to the Android share menu for text and links.

It asks for no permissions and never sees your password, cookies or chats.

## What it can't do

- It doesn't bypass country limits. If muse.ai isn't open to your account or country, it won't work here either.
- It has no features of the native iPhone app beyond what the website offers.

## Install

1. On your Android phone, download `muse-launcher.apk` from the [latest release](https://github.com/Digital-isai/muse-android-launcher/releases/latest).
2. Open the file and allow installs from your browser when Android asks.
3. Open the app and tap **Open Muse**, then sign in with your own Meta account. Meta requires users to be 18 or older.

You can also skip the app: open muse.ai in Chrome and choose **Add to Home screen**.

The APK is debug-signed, and each build may have a different signature. Uninstall the old version before installing a new one.

## Tests

Every push runs the APK on Android 8, 12 and 15 emulators: launch, dark mode, sharing, rotation, long text, opening the browser and having no browser. Results and screenshots are on the `test-results` branch.

## Build locally

You need JDK 17, Gradle 8.9 and Android SDK 35.

```bash
gradle assembleDebug
```

Requires Android 8.0 or newer.
