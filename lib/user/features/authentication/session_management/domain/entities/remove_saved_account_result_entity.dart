import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';

class RemoveSavedAccountResultEntity extends Equatable {
  final bool savedAccountRemoved;
  final Failure? savedAccountRemovalFailure;
  final Failure? sessionCleanupFailure;

  const RemoveSavedAccountResultEntity({
    required this.savedAccountRemoved,
    this.savedAccountRemovalFailure,
    this.sessionCleanupFailure,
  });

  @override
  List<Object?> get props => [
    savedAccountRemoved,
    savedAccountRemovalFailure,
    sessionCleanupFailure,
  ];
}
