# ShopLog Architecture

## Architectural direction

ShopLog uses **clean architecture organized feature-first**. Each feature owns its presentation, domain, and data code. The domain layer contains application rules and contracts; the data layer implements those contracts; the presentation layer renders screens and coordinates user actions through **BLoC**.

The local store is **SharedPreferences**. It is accessed only through the data layer, behind a repository implementation. The UI and domain layer must not call `SharedPreferences` directly.

## Product scope

The core app has two screens:

1. **Today's visits** — lists visits recorded for the current local calendar day and exposes each visit's sync state.
2. **Log a visit** — captures shop name, outcome, and an optional note.

Visits must be persisted on the device and survive app restarts. A sync adapter targets a fake endpoint or local stub. A failed attempt leaves the visit locally available and retryable. A shop-front photo and automated sync/retry tests are stretch goals.

## Layers and responsibilities

### Presentation

- Flutter screens and reusable widgets for the two primary screens.
- BLoCs and events/states for loading today's visits, creating visits, showing sync status, and requesting retries.
- The [visit form](lib/features/visits/presentation/pages/log_visit_page.dart) requires nonblank shop and outcome text and accepts an optional multiline note.
- The [visit form BLoC](lib/features/visits/presentation/bloc/visit_form_bloc.dart) receives a submission with the shop name, outcome, and optional note. It emits `saving` while awaiting `LogVisit`, then `saved` on local success or `failure` on a save error. A failed form accepts a new submission. Each form session accepts at most one successful save.
- The [today's visits BLoC](lib/features/visits/presentation/bloc/today_visits_bloc.dart) loads local visits through `GetTodayVisits` when `TodayVisitsRequested` is dispatched, refreshes quietly on `TodayVisitsRefreshed` (triggered when returning from the form or when `GetTodayVisits.changes` notifies of a local write), and retries outstanding visits through `RetryVisitSync` when `TodayVisitsRetryRequested` is dispatched. It starts in `TodayVisitsLoading`, emits `TodayVisitsEmpty` when no visits exist for today or `TodayVisitsData` (with `retrying` and `hasUnsynced` state) when visits are returned, and reports read or retry errors before updating state.
- No storage format or endpoint details in widgets/BLoCs.

### Domain

- The immutable [Visit entity](lib/features/visits/domain/entities/visit.dart) holds a stable ID, UTC creation time, shop name, outcome, optional note, and sync status. A new visit defaults to `pending`. Calling `withSyncStatus` returns a copy with the same ID and visit details.
- The [VisitRepository contract](lib/features/visits/domain/repositories/visit_repository.dart) exposes local reads and saves, sync by visit ID, and retry of outstanding visits across dates. The log operation returns the saved pending visit so the caller can request sync separately.
- [LogVisit](lib/features/visits/domain/usecases/log_visit.dart) awaits the local save, starts a background sync for the saved ID, and returns the saved visit. A failed save propagates to the caller and skips sync. Background sync errors are logged and the saved visit remains available for retry.
- [GetTodayVisits](lib/features/visits/domain/usecases/get_today_visits.dart) reads locally saved visits, selects those whose creation time falls on the current device-local calendar date, and returns them newest first across all sync states. Storage errors propagate to the caller.
- [RetryVisitSync](lib/features/visits/domain/usecases/retry_visit_sync.dart) delegates to `VisitRepository.retryUnsyncedVisits()` and returns its future. The caller can await the retry pass and handle errors. The repository owns visit selection and coordination of overlapping attempts.
- Pure business rules, including which visits belong to today's local date.

### Data

- Repository implementations that coordinate local persistence and sync.
- SharedPreferences data source that serializes and retrieves visits.
- The [VisitSyncAdapter](lib/features/visits/data/datasources/visit_sync_adapter.dart) accepts a saved visit and reports whether delivery succeeded. The [local stub](lib/features/visits/data/datasources/local_visit_sync_stub.dart) returns `unavailable` on the first send of each visit ID and `accepted` on subsequent sends of that ID. Its attempt history lasts for the lifetime of the stub instance. The repository owns persisted sync status.
- Mapping between persisted DTOs and domain entities.

## Suggested feature-first layout

```text
lib/
  app/
    app.dart
    app_dependencies.dart
  features/
    visits/
      data/
        datasources/
        models/
        repositories/
      domain/
        entities/
        repositories/
        usecases/
      presentation/
        bloc/
        pages/
        widgets/
  main.dart
```

This is a target layout, not a claim that these files or layers already exist. Keep related visit functionality together under `features/visits` unless a distinct feature emerges.

## Data and sync flow

1. The visit form validates its input and dispatches a BLoC event.
2. The BLoC calls the `LogVisit` use case, which delegates to `VisitRepository`.
3. The repository creates a visit with a stable identifier, timestamp, and **pending** sync state, then persists it locally before starting sync.
4. The sync adapter attempts to send the visit. Success updates the stored state to **synced**; failure marks it **failed** and leaves it available for retry.
5. The visits screen reads the local repository so it can show records regardless of connectivity. A retry action reattempts eligible unsynced visits and emits updated state.

Persist before network work so a failed request cannot erase the agent's entry. Keep sync behavior behind an interface so the stub can later be replaced without changing the UI or domain rules.

## Persistence notes

SharedPreferences stores small key/value data and is sufficient for this project's requested local persistence. Store a versioned, serializable representation of visits and handle malformed or missing values safely. Do not treat an in-memory list as the source of truth. If visit volume or query needs outgrow simple serialized preferences, revisit the storage choice as a deliberate architecture change.

[VisitRecord](lib/features/visits/data/models/visit_record.dart) maps a visit to a version 1 JSON object containing `version`, `id`, `createdAt`, `shopName`, `outcome`, `note`, and `syncStatus`. It preserves the original ID and writes the UTC timestamp using Dart’s ISO-8601 representation. The status codes are `pending`, `synced`, and `failed`. A missing or null note represents an omitted note. Invalid records and unsupported versions raise `FormatException`.

[VisitLocalDataSource](lib/features/visits/data/datasources/visit_local_data_source.dart) reads the `shoplog.visits` preference through [PreferencesService](lib/core/storage/preferences_service.dart). This service owns the SharedPreferences calls for reading, creating or replacing, and removing a value by key. The visit data source owns the key and record format. Its value is a string containing a JSON array of visit records. An absent key or a stored empty array yields an empty list. A wrong value type, malformed JSON, or invalid record fails the whole read with `FormatException`. Platform read errors propagate to the caller. Reads leave the stored value intact.

`VisitLocalDataSource.saveVisit` queues each read, modification, and write together across data source instances in the app isolate. A new ID appends a visit. An existing ID replaces its record in place. Each caller can await its own write and handle errors. A failed operation leaves later saves eligible to run.

Determine "today" using the device's local calendar. If photo capture is implemented, store the image file in app-managed storage and persist its local path; do not put image bytes into SharedPreferences.

## Dependency direction

```text
presentation -> domain <- data
```

Presentation depends on domain use cases/contracts. Data implements domain contracts. Domain should remain independent of Flutter widgets, BLoC, SharedPreferences, and transport details. Wire concrete data implementations to use cases/BLoCs in the app composition root.

## Implemented foundation

- **Navigation.** Route constants live in `lib/app/routing/app_route_names.dart`. The adjacent `app_router.dart` maps those names to pages and implements push and pop. Feature code calls these methods with `AppRouteNames` constants so navigator changes stay inside the router. `MaterialApp` starts at `AppRouteNames.today`. The two pages live in `features/visits/presentation/pages/`.
- **Theme.** `lib/core/theme/shop_log_theme.dart` assembles the light and dark Material themes. The adjacent `tokens/` directory holds color roles (including sync states), font sizes, typography, radii, and spacing. Shared widget styling lives in `app_component_themes.dart`.
- **Branding.** The Android and iOS launcher icons derive from `assets/shoplog_icon.png`, and both platforms use `ShopLog` as the app display name. Generator settings live in `pubspec.yaml`.
- **Feature dependencies.** The project declares `flutter_bloc` and `shared_preferences`. The [StoredVisitRepository](lib/features/visits/data/repositories/stored_visit_repository.dart) implements the visit repository contract. It assigns a random 128-bit ID and a creation timestamp on the device, awaits the pending visit’s local save, and delegates reads to the same data source. Its `syncVisit` method reads the saved visit by ID, skips synced visits, and persists the delivery result through the same data source. An unknown ID raises a state error. A transport exception marks the visit failed and propagates to the caller. `retryUnsyncedVisits` attempts the pending and failed IDs from a snapshot across all dates. Overlapping batch calls share a pass, and overlapping sends for the same ID share one attempt through the same repository instance. A batch waits for all attempts before reporting an error. The [app composition root](lib/app/app_dependencies.dart) sits above the navigator. On first use it creates one repository with a preferences-backed visit store and a local sync stub. Routes can resolve `LogVisit`, `GetTodayVisits`, and `RetryVisitSync` by type through `context.read`. All three use the same repository for the lifetime of the app widget tree. The form route creates a VisitFormBloc using LogVisit. The page disables submission during a save, keeps its fields on failure, and returns through AppRouter after local success. The today route creates a TodayVisitsBloc using GetTodayVisits and RetryVisitSync, and renders loading, empty, error-retry, and visit-list states (including labeled sync status badges using the theme's status colors and a `Retry sync` action whenever unsynced visits exist) in [TodayVisitsPage](lib/features/visits/presentation/pages/today_visits_page.dart).
- **Testing.** Unit, BLoC, and widget tests cover JSON mapping, `VisitLocalDataSource`, `StoredVisitRepository`, domain use cases (`LogVisit`, `GetTodayVisits`), `VisitFormBloc`, `TodayVisitsBloc`, `LogVisitPage`, `TodayVisitsPage`, and navigation. For the stretch-goal retry test, simulate a failed send followed by success with `mocktail`, assert the same locally saved visit is retried, and use `bloc_test` to check the resulting state changes.
