import 'package:equatable/equatable.dart';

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
  }){
    return RegisterStates(
      startLoading: startLoading ?? this.startLoading,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      remindMe: remindMe ?? this.remindMe,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    selectedIndex,
    remindMe,
  ];
}

class NavigateToHomeScreen extends RegisterStates {
  NavigateToHomeScreen({required RegisterStates previousState}) : super(
    startLoading: previousState.startLoading,
    selectedIndex: previousState.selectedIndex,
    remindMe: previousState.remindMe,
  );
}

class NavigateToSendEmailScreen extends RegisterStates {
  final String email;
  NavigateToSendEmailScreen({required RegisterStates previousState,required this.email}) : super(
    startLoading: previousState.startLoading,
    selectedIndex: previousState.selectedIndex,
    remindMe: previousState.remindMe,
  );
}