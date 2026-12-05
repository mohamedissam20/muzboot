import '../failure.dart';
import 'format_failures.dart';

class FormatFailureMapper {
  static Failure fromFormatException(
    FormatException error, [
    StackTrace? stackTrace,
  ]) {
    return FormatFailure(
      message: error.message,
      rawError: error,
      stackTrace: stackTrace,
    );
  }
}
