import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';

/// Интерфейс управления текущим пользователем.
///
/// Отвечает за: получение данных текущего юзера и выход.
/// [AuthRepository] занимается только входом и регистрацией.
abstract interface class UserRepository {
  /// Возвращает текущего пользователя, если он авторизован, иначе null.
  Future<Either<Failure, UserEntity?>> getUser();

  /// Выход из аккаунта.
  Future<Either<Failure, void>> logout();
}
