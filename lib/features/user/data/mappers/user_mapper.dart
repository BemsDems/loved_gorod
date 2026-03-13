import 'package:firebase_auth/firebase_auth.dart';
import 'package:loved_gorod/features/user/data/models/user_model.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';

extension UserModelMapper on UserModel {
  /// Преобразует DTO [UserModel] в доменную сущность [UserEntity].
  UserEntity toEntity() {
    return UserEntity(
      id: uid,
      email: email,
      name: displayName,
    );
  }
}

extension FirebaseUserMapper on User {
  /// Маппит Firebase User в DTO [UserModel].
  UserModel toModel() {
    return UserModel(
      uid: uid,
      email: email ?? '',
      displayName: displayName,
    );
  }
}
