import 'package:http/http.dart';
import 'package:loved_gorod/core/error/exceptions.dart';
import 'package:loved_gorod/core/error/failure.dart';

/// Маппер ошибок геокодинга. Не зависит от Firebase.
mixin GeocodingErrorMapper {
  /// Универсальный маппер исключений для GeocodingRepository.
  Failure mapExceptionToFailure(Object exception) {
    if (exception is GeocodingException) {
      return GeocodingFailure(message: exception.message);
    }
    if (exception is ServerException) {
      return ServerFailure(message: exception.message);
    }
    if (exception is NetworkException) {
      return NetworkFailure(message: exception.message);
    }
    if (exception is CacheException) {
      return CacheFailure(message: exception.message);
    }
    if (exception is ClientException) {
      return GeocodingFailure(message: exception.message);
    }

    final errorStr = exception.toString().replaceAll('Exception: ', '');
    return UnknownFailure(message: errorStr);
  }
}
