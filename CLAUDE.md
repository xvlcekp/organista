# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Organista is a Flutter app for Slovak organists. It lets users manage playlists of music sheets (PDF, image, MusicXML formats), view them full-screen, transpose MusicXML digitally, and export playlists to PDF. Backend is Firebase (Firestore, Storage, Auth, AppCheck, Analytics).

## Common Commands

```bash
# Run the app
flutter run

# Run all tests
flutter test

# Run a single test file
flutter test test/features/show_music_sheet/hooks/pdf_load_result_test.dart

# Analyze code
flutter analyze

# Format code (line-length=120 is enforced by pre-commit hook)
dart format --line-length=120 lib/ test/

# Generate mocks (after adding @GenerateMocks annotations)
dart run build_runner build --delete-conflicting-outputs

# Update Firebase Functions JS dependencies
cd functions/ && npm update

# Regenerate app icons (after changing assets/images/organista_icon.png)
dart run flutter_launcher_icons:generate

# Regenerate native splash screen
dart run flutter_native_splash:create
```

## Architecture

### State Management

BLoC/Cubit pattern throughout. Each feature follows the structure:

- `bloc/` or `cubit/` — state, events, and the bloc/cubit class
- `view/` — Flutter widgets that consume the bloc/cubit
- `error/` — feature-specific error types (where applicable)

Global blocs provided at the `App` level: `AuthBloc`, `PlaylistBloc`, `AddEditMusicSheetCubit`, `SettingsCubit`.

### Layer Structure

```
lib/
  main.dart               — Firebase/Sentry init, entry point
  views/app_repository.dart — Provides repositories via RepositoryProvider
  views/app.dart          — Provides global blocs, routes between Login/Register/PlaylistPage
  features/               — Feature modules (auth, playlists, repositories, music sheets, settings, etc.)
  repositories/           — Firebase data layer (FirebaseFirestoreRepository, FirebaseStorageRepository, SettingsRepository)
  services/               — Auth, wakelock, playlist-to-PDF export, MusicXML→PNG conversion
  managers/               — PersistentCacheManager, StreamManager
  models/                 — Domain models (MusicSheet, Playlist, Repository, MediaType, etc.)
  config/                 — AppTheme, AppConstants, ConfigController
  l10n/                   — Localizations (SK primary, EN secondary)
```

### Key Design Decisions

**Repositories** are injected via `RepositoryProvider` at the top of the widget tree. Features access them with `context.read<FirebaseFirestoreRepository>()`.

**Authentication flow**: `AuthBloc` drives navigation — `AuthStateLoggedOut` → `LoginView`, `AuthStateLoggedIn` → `PlaylistPage`, `AuthStateIsInRegistrationView` → `RegisterView`.

**Music sheet types**: `MediaType` enum (`image`, `pdf`, `musicxml`). MusicXML is rendered in a WebView with transpose controls. PDFs use `pdfx`. Images use `cached_network_image`/`photo_view`.

**Playlist PDF export**: `ExportPlaylistService` resolves each sheet to a *list* of local file paths and hands them to `PdfCombiner`, which accepts PDFs and images directly. MusicXML has no such path, so `MusicXmlToPngConverter` renders it with OSMD in a headless `WebViewController` and rasterizes one PNG per page, honoring the sheet's saved transposition. The export WebView is never attached to the widget tree, so the export page lays itself out at a fixed pixel width (A4 portrait) instead of relying on the viewport. `assets/html/musicXml_display.html` is shared by the viewer and the export: `exportSheetToPng()` posts pages over `ExportChannel` as chunked base64 (platform messages have a size limit), and `MusicXmlExportMessageAssembler` reassembles the chunks. Because that file is shared, viewer-only JS channels such as `TransposeChannel` must be guarded with `typeof ... !== 'undefined'`. A sheet that fails to download or convert is logged and skipped; the export continues with the remaining sheets.

**Cache management**: `PersistentCacheManager` uses the stock `flutter_cache_manager` package from pub.dev (no override needed since 3.4.2, which fixed upstream cache-cleanup bugs). Files are stored in the app's Application Support directory (not the OS temp cache) via `PersistentFileSystem` to prevent OS-initiated eviction — that part is unrelated to the cleanup fix and still required.

