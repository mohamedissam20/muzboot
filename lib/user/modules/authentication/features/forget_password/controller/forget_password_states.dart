import 'package:equatable/equatable.dart';

class ForgetPasswordStates extends Equatable {
  final bool startLoading;

  const ForgetPasswordStates({required this.startLoading});

  factory ForgetPasswordStates.initial() {
    return const ForgetPasswordStates(startLoading: false);
  }

  ForgetPasswordStates copyWith({bool? startLoading}) {
    return ForgetPasswordStates(startLoading: startLoading ?? this.startLoading);
  }

  @override
  List<Object?> get props => [startLoading];
}

class NavigateToRecoveryOtpScreen extends ForgetPasswordStates {
  final String email;

  const NavigateToRecoveryOtpScreen({required this.email}) : super(startLoading: false);

  @override
  List<Object?> get props => [...super.props, email];
}
