import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/exceptions.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/core/network/safe_call_mixin.dart';
import 'package:loved_gorod/features/auth/domain/repository/auth_repository.dart';
import 'package:loved_gorod/features/user/data/mappers/user_mapper.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';
import 'package:loved_gorod/shared/mappers/firebase_error_mapper.dart';

/// Реализация репозитория авторизации.
class AuthRepositoryImpl
    with FirebaseErrorMapper, SafeCallMixin
    implements AuthRepository {
  final FirebaseAuth _firebaseAuth;

  AuthRepositoryImpl({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    return safeCall(() async {
      try {
        final credential = await _firebaseAuth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        final firebaseUser = credential.user;
        if (firebaseUser == null) {
          throw const AuthException(message: 'Пользователь не найден (null).');
        }
        // Firebase User → UserModel → UserEntity (через маппер)
        return firebaseUser.toModel().toEntity();
      } on FirebaseAuthException catch (e) {
        throw mapFirebaseAuthException(e);
      }
    });
  }

  @override
  Future<Either<Failure, UserEntity>> register({
    required String email,
    required String password,
    required String name,
  }) async {
    return safeCall(() async {
      try {
        final credential = await _firebaseAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        final firebaseUser = credential.user;
        if (firebaseUser == null) {
          throw const AuthException(message: 'Пользователь не найден (null).');
        }
        // Обновляем displayName в Firebase
        await firebaseUser.updateDisplayName(name);
        // Маппим с уже готовым именем через mapper
        return firebaseUser.toModel().toEntity();
      } on FirebaseAuthException catch (e) {
        throw mapFirebaseAuthException(e);
      }
    });
  }
}

