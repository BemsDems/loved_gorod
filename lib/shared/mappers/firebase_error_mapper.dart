import 'package:firebase_auth/firebase_auth.dart';
import 'package:loved_gorod/core/error/exceptions.dart';
import 'package:loved_gorod/core/error/failure.dart';

/// Коды Firebase, означающие потерю доступа / истечение токена.
const _unauthorizedFirebaseCodes = {
  'permission-denied',
  'user-token-expired',
  'user-token-revoked',
  'unauthenticated',
};

/// Миксин для маппинга Firebase-ошибок и доменных исключений в [Failure].
/// Используется совместно с [SafeCallMixin] в репозиториях:
/// ```dart
/// class AuthRepositoryImpl with SafeCallMixin, FirebaseErrorMapper { ... }
/// ```
mixin FirebaseErrorMapper {
  Failure mapError(Object error) {
    if (error is FirebaseAuthException) {
      return AuthFailure(message: _resolveAuthErrorMessage(error.code));
    }
    if (error is FirebaseException) {
      if (_unauthorizedFirebaseCodes.contains(error.code)) {
        return AuthFailure(message: 'Нет доступа. Пожалуйста, войдите снова.');
      }
      return ServerFailure(message: error.message ?? 'Ошибка Firebase.');
    }
    if (error is AuthException) {
      return AuthFailure(message: error.message);
    }
    if (error is ServerException) {
      return ServerFailure(message: error.message);
    }
    if (error is CacheException) {
      return CacheFailure(message: error.message);
    }
    if (error is NetworkException) {
      return NetworkFailure(message: error.message);
    }
    return const UnknownFailure();
  }

  String _resolveAuthErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'Пользователь с таким email не найден.';
      case 'wrong-password':
        return 'Неверный пароль.';
      case 'email-already-in-use':
        return 'Этот email уже используется.';
      case 'invalid-email':
        return 'Некорректный формат email.';
      case 'weak-password':
        return 'Пароль слишком слабый. Минимум 6 символов.';
      case 'too-many-requests':
        return 'Слишком много попыток. Попробуйте позже.';
      case 'network-request-failed':
        return 'Ошибка сети. Проверьте подключение к интернету.';
      case 'user-disabled':
        return 'Аккаунт заблокирован. Обратитесь в поддержку.';
      case 'operation-not-allowed':
        return 'Данный способ входа отключён.';
      case 'invalid-credential':
        return 'Неверные учётные данные.';
      case 'permission-denied':
        return 'Нет доступа. Пожалуйста, войдите снова.';
      case 'user-token-expired':
      case 'user-token-revoked':
        return 'Сессия истекла. Пожалуйста, войдите снова.';
      default:
        return 'Ошибка аутентификации: $errorCode';
    }
  }
}
