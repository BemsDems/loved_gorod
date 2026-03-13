import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

/// Глобальный сервис статуса авторизации.
/// Отвечает только за прослушивание [FirebaseAuth.instance.authStateChanges]
/// и выброс событий о потере авторизации (например, истечение токена или удаление аккаунта).
/// Используется в [UserBloc] как предохранитель.
class AuthStatusService {
  final FirebaseAuth _firebaseAuth;
  final StreamController<void> _unauthorizedController =
      StreamController<void>.broadcast();

  AuthStatusService({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth {
    _firebaseAuth.authStateChanges().listen((User? user) {
      // Суть сервиса: если пользователь внезапно стал null со стороны Firebase,
      // мы сигнализируем об этом всему приложению.
      if (user == null) {
        _unauthorizedController.add(null);
      }
    });
  }

  /// Поток, который генерирует событие, когда текущий пользователь становится null.
  Stream<void> get unauthorizedStream => _unauthorizedController.stream;

  void dispose() {
    _unauthorizedController.close();
  }
}
