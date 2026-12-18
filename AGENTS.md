# AI Agent Context

## Project purpose

ShopLog is a Flutter mobile app for field agents visiting small shops. It should let agents log visits reliably when connectivity is poor and review the visits recorded today. Read [README.md](README.md) for the product summary and [ARCHITECTURE.md](ARCHITECTURE.md) for the intended structure and data flow.

## Requirements

- Two primary screens: today's visits and a visit form.
- A visit captures shop name, outcome, and a note.
- Visits are saved on-device and survive app restarts.
- Each visit communicates whether it has synced.
- Sync uses a fake endpoint or local stub; failed attempts remain available for retry.
- Stretch goals: shop-front photo per visit, a test of sync/retry behavior, and a screen recording linked from the README.

## Agreed technical direction

- Flutter and Dart.
- Clean architecture organized feature-first.
- BLoC for state management.
- SharedPreferences for local visit persistence, accessed through the data layer and repository.
- Keep sync behind a data-layer abstraction so the stub can be replaced independently.

## Working rules

- Give each shared operation one owner. Reuse the existing service or handler across features.
- Route preference reads, writes, updates, and removals through `lib/core/storage/preferences_service.dart`. Feature data sources own their keys, record formats, and business-specific updates.
- When a feature needs explicit OS permission checks or requests, centralize them in a permission service and call it from that feature.

- Import project libraries using `package:shop_log/...` paths.
- Define route names in `lib/app/routing/app_route_names.dart` and register their page builders in `app_router.dart`. Navigate through `AppRouter.push(context, AppRouteNames.logVisit)` and return through `AppRouter.pop(context)`. Keep feature pages under `lib/features/visits/presentation/pages/`.
- Reuse the system light and dark themes, component styles, and tokens in `lib/core/theme/`.
- Use `assets/shoplog_icon.png` as the source for mobile launcher icons.
- Use the declared `flutter_bloc` and `shared_preferences` packages for visit implementation. The visit form submits validated inputs through its route-scoped VisitFormBloc. Today's list renders saved visits with labeled sync status indicators, empty, and error states from TodayVisitsBloc, refreshes after saving or stored sync status updates, and offers a `Retry sync` action through RetryVisitSync whenever unsynced visits are present. Use `flutter_test`, `bloc_test`, and `mocktail` for the planned sync and retry coverage.
- Preserve the two-screen, offline-first workflow and prioritize saving a visit locally before attempting sync.
- Keep presentation, domain, and data responsibilities separate. Do not access SharedPreferences from a widget or BLoC.
- Do not introduce a real backend, authentication, analytics, or extra product scope without an explicit requirement.
- If implementing photo capture, persist the image in app-managed file storage and keep only a path/reference in visit data; avoid putting image bytes in SharedPreferences.
- Respect existing project conventions and inspect relevant files before editing. Keep changes focused and explain any necessary deviation from the architecture docs.
- Do not claim tests, features, or dependencies exist unless the repository confirms it.
- Keep documentation aligned with the actual implementation. Clearly label planned work and stretch goals as such.