**Firebase Streams**: `StreamManager.instance` tracks active Firestore listeners so they can all be cancelled before account deletion (prevents permission-denied errors).

**Playlist streams must deliver local (pending) writes — do not re-add a `hasPendingWrites` filter.** `getPlaylistStream` and `getPlaylistsStream` use plain `.snapshots()`; the `.where((event) => !event.metadata.hasPendingWrites)` filter (added in commit `b353e60` to avoid a write emitting twice: local echo + server ack) was deliberately removed. Offline, the local echo is the *only* snapshot there is: with the filter, a cached sheet added to a playlist offline is saved by Firestore but never appears in the UI until the device is back online, which looks like the add failed. Without the filter, offline adds show instantly, and so will deletes and reorders once their handlers stop awaiting the write (a Firestore write future completes only on server acknowledgement, so offline handlers must fire it with `unawaited` and let the stream update the UI). The cost of the double emission is nil in practice: the bloc states are Equatable, so the server echo with identical data is skipped before any rebuild; the only remaining extra rebuild is on playlist creation, where the server fills in `createdAt`. The log volume that motivated the filter was already fixed by downgrading the per-snapshot logs to debug.

**Network state**: `ConnectivityService` (lib/services/connectivity) is the single source of truth (`isOnline`, `onlineChanges`); `ConnectivityCubit` only mirrors it for widgets. Blocs read the service directly. Use it only for operations that genuinely need a network (Storage uploads, PDF export of uncached sheets, viewer error messages, adding *uncached* sheets to a playlist). Never pre-check connectivity before a plain Firestore write — Firestore queues those offline natively.

**Error tracking**: Sentry. Captured via `Sentry.captureException()` in catch blocks and automatically via `SentryWidget` wrapper. `SentryWidget` wraps the root widget in `main.dart`. `logger.e` and `logger.f` also report to Sentry (`CustomLogger`), so a failure the app cannot prevent is logged with `logger.w`: the device is offline, or the platform cannot read a file the user picked (`isPdfFetchFailure` and `isUnreadablePdf` in `pdf_load_result.dart`). Firebase Auth failures become `AuthError`s through the tables in `auth_error.dart`: `authErrorMapping` by error code, `authErrorMessageMapping` by message for failures Firebase reports only as `unknown`. Add an entry there instead of a special case, and only for a message seen in production. ORGANISTA-81 (`RenderBox was not laid out` from `PopupMenuButton`) is a Flutter bug on Android 14, still present in Flutter 3.50.4, and is deliberately not worked around: 2 events from 1 user by 2026-12-28, and the menu opens on the next tap.

### Testing Patterns

- BLoC logic: `bloc_test` package
- Firebase: `fake_cloud_firestore` for Firestore, `mockito`/`mocktail` for Storage/other services
- Generated mocks: `.mocks.dart` files alongside test files, regenerated via `build_runner`
- WebView-backed code: swap `WebViewPlatform.instance` for a fake that replays scripted JS-channel messages (see `test/services/music_xml_converter/music_xml_to_png_converter_test.dart`) — no real WebView or platform channel needed
- The JavaScript in `assets/html/` has no test harness; it is only exercised manually in the app
- `firebaseInitialize()` is factored out of `main()` for reuse in integration tests

## Code Style

- Line length: **120 characters** (enforced by pre-commit hook and formatter config in `analysis_options.yaml`)
- Trailing commas: preserved (formatter config)
- Linting: `flutter_lints` + `bloc_lint/recommended` + `dart_code_metrics` rules (see `analysis_options.yaml`)
- No magic numbers — extract to `AppConstants`
- One class per file

## User Guide (docs/user-guide/)

The Slovak end-user guide lives in `docs/user-guide/` (MkDocs Material, config in `mkdocs.yml`). It is deployed to GitHub Pages by `.github/workflows/docs.yml` on every push to `main` that touches it.

**IMPORTANT: every user-facing feature change (new feature, changed flow, renamed UI label) must update the corresponding page in `docs/user-guide/` in the same branch.** Use the exact Slovak strings from `lib/l10n/app_sk.arb` when referring to UI elements. Screenshots live in `docs/user-guide/assets/screenshots/` (540px wide, captured on an Android emulator with the `demo@organista.app` account), short screen recordings in `docs/user-guide/assets/videos/` (MP4, embedded with `<video autoplay loop muted playsinline controls>`).

