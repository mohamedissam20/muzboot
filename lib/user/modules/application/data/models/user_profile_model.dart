import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_model.dart';
import 'package:shopping/user/modules/application/features/basic_info/domain/entities/gender_type.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/data/models/location_model.dart';
import 'package:shopping/user/modules/application/domain/entities/user_profile_entity.dart';
import 'package:shopping/user/core/utils/json_value_reader.dart';

class UserProfileModel extends UserProfileEntity {
  static const String idEndPoint = 'id';
  static const String firstnameEndPoint = 'firstname';
  static const String lastnameEndPoint = 'lastname';
  static const String ageEndPoint = 'age';
  static const String genderEndPoint = 'gender';
  static const String emailEndPoint = 'email';
  static const String authenticationUserEntityEndPoint = 'authenticationUser';
  static const String likedProductsIdsEndPoint = 'likedProductsIds';
  static const String locationsEndPoint = 'locations';

  const UserProfileModel({required super.id, required super.firstname, required super.lastname, required super.age, required super.gender, required super.email, required super.likedProductsIds, required super.locations, required super.authenticationUserEntity});

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final List<String> likedProductsIds = JsonValueReader.requiredList<String>(json, likedProductsIdsEndPoint);
    if (likedProductsIds.any((String id) => id.trim().isEmpty)) {
      throw const FormatException('A liked product id is invalid.');
    }

    return UserProfileModel(
      id: JsonValueReader.requiredString(json, idEndPoint),
      firstname: JsonValueReader.optionalString(json, firstnameEndPoint),
      lastname: JsonValueReader.optionalString(json, lastnameEndPoint),
      age: JsonValueReader.optionalInt(json, ageEndPoint),
      gender: JsonValueReader.optionalEnum(json, genderEndPoint, GenderType.values),
      email: JsonValueReader.optionalString(json, emailEndPoint),
      likedProductsIds: likedProductsIds,
      locations: JsonValueReader.requiredModelList<LocationModel>(json, locationsEndPoint, LocationModel.fromJson),
      authenticationUserEntity: AuthenticationUserModel.fromJson(JsonValueReader.requiredMap(json, authenticationUserEntityEndPoint)).toEntity(),
    );
  }
}
