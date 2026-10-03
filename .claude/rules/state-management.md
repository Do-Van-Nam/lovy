# State Management with BLoC

## Pattern Overview

Use `flutter_bloc` for ALL reactive state. Every feature has its own BLoC in `presentation/bloc/`.

```
feature/
└── presentation/
    └── bloc/
        ├── my_bloc.dart      # extends Bloc<MyEvent, MyState>
        ├── my_event.dart     # sealed class + concrete events
        └── my_state.dart     # sealed class + concrete states
```

## Defining Events & States

```dart
// my_event.dart
sealed class MyEvent {}
final class MyEventLoad extends MyEvent {}
final class MyEventSubmit extends MyEvent {
  final String data;
  const MyEventSubmit(this.data);
}

// my_state.dart
sealed class MyState {}
final class MyStateInitial extends MyState {}
final class MyStateLoading extends MyState {}
final class MyStateSuccess extends MyState {
  final MyEntity data;
  const MyStateSuccess(this.data);
}
final class MyStateFailure extends MyState {
  final String message;
  const MyStateFailure(this.message);
}
```

## Defining BLoC

```dart
// my_bloc.dart
class MyBloc extends Bloc<MyEvent, MyState> {
  final MyUseCase _myUseCase;

  MyBloc(this._myUseCase) : super(MyStateInitial()) {
    on<MyEventLoad>(_onLoad);
    on<MyEventSubmit>(_onSubmit);
  }

  Future<void> _onLoad(MyEventLoad event, Emitter<MyState> emit) async {
    emit(MyStateLoading());
    final result = await _myUseCase.call();
    result.fold(
      (failure) => emit(MyStateFailure(failure.message)),
      (data) => emit(MyStateSuccess(data)),
    );
  }
}
```

## Consuming BLoC in UI

```dart
// Provide via GetIt + BlocProvider (in widget tree or router)
BlocProvider(
  create: (_) => sl<MyBloc>()..add(MyEventLoad()),
  child: MyPage(),
)

// Read state
class MyPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyBloc, MyState>(
      builder: (context, state) {
        return switch (state) {
          MyStateInitial() => const SizedBox.shrink(),
          MyStateLoading() => const AppLoading(),
          MyStateSuccess(:final data) => MyContent(data: data),
          MyStateFailure(:final message) => ErrorWidget(message),
        };
      },
    );
  }
}

// Trigger action
context.read<MyBloc>().add(MyEventLoad());

// Side effects (navigation, toasts)
BlocListener<MyBloc, MyState>(
  listener: (context, state) {
    if (state is MyStateFailure) {
      ScaffoldMessenger.of(context).showSnackBar(...);
    }
  },
)

// Both build + listen
BlocConsumer<MyBloc, MyState>(
  listener: ...,
  builder: ...,
)
```

## DI Registration

Register BLoCs as **factories** in `lib/config/injection/modules/<feature>_module.dart`:

```dart
sl.registerFactory<MyBloc>(() => MyBloc(sl()));
```

Never register BLoCs as singletons — each screen gets a fresh instance.

## Key Rules

- Never put business logic in widgets — delegate to BLoC via events
- Use `sealed class` + `final class` for exhaustive pattern matching
- Use `emit(Loading())` before async work, always emit a result after
- `BlocProvider` in router or parent widget; `context.read<>()` for actions; `BlocBuilder<>()` for UI
- Prefer `BlocConsumer` over separate `BlocListener` + `BlocBuilder` when both are needed
