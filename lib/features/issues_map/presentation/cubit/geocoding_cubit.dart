import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:loved_gorod/features/issue/domain/repository/geocoding_repository.dart';

part 'geocoding_state.dart';

class GeocodingCubit extends Cubit<GeocodingState> {
  final GeocodingRepository _geocodingRepository;

  GeocodingCubit({required GeocodingRepository geocodingRepository})
      : _geocodingRepository = geocodingRepository,
        super(GeocodingInitial());

  Future<void> getAddress(LatLng point) async {
    emit(GeocodingLoading());

    final result = await _geocodingRepository.getAddress(point);

    result.fold(
      (failure) => emit(GeocodingError(failure.message)),
      (address) => emit(GeocodingSuccess(address)),
    );
  }

  void reset() {
    emit(GeocodingInitial());
  }
}
