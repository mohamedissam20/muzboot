import '../failure.dart';

class FileSystemFailure extends Failure {
  const FileSystemFailure({
    super.message = 'File system operation failed',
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
    super.message = 'Device storage is full',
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
