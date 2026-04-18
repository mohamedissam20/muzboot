import 'package:equatable/equatable.dart';

class ConditionalNameFormFieldStates extends Equatable {

  final bool isValidField;

  const ConditionalNameFormFieldStates({required this.isValidField,});

  factory ConditionalNameFormFieldStates.initial() {
    return ConditionalNameFormFieldStates(
      isValidField: true,
    );
  }

  ConditionalNameFormFieldStates copyWith({
    bool? isValidField,

  }) {
    return ConditionalNameFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
  ];
}