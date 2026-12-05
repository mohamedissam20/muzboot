import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final String? code;
  final dynamic rawError;
  final StackTrace? stackTrace;

  const Failure({
    required this.message,
    this.code,
    this.rawError,
    this.stackTrace,
  });

  @override
  List<Object?> get props => [message, code, rawError, stackTrace];
}

class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unknown error occurred',
    super.code,
    super.rawError,
    super.stackTrace,
  });
}
