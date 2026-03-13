---
description: Сервис-предохранитель сессии: реагирует на потерю Firebase-токена.
---
# Паттерн: Auth Status Service (Session Guard)

## 1. Описание и назначение
`AuthStatusService` — минимальный сервис-предохранитель. Его единственная задача: поймать момент, когда активная сессия прерывается (токен истёк, пользователь удалён, signOut извне). Он **не** хранит пользователя и **не** отдаёт стримы юзера. Источник истины о сессии — `UserBloc`.

## 2. Строгие правила (Constraints)
- **ПРАВИЛО:** `AuthStatusService` уведомляет через `unauthorizedStream` ТОЛЬКО если пользователь ранее был авторизован (`_wasAuthenticated == true`). Старт без сессии — молчание.
- **ПРАВИЛО:** `UserBloc` подписывается на `unauthorizedStream` и добавляет `Logout()` только если текущий `state is UserAuthenticated`.
- **ПРАВИЛО:** `dispose()` обязательно вызывается при удалении сервиса (отменяет StreamSubscription и закрывает контроллер).
- **ЗАПРЕЩЕНО:** Хранить объект пользователя в этом сервисе.
- **ЗАПРЕЩЕНО:** Иметь в этом сервисе публичный стрим пользователя (`Stream<UserEntity>`).

## 3. Эталонный код (Reference Implementation)
```dart
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

/// Предохранитель сессии: слушает Firebase Auth и уведомляет о потере авторизации.
/// Намеренно МИНИМАЛЬНЫЙ: не хранит пользователя, не отдаёт стримы юзера.
class AuthStatusService {
  final FirebaseAuth _firebaseAuth;
  final _unauthorizedController = StreamController<bool>.broadcast();
  late final StreamSubscription<User?> _tokenChangesSubscription;

  /// Флаг: был ли пользователь авторизован в предыдущем событии стрима.
  bool _wasAuthenticated = false;

  AuthStatusService({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth {
    _tokenChangesSubscription = _firebaseAuth.idTokenChanges().listen((user) {
      if (user != null) {
        _wasAuthenticated = true;
      } else if (_wasAuthenticated) {
        // Пользователь исчез ПОСЛЕ того, как был авторизован — реальная потеря.
        _wasAuthenticated = false;
        _notifyUnauthorized();
      }
      // null при старте без сессии (_wasAuthenticated == false) — молчим.
    });
  }

  /// Стрим: `true` при потере авторизации (token revoke / истёк).
  Stream<bool> get unauthorizedStream => _unauthorizedController.stream;

  void _notifyUnauthorized() {
    if (!_unauthorizedController.isClosed) {
      _unauthorizedController.add(true);
    }
  }

  void dispose() {
    _tokenChangesSubscription.cancel();
    _unauthorizedController.close();
  }
}
```

## 4. Пример использования (Usage Example)
`UserBloc` подписывается на `unauthorizedStream` в конструкторе:
```dart
_unauthorizedSubscription = _authStatusService.unauthorizedStream.listen((_) {
  // Добавляем Logout только если сессия была активна
  if (state is UserAuthenticated) add(Logout());
});

@override
Future<void> close() {
  _unauthorizedSubscription.cancel(); // Отписываемся при закрытии BLoC
  return super.close();
}
```

## 5. Инструкция для ИИ (How to apply)
1. `AuthStatusService` регистрируется в DI как `LazySingleton`, передаётся в `UserBloc` через конструктор.
2. Не добавляй в него никакой бизнес-логики — только детектирование потери токена.
3. При создании аналогичного сервиса для другого провайдера: сохраняй паттерн `_wasAuthenticated` флага.
