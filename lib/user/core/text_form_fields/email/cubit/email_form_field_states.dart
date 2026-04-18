import 'package:equatable/equatable.dart';

class EmailFormFieldStates extends Equatable {

  final bool isValidField;

  const EmailFormFieldStates({required this.isValidField,});

  factory EmailFormFieldStates.initial() {
    return EmailFormFieldStates(
      isValidField: true,
    );
  }

  EmailFormFieldStates copyWith({
    bool? isValidField,

  }) {
    return EmailFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
  ];
}