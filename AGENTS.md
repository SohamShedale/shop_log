# AI Agent Context

## Project purpose

ShopLog is a Flutter mobile app for field agents visiting small shops. It should let agents log visits reliably when connectivity is poor and review the visits recorded today. Read [README.md](README.md) for the product summary and [ARCHITECTURE.md](ARCHITECTURE.md) for the intended structure and data flow.

## Requirements

- Two primary screens: today's visits and a visit form.
- A visit captures shop name, outcome, and a note.
- Visits are saved on-device and survive app restarts.
- Each visit communicates whether it has synced.
- Sync uses a fake endpoint or local stub; failed attempts remain available for retry.
- Stretch goals: shop-front photo per visit and a test of sync/retry behavior.

## Agreed technical direction

- Flutter and Dart.
- Clean architecture organized feature-first.
- BLoC for state management.
- SharedPreferences for local visit persistence, accessed through the data layer and repository.
- Keep sync behind a data-layer abstraction so the stub can be replaced independently.

These are architectural decisions and requirements, not proof that implementation is complete. Check source files and `pubspec.yaml` before claiming a feature or package is present. The repository may still be at the Flutter starter stage.

## Working rules

- Preserve the two-screen, offline-first workflow and prioritize saving a visit locally before attempting sync.
- Keep presentation, domain, and data responsibilities separate. Do not access SharedPreferences from a widget or BLoC.
- Do not introduce a real backend, authentication, analytics, or extra product scope without an explicit requirement.
- If implementing photo capture, persist the image in app-managed file storage and keep only a path/reference in visit data; avoid putting image bytes in SharedPreferences.
- Respect existing project conventions and inspect relevant files before editing. Keep changes focused and explain any necessary deviation from the architecture docs.
- Do not claim tests, features, or dependencies exist unless the repository confirms it.
- Keep documentation aligned with the actual implementation. Clearly label planned work and stretch goals as such.
