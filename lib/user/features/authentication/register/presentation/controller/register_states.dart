import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';

class RegisterStates extends Equatable {
  final bool startLoading;
  final int selectedIndex;
  final bool rememberMe;

  const RegisterStates({
    required this.startLoading,
    required this.selectedIndex,
    required this.rememberMe,
  });

  factory RegisterStates.initial() {
    return RegisterStates(
      startLoading: false,
      selectedIndex: 0,
      rememberMe: false,
    );
  }

  RegisterStates copyWith({
    bool? startLoading,
    int? selectedIndex,
    bool? rememberMe,
  }) {
    return RegisterStates(
      startLoading: startLoading ?? this.startLoading,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      rememberMe: rememberMe ?? this.rememberMe,
    );
  }

  @override
  List<Object?> get props => [startLoading, selectedIndex, rememberMe];
}

class NavigateToHomeScreen extends RegisterStates {
  final UserDataEntity userDataEntity;

  NavigateToHomeScreen({
    required RegisterStates previousState,
    required this.userDataEntity,
  }) : super(
         startLoading: previousState.startLoading,
         selectedIndex: previousState.selectedIndex,
         rememberMe: previousState.rememberMe,
       );

  @override
  List<Object?> get props => [...super.props, userDataEntity];
}
