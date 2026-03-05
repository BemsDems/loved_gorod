import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/core/network/safe_call_mixin.dart';
import 'package:loved_gorod/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:loved_gorod/features/auth/domain/repository/auth_repository.dart';
import 'package:loved_gorod/features/user/data/mappers/user_mapper.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';
import 'package:loved_gorod/shared/mappers/firebase_error_mapper.dart';

/// Реализация [AuthRepository].
/// Только команды авторизации: login, register.
class AuthRepositoryImpl
    with SafeCallMixin, FirebaseErrorMapper
    implements AuthRepository {
  final AuthRemoteDataSource _dataSource;

  AuthRepositoryImpl({required AuthRemoteDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) {
    return safeCall(() async {
      final model = await _dataSource.login(email: email, password: password);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, UserEntity>> register({
    required String email,
    required String password,
    required String name,
  }) {
    return safeCall(() async {
      final model = await _dataSource.register(
        email: email,
        password: password,
        name: name,
      );
      return model.toEntity();
    });
  }
}
