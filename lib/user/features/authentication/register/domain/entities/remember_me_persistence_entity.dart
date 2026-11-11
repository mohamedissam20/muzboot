import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';

class RememberMePersistenceEntity extends Equatable {
  final bool refreshTokenStored;
  final bool refreshTokenRemoved;
  final bool sessionFlagStored;
  final bool sessionFlagCleared;
  final List<Failure> failures;

  RememberMePersistenceEntity({
    required this.refreshTokenStored,
    this.refreshTokenRemoved = false,
    required this.sessionFlagStored,
    this.sessionFlagCleared = false,
    required List<Failure> failures,
  }) : failures = List<Failure>.unmodifiable(failures);

  bool get automaticLoginEnabled => refreshTokenStored && sessionFlagStored;
  bool get savedSessionCleared => refreshTokenRemoved && sessionFlagCleared;

  @override
  List<Object?> get props => [
    refreshTokenStored,
    refreshTokenRemoved,
    sessionFlagStored,
    sessionFlagCleared,
    failures,
  ];
}
