import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// Предохранитель сессии: слушает Firebase Auth и уведомляет о потере авторизации.
///
/// Намеренно МИНИМАЛЬНЫЙ: не хранит пользователя, не отдаёт стримы юзера.
/// Единственная задача — зафиксировать момент, когда авторизованная сессия
/// прерывается (token expiry, принудительный signOut извне).
///
/// Источник истины о сессии — [UserBloc] через [UserRepository.getUser()].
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
  /// Срабатывает ТОЛЬКО когда пользователь ранее был авторизован.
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
