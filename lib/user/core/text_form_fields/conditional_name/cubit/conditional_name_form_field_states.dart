import 'package:equatable/equatable.dart';

class ConditionalNameFormFieldStates extends Equatable {
  final bool isValidField;
  final int shakeRevision;

  const ConditionalNameFormFieldStates({
    required this.isValidField,
    this.shakeRevision = 0,
  });

  factory ConditionalNameFormFieldStates.initial() {
    return ConditionalNameFormFieldStates(isValidField: true, shakeRevision: 0);
  }

  ConditionalNameFormFieldStates copyWith({
    bool? isValidField,
    int? shakeRevision,
  }) {
    return ConditionalNameFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
      shakeRevision: shakeRevision ?? this.shakeRevision,
    );
  }

  @override
  List<Object?> get props => [isValidField, shakeRevision];
}
