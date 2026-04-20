import 'package:equatable/equatable.dart';

class AppError extends Equatable {
  final String message;
  final String type;
  final int? code;
  final Object? raw;
  final StackTrace? stackTrace;

  const AppError({
    required this.message,
    required this.type,
    this.code,
    this.raw,
    this.stackTrace,
  });

  @override
  List<Object?> get props => [message, type, code];
}

