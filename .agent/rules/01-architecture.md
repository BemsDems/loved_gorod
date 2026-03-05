---
trigger: always_on
---

description: Главные архитектурные принципы, стек и структура проекта.

# Архитектурный манифест проекта loved_gorod

## 1. Стек технологий и Базовые принципы
1. **Внедрение зависимостей** — `get_it` + `injectable` (опционально).
2. **Архитектура** — Feature-First Clean Architecture **(БЕЗ слоя UseCases)**.
3. **Обработка ошибок** — Класс `Failure` (через `fpdart` / `Either`) + `FirebaseErrorMapper`.
4. **Управление состоянием** — `BLoC` (`flutter_bloc`).
5. **База данных и Сеть** — Firebase Auth / Realtime DB + `SafeCallMixin` (для обертки вызовов).
6. **Логирование** — `Talker` (или кастомный `LoggerMixin`) + `AppBlocObserver`.
7. **Навигация** — `auto_route` (или `go_router`).
8. **Локальное хранилище** — `FlutterSecureStorage` / `SharedPreferences`.

## 2. Структура проекта (Project Structure)
```text
lib/
├── config/                # Конфигурация: DI (get_it setup), роутинг, переменные окружения
├── core/                  # Базовый абстрактный слой (чистый Dart)
│   ├── constants/         # Глобальные константы: ключи БД, размеры, тайм-ауты
│   ├── error/             # failure.dart, exceptions.dart
│   ├── network/           # safe_call_mixin.dart
│   └── utils/             # Общие утилиты (ValidationMixin, LoggerMixin)
│                      
├── features/              # Модули функциональности (фичи)
│   ├── auth/              # Фича: Авторизация
│   │   ├── domain/        # Entities, Repository Interfaces (возвращают Either<Failure, Type>)
│   │   ├── data/          # Models (DTO), Repository Impl, FirebaseDataSources
│   │   └── presentation/  # UI: BLoC, Pages, Widgets
│   │
│   └── issues_map/        # Фича: Карта и голосования
│       ├── domain/        # Entities, Repository Interfaces
│       ├── data/          # Models (DTO), Repository Impl, FirebaseDataSources
│       └── presentation/  # BLoC, Pages, Widgets
│ 
├── shared/                # Общие Flutter-ресурсы и инфраструктура
│   ├── mappers/           # firebase_error_mapper.dart 
│   ├── services/          # Глобальные сервисы (AuthSessionService)
│   ├── theme/             # Темы, цвета, типографика (ThemeData, TextStyles)
│   └── widgets/           # Переиспользуемые виджеты: CustomTextField, Loader, CustomSnackbar
│
└── main.dart              # Точка входа приложения, инициализация Firebase, DI и Talker

## 3. Принцип явных зависимостей (Explicit Dependencies)
- **ЗАПРЕЩЕНО** использовать статические инстансы синглтонов (например, `ClassName.instance`) внутри бизнес-логики.
- **ЗАПРЕЩЕНО** вызывать локатор `sl<T>()` напрямую внутри классов (DataSources, Repositories, Blocs). 
- **ПРАВИЛО**: Все зависимости должны передаваться строго через **конструктор**. 
- Это обеспечивает тестируемость: в тестах мы сможем легко подменить (mock) любую зависимость.

## 4. Разделение ответственности в слое Data
- **ЗАПРЕЩЕНО**: Репозиторий (`RepositoryImpl`) не должен напрямую зависеть от внешних SDK (`FirebaseAuth`, `FirebaseFirestore`). Всё взаимодействие с Firebase — только через `DataSource`.
- **RepositoryImpl** занимается: оборачиванием вызовов `DataSource` в `safeCall()` и маппингом DTO → Entity.
- **DataSource** занимается: прямыми вызовами Firebase SDK и возвращает DTO. **ЗАПРЕЩЕНО** ловить исключения в DataSource — пусть летят наверх.

## 5. Реактивная модель состояния
- **ЗАПРЕЩЕНО**: Репозитории не должны иметь геттеров состояния (например, `currentUser`) или стримов состояния пользователя. Никаких публичных полей и методов, возвращающих мгновенный снимок или поток авторизации.
- **ПРАВИЛО**: Стрим авторизации (Firebase `authStateChanges`) живёт **только** в `AuthStatusService`. Именно он маппит `User?` → `UserEntity?` и предоставляет `userSessionStream`.
- **ПРАВИЛО**: Состояние сессии хранится **только** в `UserBloc`. Репозиторий используется только для выполнения команд (`login`, `register`, `logout`).
- **ПРАВИЛО**: `Stream` от Firebase эмитит текущее состояние сразу при подписке — синхронные геттеры избыточны и ведут к дублированию источников истины.