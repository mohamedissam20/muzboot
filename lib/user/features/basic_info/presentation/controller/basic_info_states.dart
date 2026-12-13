import 'package:equatable/equatable.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/gender_type.dart';

class BasicInfoStates extends Equatable {
  final bool isLoading;
  final GenderType? gender;
  final int genderShakeRevision;
  final String? errorMessage;

  const BasicInfoStates({
    required this.isLoading,
    this.gender,
    this.genderShakeRevision = 0,
    this.errorMessage,
  });

  factory BasicInfoStates.initial() {
    return const BasicInfoStates(isLoading: false);
  }

  BasicInfoStates copyWith({
    bool? isLoading,
    GenderType? gender,
    int? genderShakeRevision,
    bool clearGender = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BasicInfoStates(
      isLoading: isLoading ?? this.isLoading,
      gender: clearGender ? null : gender ?? this.gender,
      genderShakeRevision: genderShakeRevision ?? this.genderShakeRevision,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    gender,
    genderShakeRevision,
    errorMessage,
  ];
}

class BasicInfoCompleted extends BasicInfoStates {
  final AuthenticationUserEntity authenticationUserEntity;

  const BasicInfoCompleted({required this.authenticationUserEntity})
    : super(isLoading: false, gender: null);

  @override
  List<Object?> get props => [...super.props, authenticationUserEntity];
}
