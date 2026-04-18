import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// File System Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all file-system related failures.
class FileSystemFailure extends Failure {
  const FileSystemFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// The requested file does not exist.
class FileNotFoundFailure extends FileSystemFailure {
  const FileNotFoundFailure([super.message = 'File not found'])
    : super(code: 'FILE_NOT_FOUND');
}

/// Permission was denied when accessing a file or directory.
class FilePermissionDeniedFailure extends FileSystemFailure {
  const FilePermissionDeniedFailure([super.message = 'File access denied'])
    : super(code: 'FILE_PERMISSION_DENIED');
}

/// The device does not have enough disk space to complete the operation.
class DiskFullFailure extends FileSystemFailure {
  const DiskFullFailure([super.message = 'Not enough disk space'])
    : super(code: 'DISK_FULL');
}

/// The required directory does not exist.
class DirectoryNotFoundFailure extends FileSystemFailure {
  const DirectoryNotFoundFailure([super.message = 'Directory not found'])
    : super(code: 'DIRECTORY_NOT_FOUND');
}

/// The file is currently being used by another process (locked).
class FileLockFailure extends FileSystemFailure {
  const FileLockFailure([super.message = 'File is locked by another process'])
    : super(code: 'FILE_LOCKED');
}

/// The file could not be written (e.g. disk error or permissions).
class FileWriteFailure extends FileSystemFailure {
  const FileWriteFailure([super.message = 'Failed to write file'])
    : super(code: 'FILE_WRITE');
}

/// The file could not be read (e.g. corrupted or permissions).
class FileReadFailure extends FileSystemFailure {
  const FileReadFailure([super.message = 'Failed to read file'])
    : super(code: 'FILE_READ');
}

/// The file path is invalid or malformed.
class InvalidPathFailure extends FileSystemFailure {
  const InvalidPathFailure([super.message = 'Invalid file path'])
    : super(code: 'INVALID_PATH');
}

// ─────────────────────────────────────────────────────────────────────────────
// Format / Serialization Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all data-format and serialization failures.
class FormatFailure extends Failure {
  const FormatFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// Failed to parse a JSON string.
class JsonParseFailure extends FormatFailure {
  const JsonParseFailure([super.message = 'Failed to parse JSON'])
    : super(code: 'JSON_PARSE');
}

/// Failed to parse an XML document.
class XmlParseFailure extends FormatFailure {
  const XmlParseFailure([super.message = 'Failed to parse XML'])
    : super(code: 'XML_PARSE');
}

/// Failed to parse a CSV file.
class CsvParseFailure extends FormatFailure {
  const CsvParseFailure([super.message = 'Failed to parse CSV'])
    : super(code: 'CSV_PARSE');
}

/// Failed to decode an image from bytes.
class ImageDecodeFailure extends FormatFailure {
  const ImageDecodeFailure([super.message = 'Failed to decode image'])
    : super(code: 'IMAGE_DECODE');
}

/// The data does not conform to the expected schema or model structure.
class SchemaValidationFailure extends FormatFailure {
  const SchemaValidationFailure([super.message = 'Data schema mismatch'])
    : super(code: 'SCHEMA_MISMATCH');
}

/// The data encoding is not supported (e.g. unknown charset).
class UnsupportedEncodingFailure extends FormatFailure {
  const UnsupportedEncodingFailure([
    super.message = 'Unsupported data encoding',
  ]) : super(code: 'UNSUPPORTED_ENCODING');
}
