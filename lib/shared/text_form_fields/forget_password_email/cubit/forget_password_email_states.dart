import 'package:equatable/equatable.dart';

class ForgetPasswordEmailStates extends Equatable {

  final bool isValidField;

  const ForgetPasswordEmailStates({required this.isValidField,});

  factory ForgetPasswordEmailStates.initial() {
    return ForgetPasswordEmailStates(
      isValidField: true,
    );
  }

  ForgetPasswordEmailStates copyWith({
    bool? isValidField,

  }) {
    return ForgetPasswordEmailStates(
      isValidField: isValidField ?? this.isValidField,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
  ];
}