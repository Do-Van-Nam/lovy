# Localization Guidelines

## Supported Locales

English (`en`), Vietnamese (`vi`), Khmer (`km`)

ARB files: `lib/core/language/l10n/app_en.arb`, `app_vi.arb`, `app_km.arb`

## Adding New Translations

1. Add key to ALL ARB files
2. Run `flutter gen-l10n`

```json
"keyName": "Translation text",
"@keyName": {
  "description": "Where/how this is used"
}
```

## Naming Convention

Format: `feature_component_context` (component optional)

```
feature-specific:      auth_login_title, home_header_greeting
feature, no component: splash_loading
app-wide:              cancel, submit, error_network, email
```

## Using in Code

```dart
import 'package:base_proj/core/extensions/context_extension.dart';

// In build()
final l10n = context.l10n;
Text(l10n.authLoginTitle)
```

## Never Hardcode User-Facing Text

```dart
// ❌
Text('Đăng nhập')

// ✅
Text(l10n.authLoginTitle)
```
