# Flutter Screen Development Guidelines

## Standard Screen Template

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:base_proj/core/app_export.dart';
import 'package:base_proj/core/theme/app_spacing.dart';
import 'package:base_proj/core/theme/app_text_styles.dart';

class MyPage extends StatelessWidget {
  const MyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canPop = Navigator.of(context).canPop();

    return BlocProvider(
      create: (_) => sl<MyBloc>()..add(MyEventLoad()),
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          leading: canPop
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new),
                  onPressed: () => context.pop(),
                )
              : null,
          title: Text(l10n.myTitle, style: AppTextStyles.titleMedium),
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPaddingH,
              vertical: AppSpacing.screenPaddingV,
            ),
            child: BlocBuilder<MyBloc, MyState>(
              builder: (context, state) => switch (state) {
                MyStateLoading() => const AppLoading(),
                MyStateSuccess(:final data) => _MyContent(data: data),
                MyStateFailure(:final message) => Center(child: Text(message)),
                _ => const SizedBox.shrink(),
              },
            ),
          ),
        ),
      ),
    );
  }
}
```

## Key Rules

1. **BLoC**: Wrap screen in `BlocProvider`, use `BlocBuilder`/`BlocConsumer`/`BlocListener`
2. **AppBar**: `centerTitle: true`, check `canPop` before showing back button
3. **Typography**: Use `AppTextStyles.*` — never raw `TextStyle`
4. **Spacing**: Use `AppSpacing.*` — never raw pixel values
5. **Navigation**: `context.pop()` or `context.go(RouteNames.xxx)`
6. **SafeArea**: Always wrap body in `SafeArea`
7. **Localization**: `final l10n = context.l10n;` at top of build
8. **Responsive**: `.w`, `.h`, `.sp`, `.r` for all sizes

## File Location

```
lib/features/<name>/presentation/
├── pages/          # Full screens (registered in router)
├── widgets/        # Screen-specific widgets
└── bloc/           # BLoC, events, states
```

## Adding to Router

Register page in `lib/config/router/app_router.dart`. Add path constant to `lib/config/router/route_names.dart`.

## Don't Forget

- Register BLoC in feature DI module (`lib/config/injection/modules/<feature>_module.dart`)
- Check `lib/shared/widgets/` before creating new widgets
- Handle all BLoC states (initial, loading, success, failure)
