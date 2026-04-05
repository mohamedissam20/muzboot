import 'package:equatable/equatable.dart';

class PhoneFormFieldStates extends Equatable {

  final bool isValidField;
  final String countryCode;
  final String writtenPhoneLength;
  final String finalNumberLength;
  final String countryKey;

  const PhoneFormFieldStates({
    required this.isValidField,
    required this.countryCode,
    required this.writtenPhoneLength,
    required this.finalNumberLength,
    required this.countryKey,
  });

  factory PhoneFormFieldStates.initial() {
    return PhoneFormFieldStates(
      isValidField: true,
      countryCode : "EG",
      writtenPhoneLength : "0",
      finalNumberLength : "11",
      countryKey : "+20",
    );
  }

  PhoneFormFieldStates copyWith({
    bool? isValidField,
    String? countryCode,
    String? writtenPhoneLength,
    String? finalNumberLength,
    String? countryKey,
  }) {
    return PhoneFormFieldStates(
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