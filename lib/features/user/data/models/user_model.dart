import 'package:equatable/equatable.dart';

/// DTO (Data Transfer Object) для пользователя, получаемый из Firebase.
/// Это модель слоя Data — не бизнес-логика.
class UserModel extends Equatable {
  final String uid;
  final String email;
  final String? displayName;

  const UserModel({
    required this.uid,
    required this.email,
    this.displayName,
  });

  @override
  List<Object?> get props => [uid, email, displayName];
}
