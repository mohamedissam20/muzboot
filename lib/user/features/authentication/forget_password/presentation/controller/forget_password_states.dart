import 'package:equatable/equatable.dart';

class ForgetPasswordStates extends Equatable {
  final bool startLoading;

  const ForgetPasswordStates({required this.startLoading});

  factory ForgetPasswordStates.initial() {
    return const ForgetPasswordStates(startLoading: false);
  }

  ForgetPasswordStates copyWith({bool? startLoading}) {
    return ForgetPasswordStates(
      startLoading: startLoading ?? this.startLoading,
    );
  }

  @override
  List<Object?> get props => [startLoading];
}
