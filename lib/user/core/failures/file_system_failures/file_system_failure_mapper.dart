import 'dart:io';

import '../failure.dart';
import 'file_system_failures.dart';

class FileSystemFailureMapper {
  static Failure fromFileSystemException(
    FileSystemException error, [
    StackTrace? stackTrace,
  ]) {
    final String message = error.message.toLowerCase();

    if (message.contains('no such file') ||
        message.contains('file not found')) {
      return FileNotFoundFailure(rawError: error, stackTrace: stackTrace);
    }
    if (message.contains('permission')) {
      return FilePermissionDeniedFailure(
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (message.contains('no space') || message.contains('disk full')) {
      return DiskFullFailure(rawError: error, stackTrace: stackTrace);
    }
    if (message.contains('directory') && message.contains('not found')) {
      return DirectoryNotFoundFailure(rawError: error, stackTrace: stackTrace);
    }
    if (message.contains('locked')) {
      return FileLockFailure(rawError: error, stackTrace: stackTrace);
    }
    if (message.contains('write')) {
      return FileWriteFailure(rawError: error, stackTrace: stackTrace);
    }
    if (message.contains('read')) {
      return FileReadFailure(rawError: error, stackTrace: stackTrace);
    }
    if (message.contains('invalid path')) {
      return InvalidPathFailure(rawError: error, stackTrace: stackTrace);
    }

    return FileSystemFailure(
      message: error.message.isEmpty
          ? 'File system operation failed'
          : error.message,
      rawError: error,
      stackTrace: stackTrace,
    );
  }
}
