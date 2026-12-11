import 'package:equatable/equatable.dart';

class PasswordFormFieldStates extends Equatable {
  final bool isValidField;
  final bool isVisiblePassword;
  final int shakeRevision;

  const PasswordFormFieldStates({
    required this.isValidField,
    required this.isVisiblePassword,
    this.shakeRevision = 0,
  });

  factory PasswordFormFieldStates.initial() {
    return PasswordFormFieldStates(
      isValidField: true,
      isVisiblePassword: false,
      shakeRevision: 0,
    );
  }

  PasswordFormFieldStates copyWith({
    bool? isValidField,
    bool? isVisiblePassword,
    int? shakeRevision,
  }) {
    return PasswordFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
      isVisiblePassword: isVisiblePassword ?? this.isVisiblePassword,
      shakeRevision: shakeRevision ?? this.shakeRevision,
    );
  }

  @override
  List<Object?> get props => [isValidField, isVisiblePassword, shakeRevision];
}
