import 'package:equatable/equatable.dart';

class RemotePreferencesEntity extends Equatable {
  final bool basicInfoSkipped;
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
