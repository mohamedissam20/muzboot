import 'package:equatable/equatable.dart';

class LocationFormFieldStates extends Equatable {

  final bool isValidField;

  const LocationFormFieldStates({required this.isValidField,});

  factory LocationFormFieldStates.initial() {
    return LocationFormFieldStates(
      isValidField: true,
    );
  }

  LocationFormFieldStates copyWith({
    bool? isValidField,
  }) {
    return LocationFormFieldStates(
      isValidField: isValidField ?? this.isValidField,
    );
  }

  @override
  List<Object?> get props => [
    isValidField,
  ];
}