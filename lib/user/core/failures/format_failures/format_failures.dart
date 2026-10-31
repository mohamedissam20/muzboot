import '../failure.dart';

class FileSystemFailure extends Failure {
  const FileSystemFailure({
    super.message = 'File system error',
    required super.rawError,
    required super.stackTrace,
  });
}

class FileNotFoundFailure extends FileSystemFailure {
  const FileNotFoundFailure({
    super.message = 'File not found',
    required super.rawError,
    required super.stackTrace,
  });
}

class FilePermissionDeniedFailure extends FileSystemFailure {
  const FilePermissionDeniedFailure({
    super.message = 'Permission denied for file access',
    required super.rawError,
    required super.stackTrace,
  });
}

class DiskFullFailure extends FileSystemFailure {
  const DiskFullFailure({
    super.message = 'Disk is full',
    required super.rawError,
    required super.stackTrace,
  });
}

class DirectoryNotFoundFailure extends FileSystemFailure {
  const DirectoryNotFoundFailure({
    super.message = 'Directory not found',
    required super.rawError,
    required super.stackTrace,
  });
}

class FileLockFailure extends FileSystemFailure {
  const FileLockFailure({
    super.message = 'File is locked by another process',
    required super.rawError,
    required super.stackTrace,
  });
}

class FileWriteFailure extends FileSystemFailure {
  const FileWriteFailure({
    super.message = 'Failed to write file',
    required super.rawError,
    required super.stackTrace,
  });
}

class FileReadFailure extends FileSystemFailure {
  const FileReadFailure({
    super.message = 'Failed to read file',
    required super.rawError,
    required super.stackTrace,
  });
}

class InvalidPathFailure extends FileSystemFailure {
  const InvalidPathFailure({
    super.message = 'Invalid file path',
    required super.rawError,
    required super.stackTrace,
  });
}

// ──── Format / Serialization Failures ─────────────────────────────────────────────────────────────────────────

class FormatFailure extends Failure {
  const FormatFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class JsonParseFailure extends FormatFailure {
  const JsonParseFailure({
    super.message = 'Failed to parse JSON',
    required super.rawError,
    required super.stackTrace,
  });
}

class XmlParseFailure extends FormatFailure {
  const XmlParseFailure({
    super.message = 'Failed to parse XML',
    required super.rawError,
    required super.stackTrace,
  });
}

class CsvParseFailure extends FormatFailure {
  const CsvParseFailure({
    super.message = 'Failed to parse CSV',
    required super.rawError,
    required super.stackTrace,
  });
}

class ImageDecodeFailure extends FormatFailure {
  const ImageDecodeFailure({
    super.message = 'Failed to decode image',
    required super.rawError,
    required super.stackTrace,
  });
}

class SchemaValidationFailure extends FormatFailure {
  const SchemaValidationFailure({
    super.message = 'Data does not conform to expected schema',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnsupportedEncodingFailure extends FormatFailure {
  const UnsupportedEncodingFailure({
    super.message = 'Unsupported data encoding',
    required super.rawError,
    required super.stackTrace,
  });
}

class TextDecodingFailure extends FormatFailure {
  const TextDecodingFailure({
    super.message = 'Failed to decode text data',
    required super.rawError,
    required super.stackTrace,
  });
}
