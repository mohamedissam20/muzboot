import 'package:equatable/equatable.dart';

class NameFormFieldStates extends Equatable {
  final bool isValidField;
  final int shakeRevision;

  const NameFormFieldStates({
    required this.isValidField,
    this.shakeRevision = 0,
  });

  factory NameFormFieldStates.initial() {
    return NameFormFieldStates(isValidField: true, shakeRevision: 0);
  }

  NameFormFieldStates copyWith({bool? isValidField, int? shakeRevision}) {
    return NameFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
      shakeRevision: shakeRevision ?? this.shakeRevision,
    );
  }

  @override
  List<Object?> get props => [isValidField, shakeRevision];
}
