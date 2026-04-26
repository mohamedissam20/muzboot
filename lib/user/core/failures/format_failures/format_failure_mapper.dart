import 'dart:io';

import 'package:shopping/user/core/error/app_error.dart';
import 'format_failures.dart';

class FormatFailureMapper {
  const FormatFailureMapper._();

  /// Maps FormatException to appropriate format failure
  static AppError fromFormatException(FormatException e, StackTrace? st) {
    final message = e.message.toLowerCase();

    if (message.contains('xml')) {
      return XmlParseFailure(raw: e, stackTrace: st);
    }
    if (message.contains('csv')) {
      return CsvParseFailure(raw: e, stackTrace: st);
    }
    if (message.contains('schema')) {
      return SchemaValidationFailure(raw: e, stackTrace: st);
    }
    if (message.contains('image') || message.contains('decode')) {
      return ImageDecodeFailure(raw: e, stackTrace: st);
    }
    return JsonParseFailure(raw: e, stackTrace: st);
  }

  /// Maps FileSystemException to appropriate file failure
  static AppError fromFileSystemException(
    FileSystemException e,
    StackTrace? st,
  ) {
    final msg = e.message.toLowerCase();

    if (msg.contains('no such file')) {
      return FileNotFoundFailure(raw: e, stackTrace: st);
    }
    if (msg.contains('permission')) {
      return FilePermissionDeniedFailure(raw: e, stackTrace: st);
    }
    if (msg.contains('disk full')) {
      return DiskFullFailure(raw: e, stackTrace: st);
    }
    if (msg.contains('directory')) {
      return DirectoryNotFoundFailure(raw: e, stackTrace: st);
    }
    if (msg.contains('locked')) {
      return FileLockFailure(raw: e, stackTrace: st);
    }
    if (msg.contains('write')) {
      return FileWriteFailure(raw: e, stackTrace: st);
    }
    if (msg.contains('read')) {
      return FileReadFailure(raw: e, stackTrace: st);
    }
    if (msg.contains('invalid path')) {
      return InvalidPathFailure(raw: e, stackTrace: st);
    }

    return FileSystemFailure(raw: e, stackTrace: st);
  }
}
