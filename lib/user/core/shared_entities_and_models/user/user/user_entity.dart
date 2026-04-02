import 'package:equatable/equatable.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';

class UserEntity extends Equatable {
  static const _unset = Object();

  final String firstname;
  final String lastname;
  final String phone;
  final String email;
  final num? lat;
  final num? lng;
  final String? id;
  final String writtenLocation;
  final String? image;
  final String? pin;
  final String countryKey;
  final String countryCode;

  const UserEntity({
    required this.firstname,
    required this.lastname,
    required this.phone,
    required this.email,
    required this.lat,
    required this.lng,
    required this.id,
    required this.writtenLocation,
    required this.image,
    required this.pin,
    required this.countryKey,
    required this.countryCode,
  });

  UserEntity copyWith({
    String? firstname,
    String? lastname,
    String? phone,
    String? email,
    Object? lat = _unset,
    Object? lng = _unset,
    Object? id = _unset,
    String? writtenLocation,
    Object? image = _unset,
    Object? pin = _unset,
    String? countryKey,
    String? countryCode,
  }) {
    return UserEntity(
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      lat: lat == _unset ? this.lat : lat as num?,
      lng: lng == _unset ? this.lng : lng as num?,
      id: id == _unset ? this.id : id as String?,
      writtenLocation: writtenLocation ?? this.writtenLocation,
      image: image == _unset ? this.image : image as String?,
      pin: pin == _unset ? this.pin : pin as String?,
      countryKey: countryKey ?? this.countryKey,
      countryCode: countryCode ?? this.countryCode,
    );
  }

  @override
  List<Object?> get props => [
    firstname,
    lastname,
    phone,
    email,
    lat,
    lng,
    id,
    writtenLocation,
    image,
    pin,
    countryKey,
    countryCode,
  ];
}
