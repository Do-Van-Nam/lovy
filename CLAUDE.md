# CLAUDE.md

Guidance for Claude Code (claude.ai/code) when working in this repository.

## Project

**Lovy** — a Flutter app for couples to keep their memories: a day counter
since they got together, photos sent to each other, and a shared memory
archive. Vietnamese-first, with English available.

The UI is a port of the **Couple App** document on Claude Design, built on
the *Locket* design system (one pink accent over light or dark surfaces).
`lib/shared/widgets/ds/` mirrors that system's CSS component-for-component.

## Flutter SDK

This project uses **fvm** pinned to **3.44.0** (Dart 3.12.0), per `.fvmrc`.
Always use `fvm flutter` and `fvm dart` rather than bare `flutter` / `dart`,
so commands run against the pinned SDK and not whatever is on PATH.

## Commands

```bash
fvm flutter pub get                                # install deps
fvm flutter gen-l10n                               # regenerate localization from ARB
fvm flutter run                                    # run the app
fvm flutter build apk --release                    # Android release
fvm flutter build ios --release                    # iOS release
fvm flutter build web --release                    # web build
```

**Do NOT run `fvm flutter analyze` or `dart format`** — not after finishing a
task, and not partway through one. The user runs both themselves. This holds
especially on long multi-step tasks: never analyze or format between steps to
"check progress" — it is slow and the user gets the same information at the
end anyway. The same goes for using a build (`fvm flutter build …`) as a
stand-in compile check: don't.

**Defer `fvm flutter gen-l10n` to the very end of a multi-step task.** Add ARB
keys as you go, then generate once when all the edits are done — not after
each key.

**There is currently no code generation in this project.** Riverpod providers
are written by hand (no `riverpod_generator`), and models use plain
`fromJson`/`toJson` rather than Freezed, so there is no `build_runner` step
and none of its packages are dependencies. Keep it that way — adding codegen
would reintroduce a build step for no benefit at this size.

If codegen ever is introduced, these rules apply from that point on:

- **Defer it to the very end of a multi-step task.** When several steps each
  add or change generated sources, do not run `build_runner` after each one.
  Finish all the edits first, then do a single run with one `--build-filter`
  per generated output accumulated across the whole task.
- **Never run a full `build_runner build`** (no `--build-filter`, or
  `--delete-conflicting-outputs` alone) — it walks the whole project and is
  slow and wasteful for a targeted change. Always pass one
  `--build-filter="<path>"` per generated output file (`.g.dart` /
  `.freezed.dart`) matching the `.dart` source(s) you actually edited:

  ```bash
  fvm dart run build_runner build --build-filter="lib/data/models/memory.g.dart"
  ```

- If a change touches a Freezed class with both `part '*.freezed.dart'` and
  `part '*.g.dart'`, filter both outputs in the same run.

## Architecture

```
lib/
├── main.dart          # Firebase.initializeApp, SharedPreferences, ProviderScope
├── app.dart           # MaterialApp.router + theme/locale/ScreenUtil
├── core/              # router, theme tokens, extensions, utils, network (Dio API client)
├── data/              # models + API repositories (auth, couple, memories, uploads)
├── features/          # auth, couple, home, camera, memories, memory, onboard, settings, shell
└── shared/widgets/    # design system (ds/) and LovyImage
```

Each feature holds `presentation/` (screens, widgets) and, where it owns
state, `providers/`. Screens are `ConsumerWidget` / `ConsumerStatefulWidget`.

### Routing

GoRouter in `lib/core/router/app_router.dart`. The three tabs
(`/camera`, `/`, `/memories`) live inside a `ShellRoute` so the floating tab
bar persists; memory detail and the create/edit form are pushed on the root
navigator above it. Route paths and helpers live on `Routes` — add new
screens there rather than hardcoding path strings.

### State

Riverpod throughout — no BLoC, no GetIt, no `setState` for anything that
outlives a single widget. `ref.watch()` to read reactively,
`ref.read(x.notifier).method()` to act. Couple, memories and the account
live on the Lovy API (`D:\lovy-backend`, contract in its `docs/API.md` /
`docs/API_SUMMARY.md`); only UI prefs (theme, locale) stay in
`SharedPreferences`.

