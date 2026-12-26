import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/network_failures/bad_response/from_bad_response.dart';
import 'package:shopping/user/core/failures/session_failures.dart';

class TerminalSessionFailureClassifier {
  static const Set<String> requestTerminalCodes = <String>{
    'account_banned',
    'account_deleted',
    'account_disabled',
    'account_suspended',
    'auth_user_banned',
    'auth_user_deleted',
    'auth_user_disabled',
    'authenticated_user_banned',
    'authenticated_user_deleted',
    'authenticated_user_disabled',
    'session_revoked',
  };

  static const Map<String, String> terminalMessages = <String, String>{
    'account_banned': 'This account has been banned.',
    'account_deleted':
        'This account was deleted. Please sign in with another account.',
    'account_disabled': 'This account has been disabled.',
    'account_suspended': 'This account has been suspended.',
    'auth_user_banned': 'This account has been banned.',
    'auth_user_deleted':
        'This account was deleted. Please sign in with another account.',
    'auth_user_disabled': 'This account has been disabled.',
    'authenticated_user_banned': 'This account has been banned.',
    'authenticated_user_deleted': 'This account has been deleted.',
    'authenticated_user_disabled': 'This account has been disabled.',
    'refresh_token_already_used':
        'The current session is no longer valid. Please sign in again.',
    'refresh_token_invalid':
        'The current session is no longer valid. Please sign in again.',
    'refresh_token_not_found':
        'The current session is no longer valid. Please sign in again.',
    'session_not_found':
        'The current session is no longer valid. Please sign in again.',
    'session_revoked': 'The current session was revoked. Please sign in again.',
    'user_banned': 'This account has been banned.',
    'user_deleted':
        'This account was deleted. Please sign in with another account.',
    'user_disabled': 'This account has been disabled.',
  };

  static AccountAccessTerminatedFailure? fromDioException(
    DioException dioException,
  ) {
    final Object? responseData = dioException.response?.data;
    final String? responseCode = FromBadResponse.codeFromData(responseData);
    if (responseCode == null) return null;

    final String normalizedCode = responseCode
        .trim()
        .toLowerCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');
    if (!requestTerminalCodes.contains(normalizedCode)) return null;

    return fromResponseData(
      responseData: responseData,
      rawError: dioException,
      stackTrace: StackTrace.current,
      responseCode: responseCode,
    );
  }

  static AccountAccessTerminatedFailure? fromResponseData({
    required Object? responseData,
    required Object rawError,
    required StackTrace stackTrace,
    String? responseCode,
  }) {
    final String? resolvedResponseCode =
        responseCode ?? FromBadResponse.codeFromData(responseData);
    if (resolvedResponseCode == null) return null;

    final String normalizedCode = resolvedResponseCode
        .trim()
        .toLowerCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');
    final String? fallbackMessage = terminalMessages[normalizedCode];
    if (fallbackMessage == null) return null;

    return AccountAccessTerminatedFailure(
      message: fallbackMessage,
      code: resolvedResponseCode,
      rawError: rawError,
      stackTrace: stackTrace,
    );
  }
}
