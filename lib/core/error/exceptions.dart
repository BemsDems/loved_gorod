/// Исключение при ошибке на сервере / Firebase.
/// Кидается из слоя DataSource, перехватывается в RepositoryImpl через SafeCallMixin.
class ServerException implements Exception {
  final String message;

  const ServerException({required this.message});

  @override
  String toString() => 'ServerException: $message';
}

/// Исключение при ошибке чтения / записи локального кэша.
class CacheException implements Exception {
  final String message;

  const CacheException({required this.message});

  @override
  String toString() => 'CacheException: $message';
}

/// Исключение при ошибке аутентификации.
class AuthException implements Exception {
  final String message;

  const AuthException({required this.message});

  @override
  String toString() => 'AuthException: $message';
}

/// Исключение при отсутствии или потере сетевого соединения.
class NetworkException implements Exception {
  final String message;

  const NetworkException({required this.message});

  @override
  String toString() => 'NetworkException: $message';
}
