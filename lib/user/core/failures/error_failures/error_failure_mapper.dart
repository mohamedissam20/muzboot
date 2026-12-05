import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import '../failure.dart';
import 'isolate_failures.dart';
import 'process_failures.dart';
import 'runtime_failures.dart';

class ErrorFailureMapper {
  static Failure fromDartError(Error error, [StackTrace? stackTrace]) {
    if (error is OutOfMemoryError) {
      return OutOfMemoryFailure(rawError: error, stackTrace: stackTrace);
    }
    if (error is StackOverflowError) {
      return StackOverflowFailure(rawError: error, stackTrace: stackTrace);
    }
    if (error is RangeError) {
      return IndexOutOfBoundsFailure(rawError: error, stackTrace: stackTrace);
    }
    if (error is ArgumentError) {
      return ArgumentErrorFailure(rawError: error, stackTrace: stackTrace);
    }
    if (error is StateError) {
      return InvalidStateFailure(rawError: error, stackTrace: stackTrace);
    }
    if (error is TypeError) {
      return TypeCastFailure(rawError: error, stackTrace: stackTrace);
    }
    if (error is AssertionError) {
      return AssertionFailure(
        message: error.message?.toString() ?? 'A runtime assertion failed',
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (error is FlutterError) {
      return FlutterFrameworkFailure(
        message: error.message,
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (error is NoSuchMethodError) {
      return MissingMethodFailure(rawError: error, stackTrace: stackTrace);
    }
    if (error is UnimplementedError) {
      return UnimplementedOperationFailure(
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (error is RemoteError) {
      return RemoteExecutionFailure(
        message: error.toString(),
        rawError: error,
        stackTrace: stackTrace ?? error.stackTrace,
      );
    }
    if (error is UnsupportedError) {
      return UnsupportedOperationFailure(
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (error is ConcurrentModificationError) {
      return ConcurrentModificationFailure(
        rawError: error,
        stackTrace: stackTrace,
      );
    }

    return DartErrorFailure(
      message: error.toString(),
      rawError: error,
      stackTrace: stackTrace,
    );
  }

  static Failure fromProcessException(
    ProcessException error, [
    StackTrace? stackTrace,
  ]) {
    final String message = error.message.isEmpty
        ? error.executable
        : '${error.executable}: ${error.message}';
    return ProcessStartFailure(
      message: message,
      rawError: error,
      stackTrace: stackTrace,
    );
  }

  static Failure fromSignalException(
    SignalException error, [
    StackTrace? stackTrace,
  ]) {
    return ProcessSignalFailure(
      message: error.message,
      rawError: error,
      stackTrace: stackTrace,
    );
  }

  static Failure fromIsolateSpawnException(
    IsolateSpawnException error, [
    StackTrace? stackTrace,
  ]) {
    return IsolateSpawnFailure(
      message: error.message,
      rawError: error,
      stackTrace: stackTrace,
    );
  }
}