Preview locally: `pip install mkdocs-material && mkdocs serve` → http://127.0.0.1:8000/organista/. Verify with `mkdocs build --strict` before pushing.

`docs/user-guide/whats-new.md` is the **single source of truth for product highlights/release notes** (per-version feature showcases with images/videos in `docs/user-guide/assets/whats-new/<version>/`). README deliberately only links to it — do not re-add a changelog section to README. Raw HTML `<img>`/`<video>` tags in MkDocs pages need `../assets/...` paths (MkDocs only rewrites Markdown image paths, not raw HTML). Every feature table in `whats-new.md` (three columns: titles, images, descriptions) must be wrapped in `<div class="feature-grid">…</div>`; `stylesheets/extra.css` stacks those cells one feature under another on phones.

## Store screenshots (docs/screenshots/)

App Store and Google Play listing images are generated by `tools/store-screenshots/` (see its README):
raw captures from the Android phone emulator and the iPad simulator in `docs/screenshots/raw/`, composed
with Slovak captions into every required canvas size in `docs/screenshots/store/<target>/`. Re-run the
capture scripts and `compose.py` after a visible UI change before a release.

## iOS Swift Package Manager lockfile (MANDATORY after any pubspec.yaml change)

iOS uses Swift Package Manager only; CocoaPods was removed with the Flutter 3.47 upgrade (no `Podfile`, no `pod`
commands). The native iOS lockfile is `Package.resolved`, kept twice with identical content:
`ios/Runner.xcworkspace/xcshareddata/swiftpm/` and `ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/`.

**Every time `pubspec.yaml` or `pubspec.lock` changes (adding/removing/upgrading a package, `flutter pub upgrade`, Flutter SDK bump), run an iOS build so Xcode re-resolves the packages, and include any `Package.resolved` change in the same diff.** A stale native lockfile was the #1 cause of failed Codemagic iOS release builds in the CocoaPods era (commit `8d94589` "forgot to update cocopods").

```bash
flutter pub get
flutter build ios --debug --no-codesign
git status ios/   # Package.resolved shows up as modified if a native SDK version changed
```

Plugins pin their native SDKs in their own `Package.swift` (e.g. firebase_core pins `firebase-ios-sdk` with `exact:`), so Firebase iOS follows the FlutterFire plugin versions. If a local iOS build fails with "has different definitions in different modules" after a plugin upgrade, run `flutter clean` and delete `~/Library/Developer/Xcode/DerivedData/Runner-*`. Never finish a pubspec-related task without mentioning the `Package.resolved` state in the summary.

## GitHub Actions versions

`.github/dependabot.yml` opens one grouped `chore(deps)` PR per month that bumps the `uses:` versions in
`.github/workflows/`. Actions nested inside another action (e.g. `actions/github-script` inside
`codecov/codecov-action`) can only be updated by bumping that parent action. Before merging a major bump, read its
release notes for breaking changes. Dart packages are not managed by Dependabot because of the iOS lockfile rule above.

## Releasing

1. Update `CHANGELOG.md` and add a version section to `docs/user-guide/whats-new.md` (product highlights)
2. Bump version in `pubspec.yaml`
3. **Run an iOS build to refresh `Package.resolved`** (see the section above) and make sure any change is part of the release diff
4. Commit and push, then create a GitHub release tag
5. Codemagic automatically builds and distributes on a release tag (via Shorebird integration)

## Android Signing (local only)

Keystore property files in `android/app/keystore/` are gitignored. Create them locally — see README for exact format. Codemagic uses its own native signing and ignores these.

## Firebase Functions

`functions/index.js` contains a Cloud Function (`deleteStorageFilesOnDocDelete`) that auto-deletes Storage files when a Firestore `musicSheet` document is deleted. After deploying, remove stale artifacts from Google Artifact Registry.

## Credentials in CI

`assets/config/credentials.json` and `android/app/google_services.json` are stored as base64-encoded GitHub secrets (`CREDENTIALS_JSON_BASE64`, `GOOGLE_SERVICES_JSON_BASE64`). After changing either file locally, re-encode it with `openssl base64 < <file> | tr -d '\n'` and update the secret.

Never commit anything, I always want to review the diffs and commit manually.
