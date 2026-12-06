import 'package:equatable/equatable.dart';

class AuthenticationUserEntity extends Equatable {
  final String id;
  final String? email;
  final String? emailConfirmedAt;
  final String? phone;
  final String? phoneConfirmedAt;

  const AuthenticationUserEntity({
    required this.id,
    this.email,
    this.emailConfirmedAt,
    this.phone,
    this.phoneConfirmedAt,
  });

  @override
  List<Object?> get props => [
    id,
    email,
    emailConfirmedAt,
    phone,
    phoneConfirmedAt,
  ];
}
