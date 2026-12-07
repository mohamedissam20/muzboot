import 'package:equatable/equatable.dart';

class AuthenticationUserEntity extends Equatable {
  final String id;
  final String? email;
  final String? emailConfirmedAt;
  final String? phone;
  final String? phoneConfirmedAt;
  final bool isAnonymous;

  const AuthenticationUserEntity({
    required this.id,
    this.email,
    this.emailConfirmedAt,
    this.phone,
    this.phoneConfirmedAt,
    this.isAnonymous = false,
  });

  @override
  List<Object?> get props => [
    id,
    email,
    emailConfirmedAt,
    phone,
    phoneConfirmedAt,
    isAnonymous,
  ];
}
