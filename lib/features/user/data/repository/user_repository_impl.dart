import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/core/network/safe_call_mixin.dart';
import 'package:loved_gorod/features/user/data/mappers/user_mapper.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';
import 'package:loved_gorod/features/user/domain/repository/user_repository.dart';
import 'package:loved_gorod/shared/mappers/firebase_error_mapper.dart';

class UserRepositoryImpl extends Object
    with FirebaseErrorMapper, SafeCallMixin
    implements UserRepository {
  final FirebaseAuth _firebaseAuth;

  UserRepositoryImpl({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  @override
  Future<Either<Failure, UserEntity?>> getUser() => safeCall(() async {
        final user = _firebaseAuth.currentUser;
        if (user == null) return null;
        // Firebase User → UserModel → UserEntity (через маппер)
        return user.toModel().toEntity();
      });

  @override
  Future<Either<Failure, void>> logout() => safeCall(() async {
        await _firebaseAuth.signOut();
      });
}

