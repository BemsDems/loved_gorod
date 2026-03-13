---
description: Точка входа приложения, порядок инициализации и глобальная настройка BLoC/тем.
---
# Паттерн: App Entry Point & Bootstrap (main.dart)

## 1. Описание и назначение
`main.dart` определяет строгий порядок инициализации приложения: сначала Flutter, потом Firebase, потом DI, а затем уже запускаются глобальные BLoC-ы. Это предотвращает состояния гонки при старте.

## 2. Строгие правила (Constraints)
- **ПРАВИЛО:** Порядок инициализации строго соблюдается: `WidgetsFlutterBinding.ensureInitialized()` → `Bloc.observer` → внешние сервисы (Firebase) → `init()` → первый event в глобальный BLoC → `runApp()`.
- **ПРАВИЛО:** Глобальный `UserBloc` предоставляется в дерево виджетов через `BlocProvider.value` (не `create`), т.к. он singleton из DI.
- **ПРАВИЛО:** Роутер создаётся один раз в `_MyAppState` через `late final`.
- **ЗАПРЕЩЕНО:** Создавать `BlocProvider(create: ...)` для синглтон-BLoC, которые уже созданы в DI. Использовать только `BlocProvider.value`.
- **ЗАПРЕЩЕНО:** Создавать экземпляр роутера многократно или в `build()`.

## 3. Эталонный код (Reference Implementation)
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Глобальный логгер BLoC — подключаем до init.
  Bloc.observer = AppBlocObserver();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await init();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Роутер создаётся один раз. UserBloc читается из getIt<> — без параметров.
  late final _router = buildAppRouter();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<UserBloc>.value(
      // UserBloc — глобальный singleton, уже создан и запущен в main().
      // BlocProvider.value допустим: мы НЕ создаём BLoC в виджете.
      value: getIt<UserBloc>()..add(Initialize()),
      child: MaterialApp.router(
        routerConfig: _router,
        theme: ThemeData(/* ... */),
      ),
    );
  }
}
```

## 4. Пример использования (Usage Example)
Тема приложения задаётся один раз в `MaterialApp.router`:
```dart
theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
  useMaterial3: true,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.deepPurple,
    foregroundColor: Colors.white,
    centerTitle: true,
  ),
),
```

## 5. Инструкция для ИИ (How to apply)
1. При добавлении нового глобального сервиса — регистрируй его в `init()`, инициализируй в `main()` ДО `runApp`.
2. Новые глобальные BLoC-синглтоны публикуй в дерево через `BlocProvider.value`, а не `BlocProvider(create:...)`.
3. Новые BLoC экранного уровня (не синглтоны) предоставляй через интерфейс AutoRouteWrapper (метод wrappedRoute) на самом экране.
