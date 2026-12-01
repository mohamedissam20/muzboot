import 'package:equatable/equatable.dart';

class UserProfileEntity extends Equatable {
  final String id;
  final String fullName;
  final String? imageLink;

  const UserProfileEntity({
    required this.id,
    required this.fullName,
    required this.imageLink,
  });

  @override
  List<Object?> get props => [id, fullName, imageLink];
}
