# ShopLog

ShopLog is a Flutter app for field agents who visit small shops and need to record each visit even when mobile connectivity is unreliable. The intended workflow is quick: record the shop name, visit outcome, and an optional note, then review the visits logged today.

## Product goals

- Keep visit records on the device so they remain available after the app is closed or restarted.
- Show whether each visit has synced.
- Send unsynced visits to a fake endpoint or local sync stub, and allow failed sync attempts to be retried.
- Keep the main experience focused on two screens: today's visits and the visit form.

Taking a shop-front photo and adding automated sync/retry coverage are stretch goals. They are not represented as implemented features until the application code supports them.

## Architecture

The planned app structure uses clean architecture organized by feature, BLoC for presentation state, and SharedPreferences for local persistence. See [ARCHITECTURE.md](ARCHITECTURE.md) for the layer boundaries, data flow, and proposed folder layout.

## Development

This repository currently contains the Flutter starter project. Add or update dependencies in `pubspec.yaml` as implementation work begins. Typical Flutter commands are:

```sh
flutter pub get
flutter run
```

## Project guidance

[AGENTS.md](AGENTS.md) gives AI coding tools project-specific context and implementation constraints. Treat it and the architecture document as descriptions of intended behavior; verify the current source before stating that a feature exists.
