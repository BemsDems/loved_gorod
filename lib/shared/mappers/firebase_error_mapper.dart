import 'package:firebase_auth/firebase_auth.dart';
import 'package:loved_gorod/core/error/exceptions.dart';
import 'package:loved_gorod/core/error/failure.dart';

/// Миксин для маппинга специфичных ошибок Firebase в доменные [AuthException] и [Failure].
mixin FirebaseErrorMapper {
  /// Переводит [FirebaseAuthException] в человекочитаемый [AuthException],
  /// который будет выброшен из RepositoryImpl.
  AuthException mapFirebaseAuthException(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'user-not-found':
        return const AuthException(message: 'Пользователь с таким email не найден.');
      case 'wrong-password':
        return const AuthException(message: 'Неверный пароль.');
      case 'email-already-in-use':
        return const AuthException(message: 'Этот email уже используется другим пользователем.');
      case 'weak-password':
        return const AuthException(message: 'Слишком слабый пароль.');
      case 'invalid-email':
        return const AuthException(message: 'Некорректный формат email.');
      case 'user-disabled':
        return const AuthException(message: 'Этот аккаунт был отключен.');
      case 'operation-not-allowed':
        return const AuthException(message: 'Операция не разрешена сервером.');
      case 'invalid-credential':
        return const AuthException(message: 'Неверные учетные данные.');
      case 'network-request-failed':
        return const AuthException(message: 'Ошибка сети. Проверьте подключение к интернету.');
      case 'too-many-requests':
        return const AuthException(message: 'Слишком много попыток. Пожалуйста, подождите.');
      default:
        // Если ошибка неизвестна, берем родное сообщение Firebase или дефолтное
        return AuthException(
          message: exception.message ?? 'Произошла неизвестная ошибка авторизации.',
        );
    }
  }

  /// Универсальный маппер любого объекта ошибки в [Failure].
  /// Должен вызываться в блоке catch или через fold в RepositoryImpl.
  Failure mapExceptionToFailure(Object exception) {
    if (exception is AuthException) {
      return AuthFailure(message: exception.message);
    }
    if (exception is ServerException) {
      return ServerFailure(message: exception.message);
    }
    if (exception is NetworkException) {
      return NetworkFailure(message: exception.message);
    }
    if (exception is CacheException) {
      return CacheFailure(message: exception.message);
    }
    if (exception is FirebaseException) {
      if (exception.code == 'permission-denied') {
        return const FirebaseFailure(
          message: 'Доступ запрещен (возможно, вы вышли из системы)',
        );
      }
      return FirebaseFailure(message: exception.message ?? exception.toString());
    }
    return UnknownFailure(message: exception.toString());
  }
}
