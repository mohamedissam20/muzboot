import 'package:equatable/equatable.dart';

/// Base class for all application failures.
///
/// Every failure carries:
/// - [message]   → human-readable description (used in UI / logs).
/// - [code]      → optional machine-readable code (e.g. "EMAIL_EXISTS").
/// - [originalException] → the raw exception/error that caused this failure,
///                         preserved for debugging and logging purposes.
/// - [stackTrace] → optional stack trace for the original exception.
abstract class Failure extends Equatable {
  final String message;
  final String? code;
  final Object? originalException;
  final StackTrace? stackTrace;

  const Failure(
    this.message, {
    this.code,
    this.originalException,
    this.stackTrace,
  });

  /// Override this in sub-classes to provide a user-friendly display message
  /// that differs from the raw [message] (e.g. localised text).
  String get displayMessage => message;

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() =>
      '$runtimeType(message: "$message"${code != null ? ', code: "$code"' : ''})';
}

/// Base for all network-related failures.
class NetworkFailure extends Failure {
  const NetworkFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}
