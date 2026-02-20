import 'package:equatable/equatable.dart';

class CreateAccountEmailStates extends Equatable {

  final bool isValidField;

  const CreateAccountEmailStates({required this.isValidField,});

  factory CreateAccountEmailStates.initial() {
    return CreateAccountEmailStates(
      isValidField: true,
    );
  }

  CreateAccountEmailStates copyWith({
    bool? isValidField,

  }) {
    return CreateAccountEmailStates(
      isValidField: isValidField ?? this.isValidField,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
  ];
}