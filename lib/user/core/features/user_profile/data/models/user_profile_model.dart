import 'package:shopping/user/modules/authentication/data/models/authentication_user_model.dart';

import '../../domain/entities/gender_type.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import 'location_model.dart';

class UserProfileModel extends UserProfileEntity {
  final AuthenticationUserModel authenticationUserModel;

  const UserProfileModel({
    required super.id,
    required this.authenticationUserModel,
    super.firstname,
    super.lastname,
    super.age,
    super.gender,
    super.email,
    super.likedProductsIds,
    super.locations,
  }) : super(authenticationUserEntity: authenticationUserModel);

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final Object? id = json['id'];
    final Object? firstname = json['firstname'];
    final Object? lastname = json['lastname'];
    final Object? age = json['age'];
    final Object? gender = json['gender'];
    final Object? email = json['email'];
    final Object? likedProductsIds = json['likedProductsIds'];
    final Object? locations = json['locations'];
    final Object? authenticationUser = json['authenticationUser'];

    if (id is! String ||
        id.trim().isEmpty ||
        (firstname != null && firstname is! String) ||
        (lastname != null && lastname is! String) ||
        (age != null && age is! int) ||
        (gender != null && gender is! String) ||
        (email != null && email is! String) ||
        likedProductsIds is! List ||
        locations is! List ||
        authenticationUser is! Map) {
      throw const FormatException('The user profile response is malformed');
    }

    GenderType? parsedGender;
    if (gender != null) {
      for (final GenderType value in GenderType.values) {
        if (value.name == gender) parsedGender = value;
      }
      if (parsedGender == null) {
        throw const FormatException('The user profile has an invalid gender');
      }
    }

    final List<String> parsedLikedProductsIds = <String>[];
    for (final Object? productId in likedProductsIds) {
      if (productId is! String || productId.trim().isEmpty) {
        throw const FormatException(
          'The user profile has an invalid liked product id',
        );
      }
      parsedLikedProductsIds.add(productId.trim());
    }

    final List<LocationModel> parsedLocations = <LocationModel>[];
    for (final Object? location in locations) {
      if (location is! Map) {
        throw const FormatException('The user profile has an invalid location');
      }
      parsedLocations.add(
        LocationModel.fromJson(Map<String, dynamic>.from(location)),
      );
    }

    return UserProfileModel(
      id: id.trim(),
      firstname: (firstname as String?)?.trim(),
      lastname: (lastname as String?)?.trim(),
      age: age as int?,
      gender: parsedGender,
      email: (email as String?)?.trim(),
      likedProductsIds: parsedLikedProductsIds,
      locations: parsedLocations,
      authenticationUserModel: AuthenticationUserModel.fromJson(
        Map<String, dynamic>.from(authenticationUser),
      ),
    );
  }

  UserProfileEntity toEntity() {
    return UserProfileEntity(
      id: id,
      firstname: firstname,
      lastname: lastname,
      age: age,
      gender: gender,
      email: email,
      likedProductsIds: likedProductsIds,
      locations: locations
          .map(
            (LocationEntity location) => LocationEntity(
              latitude: location.latitude,
              longitude: location.longitude,
              id: location.id,
              name: location.name,
              written: location.written,
            ),
          )
          .toList(),
      authenticationUserEntity: authenticationUserModel.toEntity(),
    );
  }
}
