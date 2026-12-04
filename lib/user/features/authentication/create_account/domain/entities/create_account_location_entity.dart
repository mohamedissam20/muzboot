import 'package:equatable/equatable.dart';

class CreateAccountLocationEntity extends Equatable {
  final num latitude;
  final num longitude;
  final String displayName;

  const CreateAccountLocationEntity({
    required this.latitude,
    required this.longitude,
    required this.displayName,
  });

  @override
  List<Object?> get props => [latitude, longitude, displayName];
}
