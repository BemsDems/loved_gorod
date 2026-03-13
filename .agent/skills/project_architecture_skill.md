---
description: Эталонная файловая структура проекта, расположение слоев и порядок при добавлении фич.
---
# Паттерн: Project Architecture & File Structure

## 1. Описание и назначение
Проект использует **Feature-First Clean Architecture без слоя UseCases**. Каждая фича — изолированный модуль в `lib/features/[feature]/`, разделённый на 3 слоя: `domain`, `data`, `presentation`. Глобальные утилиты и инфраструктура живут в `lib/core/`, `lib/shared/`, `lib/config/`.

> [!CAUTION]
> В проекте есть **устаревшие директории**: `lib/screens/`, `lib/data/`, `lib/models/`, `lib/firebase_error_mapper.dart`. Это legacy-код, который **не должен использоваться**. Все новые фичи создаются только в `lib/features/`.

## 2. Строгие правила (Constraints)
- **ПРАВИЛО:** Новые фичи — строго в `lib/features/[feature_name]/`.
- **ПРАВИЛО:** Порядок слоёв в фиче: сначала `domain` (интерфейсы), потом `data` (реализации), потом `presentation` (UI + BLoC).
- **ПРАВИЛО:** `lib/core/` — чистый Dart, никаких Flutter-зависимостей (`flutter/material.dart`).
- **ПРАВИЛО:** Переиспользуемые Flutter-виджеты — в `lib/components/` или `lib/shared/widgets/`.
- **ЗАПРЕЩЕНО:** Создавать файлы в `lib/screens/`, `lib/data/`, `lib/models/` — это legacy.
- **ЗАПРЕЩЕНО:** Обращаться к `firebase_error_mapper.dart` в корне `lib/` — использовать только `lib/shared/mappers/firebase_error_mapper.dart`.

## 3. Эталонный код (Reference Implementation)
Реальная файловая структура проекта:

```
lib/
├── main.dart                          # Точка входа, bootstrap, глобальный BlocProvider.value
│
├── config/
│   └── router/
│       └── app_router.dart            # AutoRoute + RouterNotifier + AppRouter
│
├── core/                              # Чистый Dart, без Flutter-зависимостей
│   ├── constants/
│   │   └── app_constants.dart
│   ├── di/
│   │   └── injection_container.dart   # GetIt sl + initDI()
│   ├── error/
│   │   ├── exceptions.dart            # ServerException, AuthException, ...
│   │   └── failure.dart               # Failure, ServerFailure, AuthFailure, ...
│   ├── network/
│   │   └── safe_call_mixin.dart       # safeCall(), safeCallStream()
│   └── utils/
│       ├── app_bloc_observer.dart     # Глобальный BlocObserver
│       └── utils.dart
│
├── shared/                            # Flutter-инфраструктура, переиспользуемая между фичами
│   ├── mappers/
│   │   └── firebase_error_mapper.dart # FirebaseErrorMapper mixin
│   ├── services/
│   │   ├── auth_status_service.dart   # AuthStatusService (session guard)
│   │   └── services.dart              # barrel
│   └── widgets/
│       └── widgets.dart               # barrel для виджетов
│
├── components/                        # Переиспользуемые UI-компоненты
│   ├── app_snackbars.dart
│   └── keyboard_dismisser.dart
│
└── features/
    ├── auth/                          # Фича: Авторизация
    │   ├── data/
    │   │   ├
    │   │   └── repository/
    │   │       └── auth_repository_impl.dart
    │   ├── domain/
    │   │   └── repository/
    │   │       └── auth_repository.dart        # abstract interface class
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── auth_bloc.dart
    │       │   ├── auth_event.dart              # part of auth_bloc.dart
    │       │   └── auth_state.dart              # part of auth_bloc.dart
    │       └── pages/
    │           ├── login_screen.dart
    │           ├── register_screen.dart
    │           └── splash_screen.dart
    │
    ├── user/                          # Фича: Пользователь / Сессия
    │   ├── data/
    │   │   ├── repository/
    │   │   │   └── user_repository_impl.dart
    │   │   ├── mappers/
    │   │   │   └── user_mapper.dart            # extension UserModelMapper on UserModel
    │   │   ├── models/
    │   │   │   └── user_model.dart             # DTO
    │   │   └── repository/
    │   │       └── user_repository_impl.dart
    │   ├── domain/
    │   │   ├── entity/
    │   │   │   └── user_entity.dart            # чистая Dart-сущность
    │   │   └── repository/
    │   │       └── user_repository.dart        # abstract interface class
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── user_bloc.dart
    │       │   ├── user_event.dart              # part of user_bloc.dart
    │       │   └── user_state.dart              # part of user_bloc.dart
    │       └── pages/
    │           └── settings_screen.dart
    │
    └── issues_map/                    # Фича: Карта и обращения
        ├── data/
        │   ├── repository/
        │   │   └── issue_repository_impl.dart
        │   ├── mappers/
        │   │   └── issue_mapper.dart
        │   ├── models/
        │   │   └── issue_model.dart
        │   └── repository/
        │       └── issue_repository_impl.dart
        ├── domain/
        │   ├── entity/
        │   │   └── issue_entity.dart
        │   └── repository/
        │       └── issue_repository.dart
        └── presentation/
            └── (BLoC и экраны — в разработке)
```

## 4. Пример использования (Usage Example)
При добавлении новой фичи, например `notifications`:

```
lib/features/notifications/
├── data/
│   └── repository/notification_repository_impl.dart
├── domain/
│   ├── entity/notification_entity.dart
│   └── repository/notification_repository.dart
└── presentation/
    ├── bloc/
    │   ├── notification_bloc.dart
    │   ├── notification_event.dart
    │   └── notification_state.dart
    └── pages/
        └── notifications_screen.dart
```

Регистрация в DI (`injection_container.dart`) в порядке:
```dart
// DataSource → Repository → BLoC
sl.registerLazySingleton<NotificationRemoteDataSource>(...);
sl.registerLazySingleton<NotificationRepository>(...);
sl.registerFactory<NotificationBloc>(...); // или LazySingleton если глобальный
```

## 5. Инструкция для ИИ (How to apply)
1. **Новая фича?** Создавай в `lib/features/[name]/` с тремя слоями: `domain/`, `data/`, `presentation/`.
2. **Порядок создания файлов:** сначала `domain/entity/` → `domain/repository/` (интерфейс) → `data/models/` → `data/mappers/` → `data/datasources/` → `data/repository/` (impl) → `presentation/bloc/` → `presentation/pages/`.
3. **Утилита для всех фич?** → `lib/core/` (чистый Dart) или `lib/shared/` (Flutter).
4. **Переиспользуемый виджет?** → `lib/components/` или `lib/shared/widgets/`.
5. **НЕ трогать:** `lib/screens/`, `lib/data/`, `lib/models/` — это legacy.
