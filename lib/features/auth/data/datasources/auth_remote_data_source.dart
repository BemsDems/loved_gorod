import 'package:firebase_auth/firebase_auth.dart';
import 'package:loved_gorod/features/user/data/mappers/user_mapper.dart';
import 'package:loved_gorod/features/user/data/models/user_model.dart';

/// Работает напрямую с Firebase Auth SDK. Возвращает DTO (UserModel).
/// ЗАПРЕЩЕНО: try-catch, Either, стримы, геттеры состояния.
/// Исключения летят наверх к SafeCallMixin.
class AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;

  AuthRemoteDataSource({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final credentials = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credentials.user!.toModel();
  }

  Future<UserModel> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final credentials = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credentials.user!.updateDisplayName(name);
    return _firebaseAuth.currentUser!.toModel();
  }
}
