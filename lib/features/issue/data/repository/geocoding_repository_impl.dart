import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/exceptions.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/core/network/safe_call_mixin.dart';
import 'package:loved_gorod/features/issue/domain/repository/geocoding_repository.dart';
import 'package:loved_gorod/shared/mappers/geocoding_error_mapper.dart';

class GeocodingRepositoryImpl
    with GeocodingErrorMapper, SafeCallMixin
    implements GeocodingRepository {
  final http.Client _client;

  static const String _dadataApiKey = "edbc3369aa11acc7fd55f510c1224357e2e45b25";
  static const String _dadataSecretKey = "6f3b966cb58f3d77ee5afa87824b1f7c6049cfd8";

  GeocodingRepositoryImpl({required http.Client client}) : _client = client;

  @override
  Future<Either<Failure, String>> getAddress(LatLng point) => safeCall(() async {
        final url = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?format=json&lat=${point.latitude}&lon=${point.longitude}&zoom=18&addressdetails=1&accept-language=ru',
        );

        final response = await _client.get(
          url,
          headers: {'User-Agent': 'com.belovedcity.app'},
        );

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final addressData = data['address'];

          if (addressData == null) return "Адрес не определен";

          List<String> parts = [];

          if (addressData['state'] != null) parts.add(addressData['state']);

          final city = addressData['city'] ??
              addressData['town'] ??
              addressData['village'] ??
              addressData['hamlet'];
          if (city != null) parts.add(city);

          final road = addressData['road'] ??
              addressData['pedestrian'] ??
              addressData['highway'];
          if (road != null) parts.add(road);

          if (addressData['house_number'] != null) {
            parts.add('д. ${addressData['house_number']}');
          }

          if (parts.isEmpty) {
            return data['display_name'] ?? "Адрес не найден";
          }

          return parts.join(', ');
        } else {
          throw GeocodingException(
            message: "Ошибка сервера карт (${response.statusCode})",
          );
        }
      });

  @override
  Future<Either<Failure, LatLng?>> getCoordinates(String address) =>
      safeCall(() async {
        final url = Uri.parse("https://cleaner.dadata.ru/api/v1/clean/address");
        final body = json.encode([address]);

        final response = await _client.post(
          url,
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Token $_dadataApiKey",
            "X-Secret": _dadataSecretKey,
          },
          body: body,
        );

        if (response.statusCode == 200) {
          final List data = json.decode(response.body);
          if (data.isNotEmpty) {
            final result = data[0];
            final latStr = result['geo_lat'];
            final lonStr = result['geo_lon'];

            if (latStr != null && lonStr != null) {
              final lat = double.tryParse(latStr.toString());
              final lon = double.tryParse(lonStr.toString());

              if (lat != null && lon != null) {
                return LatLng(lat, lon);
              }
            }
          }
          return null;
        } else {
          throw GeocodingException(
            message: "Ошибка DaData: ${response.statusCode}",
          );
        }
      });
}
