# Figma Design System Integration Guide

## 1. Design Token Definitions

### Color Tokens

**Location**: `lib/core/theme/app_colors.dart` — class `AppColors`

```dart
class AppColors {
  // Brand
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9D97FF);
  static const Color primaryDark = Color(0xFF3D35CC);
  static const Color secondary = Color(0xFFFF6584);
  static const Color secondaryLight = Color(0xFFFF96A8);
  static const Color secondaryDark = Color(0xFFCC3457);

  // Surface
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F3F5);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Border
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderDark = Color(0xFF374151);
}
```

**Naming convention**: semantic names (purpose, not appearance). Add new colors to `AppColors` only if reused across ≥2 features.

### Typography Tokens

**Location**: `lib/core/theme/app_text_styles.dart` — class `AppTextStyles`

**Font Family**: `Inter`

```dart
class AppTextStyles {
  static const TextStyle displayLarge  // 32/700 — hero headlines
  static TextStyle get displayMedium // 24sp/700 — section titles
  static TextStyle get titleLarge    // 20sp/600 — page titles
  static TextStyle get titleMedium   // 16sp/600 — card titles, AppBar
  static TextStyle get titleSmall    // 14sp/600 — minor titles
  static TextStyle get bodyLarge     // 16sp/400 — primary body text
  static TextStyle get bodyMedium    // 14sp/400 — secondary body text
  static TextStyle get bodySmall     // 12sp/400 — captions (textSecondary)
  static TextStyle get labelLarge    // 14sp/600 — button labels, tags
  static TextStyle get labelMedium   // 12sp/500
  static TextStyle get labelSmall    // 11sp/500 (textSecondary)
}
```

All are static getters (not const) — ScreenUtil `.sp` required.  
Default color: `AppColors.textPrimary` (except `bodySmall`/`labelSmall` → `textSecondary`).  
Override: `AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint)`

### Spacing Tokens

**Location**: `lib/core/theme/app_spacing.dart` — class `AppSpacing`

```dart
class AppSpacing {
  // Gaps (use .w for horizontal, .h for vertical)
  static double get xs2 => 2.w;
  static double get xs4 => 4.w;
  static double get xs6 => 6.w;
  static double get xs8 => 8.w;
  static double get sm  => 12.w;
  static double get md  => 16.w;
  static double get lg  => 20.w;
  static double get xl  => 24.w;
  static double get xl2 => 32.w;
  static double get xl3 => 40.w;
  static double get xl4 => 48.w;
  static double get xl5 => 64.w;

  // Border Radius
  static double get radiusXs   => 4.r;
  static double get radiusSm   => 6.r;
  static double get radiusMd   => 8.r;
  static double get radiusLg   => 12.r;
  static double get radiusXl   => 16.r;
  static double get radius2xl  => 24.r;
  static double get radiusFull => 999.r;

  // Component Heights
  static double get buttonHeightSm => 32.h;
  static double get buttonHeightMd => 40.h;
  static double get buttonHeightLg => 48.h;
  static double get inputHeight    => 48.h;
  static double get appBarHeight   => 56.h;
  static double get bottomNavHeight => 64.h;

  // Layout
  static double get screenPaddingH => 16.w;
  static double get screenPaddingV => 16.h;
  static double get cardPadding    => 16.w;
  static double get sectionGap     => 24.h;
  static double get itemGap        => 12.h;
}
```

## 2. Figma → Flutter Token Mapping

| Figma Variable | Flutter Implementation |
|---|---|
| Color/Primary | `AppColors.primary` |
| Color/Text-Default | `AppColors.textPrimary` |
| Color/Surface | `AppColors.surface` |
| Color/Error | `AppColors.error` |
| Typography/Title-Large | `AppTextStyles.titleLarge` |
| Typography/Title-Medium | `AppTextStyles.titleMedium` |
| Typography/Body-Medium | `AppTextStyles.bodyMedium` |
| Typography/Label-Large | `AppTextStyles.labelLarge` |
| Spacing/Md (16) | `AppSpacing.md` |
| Spacing/Lg (20) | `AppSpacing.lg` |
| Spacing/Xl (24) | `AppSpacing.xl` |
| Radius/Sm | `AppSpacing.radiusSm` |
| Radius/Lg | `AppSpacing.radiusLg` |
| Radius/Full | `AppSpacing.radiusFull` |

## 3. Component Library

**Base path**: `lib/shared/widgets/`

