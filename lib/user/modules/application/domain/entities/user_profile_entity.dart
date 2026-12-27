import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/domain/entities/location_entity.dart';

import '../../features/basic_info/domain/entities/gender_type.dart';

class UserProfileEntity extends Equatable {
  final String id;
  final String? firstname;
  final String? lastname;
  final int? age;
  final GenderType? gender;
  final String? email;
  final List<String> likedProductsIds;
  final List<LocationEntity> locations;
  final AuthenticationUserEntity authenticationUserEntity;

  const UserProfileEntity({
    required this.id,
    required this.authenticationUserEntity,
    this.firstname,
    this.lastname,
    this.age,
    this.gender,
    this.email,
    this.likedProductsIds = const <String>[],
    this.locations = const <LocationEntity>[],
  });

  factory UserProfileEntity.fromAuthenticationUserEntity({
    required AuthenticationUserEntity authenticationUserEntity,
  }) {
    return UserProfileEntity(
      id: authenticationUserEntity.id,
      email: authenticationUserEntity.email,
      authenticationUserEntity: authenticationUserEntity,
    );
  }

  @override
  List<Object?> get props => [
    id,
    firstname,
    lastname,
    age,
    gender,
    email,
    likedProductsIds,
    locations,
    authenticationUserEntity,
  ];
}
