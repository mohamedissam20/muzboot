import 'package:shopping/user/core/error/app_error.dart';

class FileSystemFailure extends AppError {
  const FileSystemFailure({
    super.message = 'File system error',
    super.type = 'FILE_SYSTEM_ERROR',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class FileNotFoundFailure extends FileSystemFailure {
  const FileNotFoundFailure({
    super.message = 'File not found',
    super.type = 'FILE_NOT_FOUND',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class FilePermissionDeniedFailure extends FileSystemFailure {
  const FilePermissionDeniedFailure({
    super.message = 'Permission denied for file access',
    super.type = 'FILE_PERMISSION_DENIED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class DiskFullFailure extends FileSystemFailure {
  const DiskFullFailure({
    super.message = 'Disk is full',
    super.type = 'DISK_FULL',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class DirectoryNotFoundFailure extends FileSystemFailure {
  const DirectoryNotFoundFailure({
    super.message = 'Directory not found',
    super.type = 'DIRECTORY_NOT_FOUND',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class FileLockFailure extends FileSystemFailure {
  const FileLockFailure({
    super.message = 'File is locked by another process',
    super.type = 'FILE_LOCKED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class FileWriteFailure extends FileSystemFailure {
  const FileWriteFailure({
    super.message = 'Failed to write file',
    super.type = 'FILE_WRITE',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class FileReadFailure extends FileSystemFailure {
  const FileReadFailure({
    super.message = 'Failed to read file',
    super.type = 'FILE_READ',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class InvalidPathFailure extends FileSystemFailure {
  const InvalidPathFailure({
    super.message = 'Invalid file path',
    super.type = 'INVALID_PATH',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

// ──── Format / Serialization Failures ─────────────────────────────────────────────────────────────────────────

class FormatFailure extends AppError {
  const FormatFailure({
    required super.message,
    required super.type,
    required super.raw,
    required super.stackTrace,
    required super.errorCategory,
  });
}

class JsonParseFailure extends FormatFailure {
  const JsonParseFailure({
    super.message = 'Failed to parse JSON',
    super.type = 'JSON_PARSE',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class XmlParseFailure extends FormatFailure {
  const XmlParseFailure({
    super.message = 'Failed to parse XML',
    super.type = 'XML_PARSE',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class CsvParseFailure extends FormatFailure {
  const CsvParseFailure({
    super.message = 'Failed to parse CSV',
    super.type = 'CSV_PARSE',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class ImageDecodeFailure extends FormatFailure {
  const ImageDecodeFailure({
    super.message = 'Failed to decode image',
    super.type = 'IMAGE_DECODE',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class SchemaValidationFailure extends FormatFailure {
  const SchemaValidationFailure({
    super.message = 'Data does not conform to expected schema',
    super.type = 'SCHEMA_VALIDATION',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class UnsupportedEncodingFailure extends FormatFailure {
  const UnsupportedEncodingFailure({
    super.message = 'Unsupported data encoding',
    super.type = 'UNSUPPORTED_ENCODING',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}