Check here before creating any new component.

### Key Components

| Figma Component | Flutter Widget | File |
|---|---|---|
| Button/Primary | `AppButton` | `app_button.dart` |
| Input/Text | `AppTextField` | `app_text_field.dart` |
| Loading/Spinner | `AppLoading` | `app_loading.dart` |
| Toast/Snackbar | `AppToastWidget` | `app_toast_widget.dart` |
| Overlay/Loading | `LoadingOverlayWidget` | `loading_overlay_widget.dart` |
| State/Empty | `EmptyStateWidget` | `empty_state_widget.dart` |
| Dialog/Popup | (see `popup_widgets.dart`) | `popup_widgets.dart` |

### Component Architecture

- Most shared widgets: `StatelessWidget`
- Widgets with BLoC state: `BlocBuilder`/`BlocConsumer` inside
- No `ConsumerWidget` / Riverpod — this project uses BLoC only

## 4. Responsive Design

**Base design size**: 375×812 (iPhone standard)  
**Init**: `ScreenUtilInit` in `app.dart`

```dart
// ✅ Always responsive
width: 100.w
height: 48.h
fontSize: 14.sp
borderRadius: BorderRadius.circular(8.r)
padding: EdgeInsets.all(AppSpacing.md)

// ❌ Never raw pixels
width: 100
SizedBox(height: 48)
TextStyle(fontSize: 14)
```

## 5. Asset Management

```
assets/
├── images/   # SVG illustrations, PNG assets
└── fonts/    # Inter (declared in pubspec.yaml)
```

**SVG**:
```dart
import 'package:flutter_svg/flutter_svg.dart';
SvgPicture.asset('assets/images/my_image.svg', width: 100.w)
```

**Network images**:
```dart
import 'package:cached_network_image/cached_network_image.dart';
CachedNetworkImage(
  imageUrl: url,
  placeholder: (context, url) => const AppLoading(),
  errorWidget: (context, url, error) => const Icon(Icons.broken_image),
)
```

## 6. Screen Implementation Checklist

When implementing a Figma screen:

- [ ] File in `lib/features/<feature>/presentation/pages/`
- [ ] `StatelessWidget` (or `StatefulWidget` if local UI state needed)
- [ ] `BlocProvider` wraps scaffold, `BlocBuilder`/`BlocConsumer` for state
- [ ] `AppColors.*` for all colors — no raw hex
- [ ] `AppTextStyles.*` for all text — no raw `TextStyle`
- [ ] `AppSpacing.*` + `.w`/`.h`/`.sp`/`.r` — no raw pixel values
- [ ] `SafeArea` wraps body
- [ ] `screenPaddingH` horizontal, `screenPaddingV` vertical body padding
- [ ] `context.l10n.*` for all user-facing text
- [ ] Route added in `app_router.dart` + `route_names.dart`
- [ ] BLoC registered as factory in DI module
- [ ] Loading + error + empty states all handled

## 7. Color Extraction from Figma

1. Match to existing `AppColors.*` first
2. If new color: add to `app_colors.dart` with semantic name
3. Format: `Color(0xFFRRGGBB)` — always include `0xFF` alpha prefix
4. Use semantic names (`textMuted`, `surfaceElevated`) not color names (`gray400`, `purpleLight`)

## 8. Typography Extraction from Figma

1. Match to existing `AppTextStyles.*` scale first
2. If exact match doesn't exist: use `.copyWith()` to adjust one property
3. Only add new static style if reused in 3+ places
4. Font size must use `.sp` (never raw `double`)
5. Line height = `height` property = lineHeight / fontSize

## 9. Spacing Extraction from Figma

1. Map to nearest `AppSpacing.*` token
2. For one-off values: use `16.w` / `24.h` directly
3. Never `SizedBox(width: 16)` — use `SizedBox(width: AppSpacing.md)` or `SizedBox(width: 16.w)`
4. Horizontal spacing uses `.w`, vertical uses `.h`

## 10. DO / DON'T

### DO
- Use existing tokens before creating new ones
- Match Figma component variants to existing shared widgets
- Implement loading, error, and empty states for every data screen
- Use `context.l10n` for all visible text

### DON'T
- Hardcode any color, font size, or spacing value
- Create duplicate components — check `lib/shared/widgets/` first
- Use `ConsumerWidget` or any Riverpod API — this project uses BLoC
- Skip `SafeArea` or body padding
- Ignore edge cases (empty list, network error, loading)
