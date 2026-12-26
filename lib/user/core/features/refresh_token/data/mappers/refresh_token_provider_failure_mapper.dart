import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/session_failures.dart';
import 'package:shopping/user/core/failures/network_failures/bad_response/from_bad_response.dart';
import 'package:shopping/user/core/features/refresh_token/domain/failures/refresh_token_failures.dart';
import 'package:shopping/user/core/services/remote/dio/terminal_session_failure_classifier.dart';

class RefreshTokenProviderFailureMapper {
  static Failure fromFailure(Failure failure) {
    final Object? rawError = failure.rawError;
    final DioException? dioException = rawError is DioException ? rawError : null;
    final Object? responseData = dioException?.response?.data;
    final String? responseCode = responseData is Map ? FromBadResponse.nonEmptyString(responseData['error_code'] ?? responseData['errorCode']) ?? FromBadResponse.codeFromData(responseData) : failure.code;
    final String? responseMessage = responseData is Map ? FromBadResponse.nonEmptyString(responseData['msg'] ?? responseData['message']) ?? FromBadResponse.messageFromData(responseData) : FromBadResponse.messageFromData(responseData);
    final String normalizedCode = responseCode?.trim().toLowerCase().replaceAll('-', '_').replaceAll(' ', '_') ?? '';
    if (normalizedCode == 'user_not_found') {
      return AccountAccessTerminatedFailure(message: 'This account was deleted. Please sign in with another account.', code: responseCode, rawError: rawError ?? failure, stackTrace: failure.stackTrace ?? StackTrace.current);
    }

    final AccountAccessTerminatedFailure? accountAccessFailure = TerminalSessionFailureClassifier.fromResponseData(responseData: responseData, responseCode: responseCode, rawError: rawError ?? failure, stackTrace: failure.stackTrace ?? StackTrace.current);
    if (accountAccessFailure != null) return accountAccessFailure;

    const Set<String> terminalCodes = <String>{
      'refresh_token_invalid',
      'invalid_refresh_token',
      'refresh_token_not_found',
      'refresh_token_already_used',
      'invalid_grant',
      'session_not_found',
      'session_revoked',
      'session_expired',
      'account_banned',
      'account_deleted',
      'account_suspended',
      'auth_user_banned',
      'auth_user_deleted',
      'auth_user_disabled',
      'user_disabled',
      'account_disabled',
      'user_banned',
      'user_deleted',
      'user_not_found',
    };

    if (!terminalCodes.contains(normalizedCode)) {
      return failure;
    }

    return RefreshTokenInvalidFailure(message: responseMessage ?? 'Your saved session is no longer valid. Please sign in again.', code: responseCode, rawError: rawError ?? failure, stackTrace: failure.stackTrace ?? StackTrace.current);
  }
}