### Backend & auth

- Sign-in: Firebase Auth (Google, Facebook, email/password — project
  `lovy-78a5a`) → `POST /auth/firebase` trades the Firebase ID token for an
  API session (15-min access JWT + rotating refresh token, kept in
  `flutter_secure_storage` by `TokenStore`). `ApiClient` adds the bearer,
  refreshes once (single-flight) and maps Problem Details to `ApiException`;
  show errors with `errorMessage(l10n, e)`.
- Dio interceptors live in `core/network/interceptors/`, in this order: auth,
  error, logging. Logging is debug-only and masks credentials; add new secret
  field names to `LoggingInterceptor._secretKeys`.
- Environment: `--dart-define=APP_ENV=dev|prod`; default is prod in release
  builds, dev otherwise. Dev is the local API (`10.0.2.2:4000` on Android,
  `localhost` elsewhere). `--dart-define=API_BASE_URL=…/api/v1` overrides both.
- Splash: restore session → `/login` | `/onboard` (no couple) | home.
  Signing out (or a refused refresh) redirects to `/login`.
- Photos: local paths are uploaded through `UploadRepository` (presigned
  PUT) before a memory/partner is saved; the API returns presigned URLs and
  `photoKeys`. `LovyImage` caches remote URLs by path (query stripped).
- Couple link: Settings → "Kết nối" shows the invite code (copy/share) or
  "Nhập mã của người ấy" (`JoinCoupleSheet`); joining while holding a solo
  couple sends `replaceCurrent: true` after a confirmation. Onboarding's
  welcome step can join with a code instead of creating a couple.

Key providers are listed in the README's State table.

## Non-negotiable conventions

1. **Design tokens for all styling.** Colors come from `context.c`
   (`LovyColors`, a `ThemeExtension` with a light and a dark instance) —
   never a raw `Color(0x…)` in a screen. Spacing, radius, type and motion
   come from `LovySpace`, `LovyRadius`, `LovyType`, `LovyMotion`. Every
   dimension uses `flutter_screenutil` units (`.w`, `.h`, `.sp`, `.r`)
   against the **390×844** design frame.

2. **Both themes, always.** The design ships light and dark. Anything you
   add must read correctly in both — which it does for free if you only
   use tokens. Never hardcode a light-mode color.

3. **Localization for all user-facing text.** Use `context.l10n.key`, never
   a literal string in a widget. Add each new key to **both**
   `lib/l10n/app_vi.arb` (the template) and `lib/l10n/app_en.arb`, each with
   an `@key` description entry, then run `flutter gen-l10n`. Key naming is
   `feature` + `Thing`: `homeCounterLabel`, `memoryFieldName`,
   `settingsLanguage`; app-wide strings use the `common` prefix
   (`commonSave`, `commonCancel`).

4. **Reuse the design system.** Check `lib/shared/widgets/ds/` before
   building any new component — the Locket primitives are already ported.
   If something genuinely is missing, add it there as a `Lovy*` widget with
   the same token discipline, and export it from `ds.dart`.

5. **Images go through `LovyImage`.** It handles both bundled assets and
   files picked on the device, which is what every photo in this app is.

## Design reference

The source document is `Couple App.dc.html` in the Claude Design project
`814154be-5ac9-412c-805b-8d299315487a`, which imports the Locket design
system from project `1d9dc7fb-de90-4e29-a7f4-106a8d808cb2`. Read those via
the `DesignSync` tool (`method: "get_file"`) when you need exact values —
`_ds_bundle.css` holds the token definitions, `_ds_bundle.js` the component
structure, and the `.dc.html` the screen layouts and the couple's seed data.

When porting a component, keep the CSS class it came from in a doc comment
(e.g. `/// \`.lk-chip\` tones.`) so the mapping stays traceable.

## Demo assets

`assets/images/demo/` holds generated stand-in photos from the design
period; the app no longer seeds data from them (everything comes from the
API).
