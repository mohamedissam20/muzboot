import 'package:equatable/equatable.dart';

enum EmailVerificationStatus { verified, notVerified, verifying }

class EmailFormFieldWithVerificationButtonStates extends Equatable {
  final EmailVerificationStatus emailVerificationStatus;
  final bool disableEmailVerificationButton;

  const EmailFormFieldWithVerificationButtonStates({
    required this.emailVerificationStatus,
    required this.disableEmailVerificationButton,
  });

  factory EmailFormFieldWithVerificationButtonStates.initial() {
    return EmailFormFieldWithVerificationButtonStates(
      emailVerificationStatus: EmailVerificationStatus.notVerified,
      disableEmailVerificationButton: false,
    );
  }

  EmailFormFieldWithVerificationButtonStates copyWith({
    EmailVerificationStatus? emailVerificationStatus,
    bool? disableEmailVerificationButton,
  }) {
    return EmailFormFieldWithVerificationButtonStates(
      emailVerificationStatus:
          emailVerificationStatus ?? this.emailVerificationStatus,
      disableEmailVerificationButton:
          disableEmailVerificationButton ?? this.disableEmailVerificationButton,
    );
  }

  @override
  List<Object?> get props => [
    emailVerificationStatus,
    disableEmailVerificationButton,
  ];
}

class VerifyEmailState extends EmailFormFieldWithVerificationButtonStates {
  VerifyEmailState({
    required EmailFormFieldWithVerificationButtonStates previousState,
  }) : super(
         emailVerificationStatus: previousState.emailVerificationStatus,
         disableEmailVerificationButton:
             previousState.disableEmailVerificationButton,
       );
}
