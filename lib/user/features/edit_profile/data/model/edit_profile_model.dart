import 'package:shopping/user/core/features/get_user_data/data/models/user_model.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';

class EditProfileModel extends EditProfileEntity {
  const EditProfileModel({
    required super.firstname,
    required super.lastname,
    required super.countryCode,
    required super.countryKey,
    required super.phone,
    required super.pin,
    required super.id,
  });

  Map<String, dynamic> toMap() {
    return {
      UserModel.firstnameEndPoint: firstname,
      UserModel.lastnameEndPoint: lastname,
      UserModel.countryCodeEndPoint: countryCode,
      UserModel.countryKeyEndPoint: countryKey,
      UserModel.phoneEndPoint: phone,
      UserModel.pinEndPoint: pin,
      UserModel.idEndPoint: id,
    };
  }
}
