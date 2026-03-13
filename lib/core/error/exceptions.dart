class AuthException implements Exception {
  final String message;
  const AuthException({required this.message});
}

class ServerException implements Exception {
  final String message;
  const ServerException({required this.message});
}

class NetworkException implements Exception {
  final String message;
  const NetworkException({required this.message});
}

class CacheException implements Exception {
  final String message;
  const CacheException({required this.message});
}

class GeocodingException implements Exception {
  final String message;
  const GeocodingException({required this.message});
}

