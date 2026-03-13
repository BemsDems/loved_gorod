import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';

/// Интерфейс репозитория авторизации.
/// Содержит только команды входа и регистрации.
abstract interface class AuthRepository {
  /// Вход по email и паролю.
  /// Возвращает Either, левая часть — доменная ошибка (Failure),
  /// правая часть — сущность пользователя при успехе.
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  /// Регистрация нового пользователя по email и паролю.
  Future<Either<Failure, UserEntity>> register({
    required String email,
    required String password,
    required String name,
  });
}
