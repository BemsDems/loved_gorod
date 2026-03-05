
description: Правила работы с BLoC, управления состоянием и UI-слоем.
---

# State Management (BLoC) и UI слой



## 1. Архитектурные правила Presentation слоя
- Инжектит интерфейсы репозиториев напрямую (UseCases удалены из архитектуры).
- Делает `fold` (или `match`) результата `Either` от репозитория для обновления стейта (`Right` -> Success state, `Left` -> Error state).
- Прямой импорт файлов из папки `data/` в папку `presentation/` строго ЗАПРЕЩЕН. BLoC ничего не знает о DataSources или DTO-моделях.

## 2. Нейминг BLoC, событий и состояний
- **Bloc:** `<Domain>Bloc` (например, `AuthBloc`).
- **События:** Глагольная команда в PascalCase (`LoadUsers`, `AddUser`).
- **Состояния:** Отражают этап или результат (`UserLoading`, `UserLoaded`).


```dart
class UserBloc extends Bloc<UserEvent, UserState> { ... }

// События
sealed class UserEvent {}
class LoadUsers extends UserEvent {}
class AddUser extends UserEvent {}

// Состояния
sealed class UserState {}
class UserInitial extends UserState {}
class UserLoading extends UserState {}
class UserLoaded extends UserState { final List<User> users; UserLoaded(this.users); }
class UserError extends UserState { final String message; UserError(this.message); }