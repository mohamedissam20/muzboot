import 'package:equatable/equatable.dart';

class AgeFormFieldStates extends Equatable {
  final bool isValidField;
  final int shakeRevision;

  const AgeFormFieldStates({
    required this.isValidField,
    this.shakeRevision = 0,
  });

  factory AgeFormFieldStates.initial() {
    return const AgeFormFieldStates(isValidField: true);
  }

  AgeFormFieldStates copyWith({bool? isValidField, int? shakeRevision}) {
    return AgeFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
      shakeRevision: shakeRevision ?? this.shakeRevision,
    );
  }

  @override
  List<Object?> get props => [isValidField, shakeRevision];
}
