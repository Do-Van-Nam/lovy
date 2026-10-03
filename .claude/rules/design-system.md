# Design System

## Token Locations

| Token | File | Class |
|-------|------|-------|
| Colors | `lib/core/theme/app_colors.dart` | `AppColors` |
| Typography | `lib/core/theme/app_text_styles.dart` | `AppTextStyles` |
| Spacing | `lib/core/theme/app_spacing.dart` | `AppSpacing` |
| Fonts | `lib/core/theme/app_fonts.dart` | `AppTextFonts` |

## Usage — Always Use Tokens

```dart
// ✅ ALWAYS
AppColors.primary
AppTextStyles.bodyMedium
AppSpacing.md
16.sp, 16.w, 16.h, 6.r

// ❌ NEVER
Color(0xFF6C63FF)
TextStyle(fontSize: 16)
SizedBox(height: 16)
```

## Color Reference (`AppColors`)

```dart
AppColors.primary          // 0xFF6C63FF
AppColors.primaryLight     // 0xFF9D97FF
AppColors.primaryDark      // 0xFF3D35CC
AppColors.secondary        // 0xFFFF6584
AppColors.background       // 0xFFF8F9FA
AppColors.surface          // 0xFFFFFFFF
AppColors.textPrimary      // 0xFF1A1A2E
AppColors.textSecondary    // 0xFF6B7280
AppColors.textHint         // 0xFF9CA3AF
AppColors.success          // 0xFF10B981
AppColors.warning          // 0xFFF59E0B
AppColors.error            // 0xFFEF4444
AppColors.border           // 0xFFE5E7EB
```

## Typography Reference (`AppTextStyles`)

All styles are static getters (not const) — ScreenUtil `.sp` sizing.

```dart
AppTextStyles.displayLarge  // 32sp/700
AppTextStyles.displayMedium // 24sp/700
AppTextStyles.titleLarge    // 20sp/600
AppTextStyles.titleMedium   // 16sp/600
AppTextStyles.titleSmall    // 14sp/600
AppTextStyles.bodyLarge     // 16sp/400
AppTextStyles.bodyMedium    // 14sp/400
AppTextStyles.bodySmall     // 12sp/400  color: textSecondary
AppTextStyles.labelLarge    // 14sp/600
AppTextStyles.labelMedium   // 12sp/500
AppTextStyles.labelSmall    // 11sp/500  color: textSecondary
```

Override color: `AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint)`

## Spacing Reference (`AppSpacing`)

```dart
// Gaps
AppSpacing.xs4             // 4.w
AppSpacing.xs8             // 8.w
AppSpacing.sm              // 12.w
AppSpacing.md              // 16.w
AppSpacing.lg              // 20.w
AppSpacing.xl              // 24.w

// Layout
AppSpacing.screenPaddingH  // 16.w  (body horizontal padding)
AppSpacing.screenPaddingV  // 16.h
AppSpacing.cardPadding     // 16.w
AppSpacing.itemGap         // 12.h
AppSpacing.sectionGap      // 24.h

// Radius
AppSpacing.radiusSm        // 6.r
AppSpacing.radiusMd        // 8.r
AppSpacing.radiusLg        // 12.r
AppSpacing.radiusFull      // 999.r

// Heights
AppSpacing.buttonHeightLg  // 48.h
AppSpacing.inputHeight     // 48.h
```

## Responsive Design

Base design: 375×812 (ScreenUtil).

- `.w` — horizontal/width
- `.h` — vertical/height
- `.sp` — font size
- `.r` — border radius

## Shared Widgets

Check `lib/shared/widgets/` before creating new components:

- `app_button.dart` — primary button
- `app_text_field.dart` — text input
- `app_loading.dart` — loading indicator
- `app_toast_widget.dart` — toast/snackbar
- `loading_overlay_widget.dart` — fullscreen loader
- `empty_state_widget.dart` — empty state
- `popup_widgets.dart` — dialogs

## Implementation Checklist

When building a new screen:

- [ ] Use `AppColors.*` for all colors
- [ ] Use `AppTextStyles.*` for all text
- [ ] Use `AppSpacing.*` for all spacing/padding/radius
- [ ] Use `.w`/`.h`/`.sp`/`.r` for raw sizes
- [ ] `SafeArea` wraps body
- [ ] Check `lib/shared/widgets/` first before new widget
- [ ] Localize all user-facing text
