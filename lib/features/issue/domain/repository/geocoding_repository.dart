import 'package:fpdart/fpdart.dart';
import 'package:latlong2/latlong.dart';
import 'package:loved_gorod/core/error/failure.dart';

abstract interface class GeocodingRepository {
  /// Получить строковый адрес по координатам [point].
  Future<Either<Failure, String>> getAddress(LatLng point);

  /// Получить координаты [LatLng] по строковому адресу [address].
  Future<Either<Failure, LatLng?>> getCoordinates(String address);
}
