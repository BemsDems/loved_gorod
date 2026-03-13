part of 'geocoding_cubit.dart';

abstract class GeocodingState extends Equatable {
  const GeocodingState();

  @override
  List<Object?> get props => [];
}

class GeocodingInitial extends GeocodingState {}

class GeocodingLoading extends GeocodingState {}

class GeocodingSuccess extends GeocodingState {
  final String address;

  const GeocodingSuccess(this.address);

  @override
  List<Object?> get props => [address];
}

class GeocodingError extends GeocodingState {
  final String message;

  const GeocodingError(this.message);

  @override
  List<Object?> get props => [message];
}
