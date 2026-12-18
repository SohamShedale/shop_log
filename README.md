# ShopLog

ShopLog is a Flutter app for field agents who visit small shops and need to record each visit even when mobile connectivity is unreliable. The intended workflow is quick: record the shop name, visit outcome, and an optional note, then review the visits logged today.

## Product goals

- Keep visit records on the device so they remain available after the app is closed or restarted.
- Show whether each visit has synced.
- Send unsynced visits to a fake endpoint or local sync stub, and allow failed sync attempts to be retried.
- Keep the main experience focused on two screens: today's visits and the visit form.

Implemented stretch goals include an optional shop-front photo per visit, a repository sync-and-retry test, and a [screen recording](docs/shoplog_demo.mp4) demonstrating visit logging, cold restart, sync status, and retry.

## Architecture

The app uses clean architecture organized by feature, BLoC for presentation state, and SharedPreferences for local persistence. See [ARCHITECTURE.md](ARCHITECTURE.md) for the layer boundaries, data flow, and folder layout.

## Development

The app currently opens today's visits—showing a loading indicator, an empty or error state, or today's saved visits with labeled sync status indicators and optional shop-front photos—and can navigate to the visit form screen. The form accepts a shop name, a written outcome, an optional note, and an optional shop-front photo stored in app-managed files (showing a preview before saving and a fallback placeholder on the list if a photo file is missing). Saving a visit returns to today’s screen after the local write succeeds, and the list refreshes after saving and when stored sync statuses update. When any saved visit for today is pending or failed (including after reopening the app), a `Retry sync` action lets the user retry unsynced visits through the sync stub. If saving fails, the form keeps the entered details for retry. The app follows the system light or dark theme and uses the ShopLog launcher icon on Android and iOS.

Run the app with the Flutter SDK:

```sh
flutter pub get
flutter run
```

Run the unit, BLoC, and widget tests with `flutter test`. The project uses `flutter_bloc` for state management, `shared_preferences` for local storage, `image_picker`, `path_provider`, and `permission_handler` for shop-front photos, and `bloc_test` and `mocktail` in the test suite (including repository sync/retry coverage).

Watch the [ShopLog demo recording](docs/shoplog_demo.mp4) for a short walkthrough of logging a visit, cold-restarting the app, checking sync status, and retrying sync.

To update the mobile launcher icons, replace `assets/shoplog_icon.png` and run `dart run flutter_launcher_icons`.

## Project guidance

[AGENTS.md](AGENTS.md) gives AI coding tools project-specific context and implementation constraints. Treat it and the architecture document as descriptions of intended behavior; verify the current source before stating that a feature exists.
