import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';

class RememberMePersistenceEntity extends Equatable {
  final bool refreshTokenStored;
  final bool sessionFlagStored;
  final List<Failure> failures;

  RememberMePersistenceEntity({
    required this.refreshTokenStored,
    required this.sessionFlagStored,
    required List<Failure> failures,
  }) : failures = List<Failure>.unmodifiable(failures);

  bool get automaticLoginEnabled => refreshTokenStored && sessionFlagStored;

  @override
  List<Object?> get props => [refreshTokenStored, sessionFlagStored, failures];
}
