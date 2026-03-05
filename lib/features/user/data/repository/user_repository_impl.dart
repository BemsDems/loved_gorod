import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/core/network/safe_call_mixin.dart';
import 'package:loved_gorod/features/user/data/datasources/user_remote_data_source.dart';
import 'package:loved_gorod/features/user/data/mappers/user_mapper.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';
import 'package:loved_gorod/features/user/domain/repository/user_repository.dart';
import 'package:loved_gorod/shared/mappers/firebase_error_mapper.dart';

/// Реализация [UserRepository].
///
/// Строго следует эталону из 02-error-handling.md:
/// — with SafeCallMixin, FirebaseErrorMapper.
/// — все вызовы DataSource — внутри safeCall().
class UserRepositoryImpl
    with SafeCallMixin, FirebaseErrorMapper
    implements UserRepository {
  final UserRemoteDataSource _dataSource;

  UserRepositoryImpl({required UserRemoteDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Either<Failure, UserEntity?>> getUser() {
    return safeCall(() async {
      final model = _dataSource.getCurrentUser();
      return model?.toEntity();
    });
  }

  @override
  Future<Either<Failure, void>> logout() {
    return safeCall(() => _dataSource.logout());
  }
}
