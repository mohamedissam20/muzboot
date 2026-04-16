import 'package:equatable/equatable.dart';
import 'package:shopping/shared/failures/firebase_failures.dart';

import 'connectivity_failures.dart';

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

/// Helper extensions to identify failure types without manual type checking everywhere.
extension FailureX on Failure {
  /// Returns true if this is a network or HTTP-level issue.
  bool get isNetworkError => this is NetworkFailure;

  /// Returns true if this is specifically a transport/connectivity issue (No internet, DNS, etc).
  bool get isConnectionError => this is ConnectivityFailure;

  /// Returns true if this is a data processing error (Null safety, Type mismatch, Json parsing).
  bool get isDataError =>
      this is JsonParseFailure ||
      this is TypeCastFailure ||
      this is FormatFailure;

  /// Returns true if this is a Firebase/Firestore specific error.
  bool get isFirebaseError => this is FirebaseFailure;

  /// Returns true if this is a permission-related error.
  bool get isPermissionError =>
      message.toLowerCase().contains('permission') ||
      code?.toLowerCase().contains('permission') == true;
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

/// Base for formatting-related failures (JSON, XML, etc).
class FormatFailure extends Failure {
  const FormatFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// Specifically for JSON parsing errors.
class JsonParseFailure extends FormatFailure {
  const JsonParseFailure([super.message = 'Error parsing JSON response'])
    : super(code: 'JSON_PARSE_ERROR');
}

/// Specifically for type casting/mismatch errors (e.g. Null Safety).
class TypeCastFailure extends Failure {
  const TypeCastFailure([super.message = 'Type mismatch detected'])
    : super(code: 'TYPE_CAST_ERROR');
}
