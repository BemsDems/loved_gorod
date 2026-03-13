---
description: Реактивный роутинг на основе состояния пользователя (AutoRoute + UserBloc).
---
# Паттерн: Reactive Routing (AutoRoute + UserBloc)

## 1. Описание и назначение
Навигация в приложении полностью реактивна: механизм `AutoRoute` переоценивает свои `Guards` (защитники маршрутов) при каждом изменении стейта авторизации. Мы используем параметр `reevaluateListenable` у конфигурации роутера, который слушает `UserBloc` через `RouterNotifier` (ChangeNotifier). При изменении профиля или статуса пользователя гарды срабатывают заново, и происходит автоматический редирект (login / map).

## 2. Строгие правила (Constraints)
- **ПРАВИЛО:** Вся логика "какие экраны доступны юзеру с этим стейтом" выносится в `AutoRouteGuard` (например, `AuthGuard` для защищенных экранов).
- **ПРАВИЛО:** Гарды служат **только** защитным механизмом (например, выкинуть на `/login`, если протух токен и `UserBloc` перешёл в `UserUnauthenticated`).
- **ПРАВИЛО:** После целенаправленных действий пользователя (нажали "Войти", "Зарегистрироваться", "Выйти" и дождались успеха) — навигация выполняется **явно** через `context.router.push/replace` со стороны экрана.
- **ЗАПРЕЩЕНО:** Делегировать гардам логику "куда перейти после успешного логина" — это делает UI, который вызывал логин и знает контекст перехода.

## 3. Эталонный код (Reference Implementation)
```dart
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

/// Слушает поток стейтов [UserBloc] и уведомляет AutoRouter о необходимости переоценки Guard-ов.
class RouterNotifier extends ChangeNotifier {
  final UserBloc _userBloc;
  RouterNotifier({required UserBloc userBloc}) : _userBloc = userBloc {
    _userBloc.stream.listen((_) => notifyListeners());
  }
}

/// Гард для защищённых роутов (карта, профиль). Если не авторизован -> Логин.
class AuthGuard extends AutoRouteGuard {
  final UserBloc userBloc;
  AuthGuard(this.userBloc);

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (userBloc.state is UserAuthenticated) {
      resolver.next(true); // Пропускаем
    } else {
      // Защищаем роут: если токен протух или юзер не авторизован -> на логин
      resolver.redirect(const LoginRoute());
    }
  }
}

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends _$AppRouter {
  final UserBloc userBloc;

  AppRouter(this.userBloc);

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SplashRoute.page, initial: true),
    // Экраны авторизации доступны всем, логика редиректа внутри них самих
    AutoRoute(page: LoginRoute.page),
    AutoRoute(page: RegisterRoute.page),
    // Защищенные экраны
    AutoRoute(page: MapRoute.page, guards: [AuthGuard(userBloc)]),
  ];
}
```

## 4. Пример использования (Usage Example)
В `main.dart` или `app.dart` подключается один раз:
```dart
class _MyAppState extends State<MyApp> {
  late final userBloc = getIt<UserBloc>();
  late final _router = AppRouter(userBloc);
  late final _notifier = RouterNotifier(userBloc: userBloc);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router.config(
        reevaluateListenable: _notifier,
      ),
    );
  }
}
```

## 5. Инструкция для ИИ (How to apply)
1. При добавлении нового защищённого маршрута — не забудь добавить `guards: [AuthGuard(userBloc)]` в его объявление внутри `AppRouter`.
2. Экраны логина и регистрации не нуждаются в `GuestGuard` — если пользователь уже авторизован, UI сплеш-скрина или сам экран логина должен сделать явный push/replace на главную.
3. Гарды (`AuthGuard`) нужны **только** для защиты маршрутов от неавторизованного доступа и автоматического выкидывания на `/login` при потере сессии (слушая `UserBloc`).
4. Явная навигация (например, `context.router.replaceAll([const MapRoute()])`) вызывается в UI (`BlocListener`) после успешного входа/регистрации/выхода.
