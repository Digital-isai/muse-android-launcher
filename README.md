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

## Get the APK

1. Push this folder to a GitHub repository, on the `main` branch.
2. Open **Actions**, then **Build APK**, then the latest run.
3. Download `muse-launcher-apk`, unzip it and install the APK on your phone.

To publish a release with the APK attached:

```bash
git tag v1.0.0
git push origin v1.0.0
```

These are debug-signed builds. Each build may have a different signature, so uninstall the old version before installing a new one.

## Tests

Every push runs the APK on Android 8, 12 and 15 emulators: launch, dark mode, sharing, rotation, long text, opening the browser and having no browser. Results and screenshots are on the `test-results` branch.

## Build locally

You need JDK 17, Gradle 8.9 and Android SDK 35.

```bash
gradle assembleDebug
```

Requires Android 8.0 or newer.
