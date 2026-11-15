import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';

class InvalidSessionCleanupResultEntity extends Equatable {
  final bool shouldGoToLogin;
  final Failure? cleanupFailure;

  const InvalidSessionCleanupResultEntity({
    required this.shouldGoToLogin,
    this.cleanupFailure,
  });

  @override
  List<Object?> get props => [shouldGoToLogin, cleanupFailure];
}
