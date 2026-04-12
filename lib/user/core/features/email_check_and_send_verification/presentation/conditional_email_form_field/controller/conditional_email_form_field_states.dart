import 'package:equatable/equatable.dart';

class ConditionalEmailFormFieldStates extends Equatable {

  final bool isValidField;

  const ConditionalEmailFormFieldStates({required this.isValidField,});

  factory ConditionalEmailFormFieldStates.initial() {
    return ConditionalEmailFormFieldStates(
      isValidField: true,
    );
  }

  ConditionalEmailFormFieldStates copyWith({
    bool? isValidField,

  }) {
    return ConditionalEmailFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
  ];
}