# FlexInventory

A universal inventory engine -- categories, tags, custom attributes,
flexible units, and stock tracking that adapt to any profession or
personal use case.

## Running the iOS app

See the project's build notes for the current setup (Xcode + CocoaPods,
signing with a personal Apple ID for local testing).

## Running / building the web app (PWA)

This repo's `lib/` code is shared between the iOS app and a web build.
A few native-only features are automatically skipped on web (see
"Platform differences" below).

### One-time setup (run locally, not from this chat)

The `web/` folder in this repo only contains customized files
(`manifest.json`, this workflow). Flutter needs to generate the rest
(the version-matched bootstrap scripts, default icons, etc.) itself:

```
flutter create --platforms=web .
```

This only touches the `web/` folder -- it won't touch `lib/`, `ios/`,
or `android/`. After running it, open `web/index.html` and:

1. Confirm `web/manifest.json` still matches the one already committed
   in this repo (title "FlexInventory", theme color `#D9A441`). If
   `flutter create` overwrote it with a default, restore this repo's
   version from git.
2. Add these lines inside `<head>`, if they aren't already there --
   they're what makes "Add to Home Screen" work well on iOS Safari
   specifically (the manifest.json above covers Android/Chrome):

   ```html
   <meta name="apple-mobile-web-app-capable" content="yes">
   <meta name="apple-mobile-web-app-status-bar-style" content="default">
   <meta name="apple-mobile-web-app-title" content="FlexInventory">
   <link rel="apple-touch-icon" href="icons/Icon-192.png">
   ```
3. Add real icon files at `web/icons/Icon-192.png`,
   `Icon-512.png`, `Icon-maskable-192.png`, `Icon-maskable-512.png`
   (192x192 / 512x512 PNGs -- the maskable ones need extra padding
   around the logo since Android crops them into a circle/shape).

### Building locally

```
flutter pub get
flutter build web --release
```

Output goes to `build/web/` -- open `build/web/index.html` via a local
server (not `file://`) to test, e.g. `python3 -m http.server` from
inside that folder.

### Deploying to GitHub Pages

`.github/workflows/deploy.yml` builds and deploys automatically on
every push to `main`. After your first push:

1. Repo Settings -> Pages -> Source: select the `gh-pages` branch
   (created automatically by the workflow after its first run).
2. Your app will be live at `https://<username>.github.io/<repo-name>/`.

The workflow passes `--base-href /<repo-name>/` automatically so
asset paths resolve correctly under that subpath.

**I haven't been able to run `flutter build web` myself to confirm
this compiles clean** -- there's no Flutter SDK or pub.dev access in
the sandbox this was written in. The Dart code has been prepared to
avoid the platform-specific APIs (`dart:io`, native file paths) that
would definitely break a web build, but it's realistic that the first
GitHub Actions run surfaces something to fix, the same way the iOS
build did.

## Platform differences

- **Local notifications** (low-stock alerts) only fire on iOS --
  `flutter_local_notifications` has no web implementation, so this is
  skipped there; the in-app badges on Purchases/Home still work
  everywhere.
- **Data persistence**: iOS saves to a real file on disk (atomic
  writes); web saves to browser local storage. Both are automatic and
  need no user action.
- **Photos**: on web, "Take photo / Choose from library" uses the
  browser's file picker instead of the native camera roll.
- **Backup/Import**: works identically everywhere -- Settings ->
  Backup saves/shares a `.json` file; Settings -> Import data reads
  one back in (file picker or paste).
