import 'package:equatable/equatable.dart';

class LocationFormFieldStates extends Equatable {
  final bool isValidField;
  final int shakeRevision;

  const LocationFormFieldStates({
    required this.isValidField,
    this.shakeRevision = 0,
  });

  factory LocationFormFieldStates.initial() {
    return LocationFormFieldStates(isValidField: true, shakeRevision: 0);
  }

  LocationFormFieldStates copyWith({bool? isValidField, int? shakeRevision}) {
    return LocationFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
      shakeRevision: shakeRevision ?? this.shakeRevision,
    );
  }

  @override
  List<Object?> get props => [isValidField, shakeRevision];
}
