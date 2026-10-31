import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:shopping/user/core/failures/failure.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Argument / Input Failures
// ─────────────────────────────────────────────────────────────────────────────

/// A function or method was called with an invalid argument value.
class ArgumentErrorFailure extends Failure {
  const ArgumentErrorFailure({
    super.message = 'Invalid argument provided',
    required super.rawError,
    required super.stackTrace,
  });
}

/// An operation exceeded the maximum call stack size, typically due to infinite recursion.
class StackOverflowFailure extends Failure {
  const StackOverflowFailure({
    super.message = 'Stack overflow occurred',
    required super.rawError,
    required super.stackTrace,
  });
}

/// An unsupported operation was attempted, such as calling a method that is not implemented.
class UnsupportedOperationFailure extends Failure {
  const UnsupportedOperationFailure({
    super.message = 'Unsupported operation attempted',
    required super.rawError,
    required super.stackTrace,
  });
}

/// A required argument was null when it was not allowed to be.
/// [errorCategory] is required because nullability context varies by call-site.
class NullArgumentFailure extends Failure {
  const NullArgumentFailure({
    super.message = 'A required argument was null',
    required super.rawError,
    required super.stackTrace,
  });
}

/// An index was out of bounds for a list or iterable.
class IndexOutOfBoundsFailure extends Failure {
  const IndexOutOfBoundsFailure({
    super.message = 'Index out of bounds',
    required super.rawError,
    required super.stackTrace,
  });
}

/// A type cast failed at runtime.
class TypeCastFailure extends Failure {
  const TypeCastFailure({
    super.message = 'Type cast failed at runtime',
    required super.rawError,
    required super.stackTrace,
  });
}

/// A state is invalid for the requested operation.
class InvalidStateFailure extends Failure {
  const InvalidStateFailure({
    super.message = 'Invalid state for the requested operation',
    required super.rawError,
    required super.stackTrace,
  });
}

/// A concurrent modification was detected during iteration.
class ConcurrentModificationFailure extends Failure {
  const ConcurrentModificationFailure({
    super.message = 'Concurrent modification detected',
    required super.rawError,
    required super.stackTrace,
  });
}

/// The application ran out of memory.
class OutOfMemoryFailure extends Failure {
  const OutOfMemoryFailure({
    super.message =
        'Not enough memory — please close other apps and try again.',
    required super.rawError,
    required super.stackTrace,
  });
}

abstract class ExceptionFailure extends Failure {
  const ExceptionFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class UnhandledExceptionFailure extends ExceptionFailure {
  const UnhandledExceptionFailure({
    super.message = 'An unclassified exception occurred',
    required super.rawError,
    required super.stackTrace,
  });
}

class ThrownObjectFailure extends Failure {
  const ThrownObjectFailure({
    super.message = 'A non-exception object was thrown',
    required super.rawError,
    required super.stackTrace,
  });
}

class IoFailure extends ExceptionFailure {
  const IoFailure({
    super.message = 'An input/output operation failed',
    required super.rawError,
    required super.stackTrace,
  });
}

abstract class RuntimeFailure extends Failure {
  const RuntimeFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class AssertionFailure extends RuntimeFailure {
  const AssertionFailure({
    super.message = 'A runtime assertion failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class FlutterFrameworkFailure extends RuntimeFailure {
  const FlutterFrameworkFailure({
    super.message = 'A Flutter framework operation failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class DartErrorFailure extends RuntimeFailure {
  const DartErrorFailure({
    super.message = 'An unclassified Dart error occurred',
    required super.rawError,
    required super.stackTrace,
  });
}

class MissingMethodFailure extends RuntimeFailure {
  const MissingMethodFailure({
    super.message = 'A requested method or member does not exist',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnimplementedOperationFailure extends RuntimeFailure {
  const UnimplementedOperationFailure({
    super.message = 'This operation is not implemented',
    required super.rawError,
    required super.stackTrace,
  });
}

abstract class ProcessFailure extends Failure {
  const ProcessFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class ProcessStartFailure extends ProcessFailure {
  const ProcessStartFailure({
    super.message = 'The operating system could not start the process',
    required super.rawError,
    required super.stackTrace,
  });
}

class ProcessSignalFailure extends ProcessFailure {
  const ProcessSignalFailure({
    super.message = 'The process signal operation failed',
    required super.rawError,
    required super.stackTrace,
  });
}

abstract class IsolateFailure extends Failure {
  const IsolateFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class IsolateSpawnFailure extends IsolateFailure {
  const IsolateSpawnFailure({
    super.message = 'A background isolate could not be started',
    required super.rawError,
    required super.stackTrace,
  });
}

class RemoteExecutionFailure extends IsolateFailure {
  const RemoteExecutionFailure({
    super.message = 'An error occurred in a background isolate',
    required super.rawError,
    required super.stackTrace,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Error Failure Mapper
// ─────────────────────────────────────────────────────────────────────────────

class ErrorFailureMapper {
  const ErrorFailureMapper._();

  /// Maps any Dart [Error] subtype to the appropriate [Failure] failure.
  static Failure fromDartError(Error e, [StackTrace? st]) {
    if (e is OutOfMemoryError) {
      return OutOfMemoryFailure(rawError: e, stackTrace: st);
    }
    if (e is StackOverflowError) {
      return StackOverflowFailure(rawError: e, stackTrace: st);
    }
    if (e is RangeError) {
      return IndexOutOfBoundsFailure(rawError: e, stackTrace: st);
    }
    if (e is ArgumentError) {
      return ArgumentErrorFailure(rawError: e, stackTrace: st);
    }
    if (e is StateError) {
      return InvalidStateFailure(rawError: e, stackTrace: st);
    }
    if (e is TypeError) {
      return TypeCastFailure(rawError: e, stackTrace: st);
    }
    if (e is AssertionError) {
      return AssertionFailure(
        message: e.message?.toString() ?? 'A runtime assertion failed',
        rawError: e,
        stackTrace: st,
      );
    }
    if (e is FlutterError) {
      return FlutterFrameworkFailure(
        message: e.message,
        rawError: e,
        stackTrace: st,
      );
    }
    if (e is NoSuchMethodError) {
      return MissingMethodFailure(rawError: e, stackTrace: st);
    }
    if (e is UnimplementedError) {
      return UnimplementedOperationFailure(rawError: e, stackTrace: st);
    }
    if (e is RemoteError) {
      return RemoteExecutionFailure(
        message: e.toString(),
        rawError: e,
        stackTrace: st ?? e.stackTrace,
      );
    }
    if (e is UnsupportedError) {
      return UnsupportedOperationFailure(rawError: e, stackTrace: st);
    }
    if (e is ConcurrentModificationError) {
      return ConcurrentModificationFailure(rawError: e, stackTrace: st);
    }
    return DartErrorFailure(message: e.toString(), rawError: e, stackTrace: st);
  }

  static Failure fromProcessException(ProcessException e, [StackTrace? st]) {
    final detail = e.message.isEmpty
        ? e.executable
        : '${e.executable}: ${e.message}';
    return ProcessStartFailure(message: detail, rawError: e, stackTrace: st);
  }

  static Failure fromSignalException(SignalException e, [StackTrace? st]) {
    return ProcessSignalFailure(
      message: e.message,
      rawError: e,
      stackTrace: st,
    );
  }

  static Failure fromIsolateSpawnException(
    IsolateSpawnException e, [
    StackTrace? st,
  ]) {
    return IsolateSpawnFailure(message: e.message, rawError: e, stackTrace: st);
  }
}
