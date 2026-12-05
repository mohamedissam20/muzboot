import '../../failure.dart';
import '../../resource_failures/resource_failures.dart';
import 'from_client_http_status.dart';
import 'from_server_http_status.dart';
import 'http_status_failure.dart';

class FromHttpStatus {
  static Failure fromStatusCode({
    required int statusCode,
    required Object rawError,
    StackTrace? stackTrace,
    String? message,
    String? responseCode,
  }) {
    final String failureCode = responseCode ?? statusCode.toString();

    if (statusCode == 404) {
      return NotFoundFailure(
        message: message ?? 'The requested resource was not found',
        code: failureCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    final Failure? clientFailure = FromClientHttpStatus.fromStatusCode(
      statusCode: statusCode,
      rawError: rawError,
      stackTrace: stackTrace,
      message: message,
      responseCode: failureCode,
    );
    if (clientFailure != null) return clientFailure;

    final Failure? serverFailure = FromServerHttpStatus.fromStatusCode(
      statusCode: statusCode,
      rawError: rawError,
      stackTrace: stackTrace,
      message: message,
      responseCode: failureCode,
    );
    if (serverFailure != null) return serverFailure;

    return UnexpectedHttpStatusFailure(
      message: message ?? 'The request failed with HTTP status $statusCode',
      code: failureCode,
      rawError: rawError,
      stackTrace: stackTrace,
    );
  }
}
