import 'package:equatable/equatable.dart';

class EditProfileEntity extends Equatable{

  final String firstname;
  final String lastname;
  final String countryCode;
  final String countryKey;
  final String phone;
  final String? pin;
  final String id;

  const EditProfileEntity({
    required this.firstname,
    required this.lastname,
    required this.countryCode,
    required this.countryKey,
    required this.phone,
    required this.pin,
    required this.id,
  });

  @override
  List<Object?> get props => [
    firstname,
    lastname,
    countryCode,
    countryKey,
    phone,
    pin,
    id,
  ];
}