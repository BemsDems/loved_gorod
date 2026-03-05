import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';

/// Интерфейс репозитория авторизации.
/// Содержит только команды входа и регистрации.
abstract interface class AuthRepository {
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> register({
    required String email,
    required String password,
    required String name,
  });
}
