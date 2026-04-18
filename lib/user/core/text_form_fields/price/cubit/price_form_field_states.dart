import 'package:equatable/equatable.dart';

class PriceFormFieldStates extends Equatable {

  final bool isValidField;

  const PriceFormFieldStates({required this.isValidField,});

  factory PriceFormFieldStates.initial() {
    return PriceFormFieldStates(
      isValidField: true,
    );
  }

  PriceFormFieldStates copyWith({
    bool? isValidField,

  }) {
    return PriceFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
  ];
}