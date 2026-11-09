import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';

class RegisterStates extends Equatable {
  final bool startLoading;
  final int selectedIndex;
  final bool remindMe;

  const RegisterStates({
    required this.startLoading,
    required this.selectedIndex,
    required this.remindMe,
  });

  factory RegisterStates.initial() {
    return RegisterStates(
      startLoading: false,
      selectedIndex: 0,
      remindMe: false,
    );
  }

  RegisterStates copyWith({
    bool? startLoading,
    int? selectedIndex,
    bool? remindMe,
  }) {
    return RegisterStates(
      startLoading: startLoading ?? this.startLoading,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      remindMe: remindMe ?? this.remindMe,
    );
  }

  @override
  List<Object?> get props => [startLoading, selectedIndex, remindMe];
}

class NavigateToHomeScreen extends RegisterStates {
  final UserDataEntity userDataEntity;

  NavigateToHomeScreen({
    required RegisterStates previousState,
    required this.userDataEntity,
  }) : super(
         startLoading: previousState.startLoading,
         selectedIndex: previousState.selectedIndex,
         remindMe: previousState.remindMe,
       );

  @override
  List<Object?> get props => [...super.props, userDataEntity];
}

class NavigateToGuestHomeScreen extends RegisterStates {
  NavigateToGuestHomeScreen({required RegisterStates previousState})
    : super(
        startLoading: previousState.startLoading,
        selectedIndex: previousState.selectedIndex,
        remindMe: previousState.remindMe,
      );
}
