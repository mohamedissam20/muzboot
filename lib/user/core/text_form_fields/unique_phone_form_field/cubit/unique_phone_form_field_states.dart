import 'package:equatable/equatable.dart';

class UniquePhoneFormFieldStates extends Equatable {
  final bool isValidField;
  final String countryCode;
  final String writtenPhoneLength;
  final String finalNumberLength;
  final String countryKey;
  final int shakeRevision;

  const UniquePhoneFormFieldStates({
    required this.isValidField,
    required this.countryCode,
    required this.writtenPhoneLength,
    required this.finalNumberLength,
    required this.countryKey,
    this.shakeRevision = 0,
  });

  factory UniquePhoneFormFieldStates.initial() {
    return UniquePhoneFormFieldStates(
      isValidField: true,
      countryCode: "EG",
      writtenPhoneLength: "0",
      finalNumberLength: "10 - 11",
      countryKey: "+20",
      shakeRevision: 0,
    );
  }

  UniquePhoneFormFieldStates copyWith({
    bool? isValidField,
    String? countryCode,
    String? writtenPhoneLength,
    String? finalNumberLength,
    String? countryKey,
    int? shakeRevision,
  }) {
    return UniquePhoneFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
      countryCode: countryCode ?? this.countryCode,
      writtenPhoneLength: writtenPhoneLength ?? this.writtenPhoneLength,
      finalNumberLength: finalNumberLength ?? this.finalNumberLength,
      countryKey: countryKey ?? this.countryKey,
      shakeRevision: shakeRevision ?? this.shakeRevision,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
    countryCode,
    writtenPhoneLength,
    finalNumberLength,
    countryKey,
    shakeRevision,
  ];
}
