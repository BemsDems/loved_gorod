---
description: Внедрение зависимостей и локатор сервисов.
---
# Паттерн: Dependency Injection (get_it)

## 1. Описание и назначение
Централизованное создание и предоставление экземпляров классов (репозиториев, сервисов, BLoC). Зависимости не создаются внутри классов — только через конструктор при регистрации.

## 2. Строгие правила (Constraints)
- **ПРАВИЛО:** Все зависимости класса передаются строго через конструктор при регистрации в `init()`.
- **ПРАВИЛО:** Глобальные BLoC и сервисы — `registerLazySingleton`. Экранные BLoC (форм) — `registerFactory`.
- **ПРАВИЛО:** Регистрация идёт в порядке от внешних зависимостей (Firebase SDK) → Services → DataSources → Repositories → BLoCs.
- **ЗАПРЕЩЕНО:** Вызывать `getIt<T>()` внутри методов DataSource, Repository или BLoC. Только в DI-контейнере и в `AutoRouteWrapper.wrappedRoute или методы внутри @RoutePage`.

## 3. Эталонный код (Reference Implementation)
```dart
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> init() async {
  // --- External ---
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // --- Services ---
  getIt.registerLazySingleton<AuthStatusService>(
    () => AuthStatusService(firebaseAuth: getIt()),
  );

  // --- Auth: Data ---
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(firebaseAuth: getIt()),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(dataSource: getIt()),
  );
  // Factory: каждый auth-экран получает свежий экземпляр.
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(authRepository: getIt()),
  );

  // --- User: BLoC (глобальное состояние сессии) ---
  getIt.registerLazySingleton<UserBloc>(
    () => UserBloc(
      userRepository: getIt(),
      authStatusService: getIt(),
    ),
  );
}
```

## 4. Пример использования (Usage Example)
В `AutoRouteWrapper.wrappedRoute` — единственное место, где разрешён `getIt<T>()` вне DI-файла:
```dart
class MyApp extends StatelessWidget with AutoRouteWrapper {
  const MyApp({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider<AuthBloc>(
    create: (_) => getIt<AuthBloc>()..add(Initialize()), // Factory → новый экземпляр
    child: this,
  ),
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: AppRouter().config(),
    );
  }
}
```

## 5. Инструкция для ИИ (How to apply)
1. При добавлении новой фичи регистрируй слои в `init()` в порядке: DataSource → Repository → BLoC.
2. Экранный BLoC: `registerFactory`. Глобальный: `registerLazySingleton`.
3. В BLoC-конструкторе всегда принимай зависимости через именованные параметры (`required`).
