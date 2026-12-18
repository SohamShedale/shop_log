# ShopLog

ShopLog is a Flutter app for field agents who visit small shops and need to record each visit even when mobile connectivity is unreliable. The intended workflow is quick: record the shop name, visit outcome, and an optional note, then review the visits logged today.

## Product goals

- Keep visit records on the device so they remain available after the app is closed or restarted.
- Show whether each visit has synced.
- Send unsynced visits to a fake endpoint or local sync stub, and allow failed sync attempts to be retried.
- Keep the main experience focused on two screens: today's visits and the visit form.

Stretch goals include a shop-front photo, a sync and retry test, and a short screen recording linked from this README. They are not represented as implemented features until the application code supports them.

## Architecture

The app uses clean architecture organized by feature, BLoC for presentation state, and SharedPreferences for local persistence. See [ARCHITECTURE.md](ARCHITECTURE.md) for the layer boundaries, data flow, and folder layout.

## Development

The app currently opens today's visits—showing a loading indicator, an empty or error state, or today's saved visits with labeled sync status indicators—and can navigate to the visit form screen. The form accepts a shop name, a written outcome, and an optional note. Saving a visit returns to today’s screen after the local write succeeds, and the list refreshes after saving and when stored sync statuses update. When any saved visit for today is pending or failed (including after reopening the app), a `Retry sync` action lets the user retry unsynced visits through the sync stub. If saving fails, the form keeps the entered details for retry. The app follows the system light or dark theme and uses the ShopLog launcher icon on Android and iOS.

Run the app with the Flutter SDK:

```sh
flutter pub get
flutter run
```

Run the unit, BLoC, and widget tests with `flutter test`. The project uses `flutter_bloc` for state management, `shared_preferences` for local storage, and `bloc_test` and `mocktail` in the test suite (with an additional stretch-goal repository sync/retry test planned).

To update the mobile launcher icons, replace `assets/shoplog_icon.png` and run `dart run flutter_launcher_icons`.

## Project guidance

[AGENTS.md](AGENTS.md) gives AI coding tools project-specific context and implementation constraints. Treat it and the architecture document as descriptions of intended behavior; verify the current source before stating that a feature exists.
