import 'package:equatable/equatable.dart';

class ResetPasswordStates extends Equatable {
  final bool startLoading;

  const ResetPasswordStates({
    required this.startLoading,
  });

  factory ResetPasswordStates.initial() {
    return ResetPasswordStates(
      startLoading: true,
    );
  }

  ResetPasswordStates copyWith({
    bool? startLoading,
  }) {
    return ResetPasswordStates(
      startLoading: startLoading ?? this.startLoading,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
  ];
}

