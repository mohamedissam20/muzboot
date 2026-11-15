import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/entities/user_data_entity.dart';

class RememberMeStates extends Equatable {
  final bool startLoading;
  final bool isSessionActionRunning;
  final UserDataEntity? userDataEntity;

  const RememberMeStates({
    required this.startLoading,
    this.isSessionActionRunning = false,
    this.userDataEntity,
  });

  factory RememberMeStates.initial() {
    return const RememberMeStates(startLoading: false);
  }

  RememberMeStates copyWith({
    bool? startLoading,
    bool? isSessionActionRunning,
    UserDataEntity? userDataEntity,
  }) {
    return RememberMeStates(
      startLoading: startLoading ?? this.startLoading,
      isSessionActionRunning:
          isSessionActionRunning ?? this.isSessionActionRunning,
      userDataEntity: userDataEntity ?? this.userDataEntity,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    isSessionActionRunning,
    userDataEntity,
  ];
}

class RememberMeFailureState extends RememberMeStates {
  final Failure failure;
  final bool shouldGoToLogin;

  const RememberMeFailureState({
    required this.failure,
    required this.shouldGoToLogin,
    super.userDataEntity,
  }) : super(startLoading: false);

  @override
  List<Object?> get props => [...super.props, failure, shouldGoToLogin];
}
