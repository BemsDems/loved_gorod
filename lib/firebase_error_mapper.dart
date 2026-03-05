import 'package:firebase_core/firebase_core.dart';
import 'package:loved_gorod/core/error/failure.dart';

mixin FirebaseErrorMapper {
  Failure mapError(Object error) {
    if (error is FirebaseException) {
      return ServerFailure(message: error.message ?? 'Ошибка сервера');
    }
    if (error is Failure) return error;
    return const ServerFailure(message: 'Неизвестная ошибка');
  }
}