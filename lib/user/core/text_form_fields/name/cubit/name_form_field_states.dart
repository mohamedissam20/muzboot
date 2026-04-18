import 'package:equatable/equatable.dart';

class NameFormFieldStates extends Equatable {

  final bool isValidField;

  const NameFormFieldStates({required this.isValidField,});

  factory NameFormFieldStates.initial() {
    return NameFormFieldStates(
      isValidField: true,
    );
  }

  NameFormFieldStates copyWith({
    bool? isValidField,

  }) {
    return NameFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
  ];
}