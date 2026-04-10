import 'package:equatable/equatable.dart';

enum PhoneVerificationStatus { verified, notVerified, verifying }

class PhoneFormFieldWithVerificationButtonStates extends Equatable {
  final PhoneVerificationStatus phoneVerificationStatus;
  final bool disablePhoneVerificationButton;

  const PhoneFormFieldWithVerificationButtonStates({
    required this.phoneVerificationStatus,
    required this.disablePhoneVerificationButton,
  });

  factory PhoneFormFieldWithVerificationButtonStates.initial() {
    return PhoneFormFieldWithVerificationButtonStates(
      phoneVerificationStatus: PhoneVerificationStatus.notVerified,
      disablePhoneVerificationButton: false,
    );
  }

  PhoneFormFieldWithVerificationButtonStates copyWith({
    PhoneVerificationStatus? phoneVerificationStatus,
    bool? disablePhoneVerificationButton,
  }) {
    return PhoneFormFieldWithVerificationButtonStates(
      phoneVerificationStatus:
          phoneVerificationStatus ?? this.phoneVerificationStatus,
      disablePhoneVerificationButton:
          disablePhoneVerificationButton ?? this.disablePhoneVerificationButton,
    );
  }

  @override
  List<Object?> get props => [
    phoneVerificationStatus,
    disablePhoneVerificationButton,
  ];
}

class VerifyPhoneState extends PhoneFormFieldWithVerificationButtonStates {
  VerifyPhoneState({
    required PhoneFormFieldWithVerificationButtonStates previousState,
  }) : super(
         phoneVerificationStatus: previousState.phoneVerificationStatus,
         disablePhoneVerificationButton:
             previousState.disablePhoneVerificationButton,
       );
}
