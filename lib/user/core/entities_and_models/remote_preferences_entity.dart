import 'package:equatable/equatable.dart';

class RemotePreferencesEntity extends Equatable {
  /// The wire key keeps its historical name. `true` means Basic Info was
  /// completed; this required step has no skip action.
  final bool basicInfoSkipped;

  /// The wire key keeps its historical name. `true` means the location step
  /// was resolved by saving a place or choosing Skip.
  final bool atLeastOneLocationSkipped;

  const RemotePreferencesEntity({
    this.basicInfoSkipped = false,
    this.atLeastOneLocationSkipped = false,
  });

  RemotePreferencesEntity copyWith({
    bool? basicInfoSkipped,
    bool? atLeastOneLocationSkipped,
  }) {
    return RemotePreferencesEntity(
      basicInfoSkipped: basicInfoSkipped ?? this.basicInfoSkipped,
      atLeastOneLocationSkipped:
          atLeastOneLocationSkipped ?? this.atLeastOneLocationSkipped,
    );
  }

  @override
  List<Object?> get props => [basicInfoSkipped, atLeastOneLocationSkipped];
}
