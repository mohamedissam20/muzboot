import 'package:equatable/equatable.dart';

class PasswordFormFieldStates extends Equatable {

  final bool isValidField;
  final bool isVisiblePassword;

  const PasswordFormFieldStates({required this.isValidField,required this.isVisiblePassword});

  factory PasswordFormFieldStates.initial() {
    return PasswordFormFieldStates(
      isValidField: true,
      isVisiblePassword: false,
    );
  }

  PasswordFormFieldStates copyWith({
    bool? isValidField,
    bool? isVisiblePassword,
  }) {
    return PasswordFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
      isVisiblePassword: isVisiblePassword ?? this.isVisiblePassword,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
    isVisiblePassword,
  ];
}