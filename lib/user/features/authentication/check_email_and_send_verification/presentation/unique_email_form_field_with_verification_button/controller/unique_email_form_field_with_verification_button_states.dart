import 'package:equatable/equatable.dart';

enum EmailVerificationStatus { verified, notVerified, verifying }

class UniqueEmailFormFieldWithVerificationButtonStates extends Equatable {
  final EmailVerificationStatus emailVerificationStatus;
  final bool disableEmailVerificationButton;

  const UniqueEmailFormFieldWithVerificationButtonStates({
    required this.emailVerificationStatus,
    required this.disableEmailVerificationButton,
  });

  factory UniqueEmailFormFieldWithVerificationButtonStates.initial() {
    return UniqueEmailFormFieldWithVerificationButtonStates(
      emailVerificationStatus: EmailVerificationStatus.notVerified,
      disableEmailVerificationButton: true,
    );
  }

  UniqueEmailFormFieldWithVerificationButtonStates copyWith({
    EmailVerificationStatus? emailVerificationStatus,
    bool? disableEmailVerificationButton,
  }) {
    return UniqueEmailFormFieldWithVerificationButtonStates(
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

class VerifyEmailState extends UniqueEmailFormFieldWithVerificationButtonStates {
  VerifyEmailState({
    required UniqueEmailFormFieldWithVerificationButtonStates previousState,
  }) : super(
         emailVerificationStatus: previousState.emailVerificationStatus,
         disableEmailVerificationButton:
             previousState.disableEmailVerificationButton,
       );
}
