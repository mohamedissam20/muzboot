import 'package:equatable/equatable.dart';

class EmailFormFieldStates extends Equatable {
  final bool isValidField;
  final int shakeRevision;

  const EmailFormFieldStates({
    required this.isValidField,
    this.shakeRevision = 0,
  });

  factory EmailFormFieldStates.initial() {
    return EmailFormFieldStates(isValidField: true, shakeRevision: 0);
  }

  EmailFormFieldStates copyWith({bool? isValidField, int? shakeRevision}) {
    return EmailFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
      shakeRevision: shakeRevision ?? this.shakeRevision,
    );
  }

  @override
  List<Object?> get props => [isValidField, shakeRevision];
}
