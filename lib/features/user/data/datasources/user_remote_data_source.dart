import 'package:firebase_auth/firebase_auth.dart';
import 'package:loved_gorod/features/user/data/mappers/user_mapper.dart';
import 'package:loved_gorod/features/user/data/models/user_model.dart';

/// Работает напрямую с Firebase Auth SDK.
/// Возвращает DTO (UserModel?). Не ловит исключений — они летят наверх.
class UserRemoteDataSource {
  final FirebaseAuth _firebaseAuth;

  UserRemoteDataSource({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  /// Возвращает DTO текущего пользователя или null если не авторизован.
  UserModel? getCurrentUser() {
    final user = _firebaseAuth.currentUser;
    return user?.toModel();
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }
}
