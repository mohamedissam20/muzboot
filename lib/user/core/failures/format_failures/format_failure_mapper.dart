import 'dart:io';

import '../failure.dart';
import 'format_failures.dart';

class FormatFailureMapper {
  const FormatFailureMapper._();

  /// Maps FormatException to appropriate format failure
  static Failure fromFormatException(FormatException e, StackTrace? st) {
    final message = e.message.toLowerCase();

    if (message.contains('xml')) {
      return XmlParseFailure(rawError: e, stackTrace: st);
    }
    if (message.contains('csv')) {
      return CsvParseFailure(rawError: e, stackTrace: st);
    }
    if (message.contains('schema')) {
      return SchemaValidationFailure(rawError: e, stackTrace: st);
    }
    if (message.contains('image') || message.contains('decode')) {
      return ImageDecodeFailure(rawError: e, stackTrace: st);
    }
    return JsonParseFailure(rawError: e, stackTrace: st);
  }

  /// Maps FileSystemException to appropriate file failure
  static Failure fromFileSystemException(
      FileSystemException e,
      StackTrace? st,
      ) {
    final msg = e.message.toLowerCase();

    if (msg.contains('no such file')) {
      return FileNotFoundFailure(rawError: e, stackTrace: st);
    }
    if (msg.contains('permission')) {
      return FilePermissionDeniedFailure(rawError: e, stackTrace: st);
    }
    if (msg.contains('disk full')) {
      return DiskFullFailure(rawError: e, stackTrace: st);
    }
    if (msg.contains('directory')) {
      return DirectoryNotFoundFailure(rawError: e, stackTrace: st);
    }
    if (msg.contains('locked')) {
      return FileLockFailure(rawError: e, stackTrace: st);
    }
    if (msg.contains('write')) {
      return FileWriteFailure(rawError: e, stackTrace: st);
    }
    if (msg.contains('read')) {
      return FileReadFailure(rawError: e, stackTrace: st);
    }
    if (msg.contains('invalid path')) {
      return InvalidPathFailure(rawError: e, stackTrace: st);
    }

    return FileSystemFailure(rawError: e, stackTrace: st);
  }
}
