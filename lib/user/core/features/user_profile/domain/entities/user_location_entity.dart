import 'package:equatable/equatable.dart';

class UserLocationEntity extends Equatable {
  final String id;
  final String userId;
  final String name;
  final double latitude;
  final double longitude;

  const UserLocationEntity({
    required this.id,
    required this.userId,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [id, userId, name, latitude, longitude];
}
