import 'package:equatable/equatable.dart';

class UniqueEmailFormFieldStates extends Equatable {

  final bool isValidField;

  const UniqueEmailFormFieldStates({required this.isValidField,});

  factory UniqueEmailFormFieldStates.initial() {
    return UniqueEmailFormFieldStates(
      isValidField: true,
    );
  }

  UniqueEmailFormFieldStates copyWith({
    bool? isValidField,

  }) {
    return UniqueEmailFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
  ];
}