import 'package:equatable/equatable.dart';

class UniquePhoneFormFieldStates extends Equatable {

  final bool isValidField;
  final String countryCode;
  final String writtenPhoneLength;
  final String finalNumberLength;
  final String countryKey;

  const UniquePhoneFormFieldStates({
    required this.isValidField,
    required this.countryCode,
    required this.writtenPhoneLength,
    required this.finalNumberLength,
    required this.countryKey,
  });

  factory UniquePhoneFormFieldStates.initial() {
    return UniquePhoneFormFieldStates(
      isValidField: true,
      countryCode : "EG",
      writtenPhoneLength : "0",
      finalNumberLength : "11",
      countryKey : "+20",
    );
  }

  UniquePhoneFormFieldStates copyWith({
    bool? isValidField,
    String? countryCode,
    String? writtenPhoneLength,
    String? finalNumberLength,
    String? countryKey,
  }) {
    return UniquePhoneFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
      countryCode: countryCode ?? this.countryCode,
      writtenPhoneLength: writtenPhoneLength ?? this.writtenPhoneLength,
      finalNumberLength: finalNumberLength ?? this.finalNumberLength,
      countryKey: countryKey ?? this.countryKey,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
    countryCode,
    writtenPhoneLength,
    finalNumberLength,
    countryKey,
  ];
}