import 'package:equatable/equatable.dart';

class PriceFormFieldStates extends Equatable {
  final bool isValidField;
  final int shakeRevision;

  const PriceFormFieldStates({
    required this.isValidField,
    this.shakeRevision = 0,
  });

  factory PriceFormFieldStates.initial() {
    return PriceFormFieldStates(isValidField: true, shakeRevision: 0);
  }

  PriceFormFieldStates copyWith({bool? isValidField, int? shakeRevision}) {
    return PriceFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
      shakeRevision: shakeRevision ?? this.shakeRevision,
    );
  }

  @override
  List<Object?> get props => [isValidField, shakeRevision];
}
