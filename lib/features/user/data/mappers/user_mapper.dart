import 'package:firebase_auth/firebase_auth.dart';
import 'package:loved_gorod/features/user/data/models/user_model.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';

/// Маппинг Firebase User → UserModel.
extension FirebaseUserMapper on User {
  UserModel toModel() => UserModel(
        id: uid,
        email: email ?? '',
        name: displayName ?? '',
      );
}

/// Маппинг UserModel → UserEntity.
extension UserModelMapper on UserModel {
  UserEntity toEntity() => UserEntity(
        id: id,
        email: email,
        name: name,
      );
}
