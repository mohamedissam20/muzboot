import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  static const String firstnameEndPoint = "user_firstname";
  static const String lastnameEndPoint = "user_lastname";
  static const String phoneEndPoint = "user_phone";
  static const String emailEndPoint = "user_email";
  static const String latEndPoint = "user_lat";
  static const String lngEndPoint = "user_lng";
  static const String idEndPoint = "user_id";
  static const String writtenLocationEndPoint = "user_writtenLocation";
  static const String imageEndPoint = "user_image";
  static const String pinEndPoint = "user_pin";
  static const String countryKeyEndPoint = "user_countryKey"; //+20
  static const String countryCodeEndPoint = "user_countryCode"; //EG
  static const String countryEndPoint = "user_country";
  static const String cityEndPoint = "user_city";

  const UserModel({
    required super.firstname,
    required super.lastname,
    required super.phone,
    required super.email,
    required super.lat,
    required super.lng,
    required super.id,
    required super.writtenLocation,
    required super.image,
    required super.pin,
    required super.countryKey,
    required super.countryCode,
    super.country,
    super.city,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      firstname: json[firstnameEndPoint],
      lastname: json[lastnameEndPoint],
      phone: json[phoneEndPoint],
      email: json[emailEndPoint],
      lat: json[latEndPoint],
      lng: json[lngEndPoint],
      id: json[idEndPoint],
      writtenLocation: json[writtenLocationEndPoint],
      image: json[imageEndPoint],
      pin: json[pinEndPoint],
      countryKey: json[countryKeyEndPoint],
      countryCode: json[countryCodeEndPoint],
      country: json[countryEndPoint],
      city: json[cityEndPoint],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      firstnameEndPoint: firstname,
      lastnameEndPoint: lastname,
      phoneEndPoint: phone,
      emailEndPoint: email,
      latEndPoint: lat,
      lngEndPoint: lng,
      idEndPoint: id,
      writtenLocationEndPoint: writtenLocation,
      imageEndPoint: image,
      pinEndPoint: pin,
      countryKeyEndPoint: countryKey,
      countryCodeEndPoint: countryCode,
      countryEndPoint: country,
      cityEndPoint: city,
    };
  }

  UserEntity toEntity() {
    return UserEntity(
      firstname: firstname,
      lastname: lastname,
      phone: phone,
      email: email,
      lat: lat,
      lng: lng,
      id: id,
      writtenLocation: writtenLocation,
      image: image,
      pin: pin,
      countryKey: countryKey,
      countryCode: countryCode,
      country: country,
      city: city,
    );
  }
}
