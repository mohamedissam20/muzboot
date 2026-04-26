import 'package:equatable/equatable.dart';

enum ErrorCategory {
  programming,
  system,
  network,
}

class AppError extends Equatable {
  final String message;
  final String type;
  final int? code;
  final Object? raw;
  final StackTrace? stackTrace;
  final ErrorCategory errorCategory;

  const AppError({
    required this.message,
    required this.type,
    this.code,
    this.raw,
    this.stackTrace,
    required this.errorCategory,
  });

  @override
  List<Object?> get props => [message, type, code, errorCategory];

  @override
  String toString() {
    return
      '''
AppError{
  message: $message,
  type: $type,
  code: $code,
  raw: $raw,
  stackTrace: $stackTrace,
  errorCategory: $errorCategory,
}
''';
  }
}

