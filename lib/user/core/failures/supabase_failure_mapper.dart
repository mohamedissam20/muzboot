import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';

enum SupabaseFailureContext {
  authentication,
  emailSignUp,
  phoneOtpRequest,
  emailPasswordSignIn,
  otpVerification,
  sessionRefresh,
  profile,
}

class SupabaseFailureMapper {
  static final RegExp embeddedErrorCodePattern = RegExp(
    r'AUTH_ERROR_CODE=([A-Z][A-Z0-9_]{2,});\s*(.*)',
    dotAll: true,
  );

  static Failure mapFailure({
    required Failure failure,
    required SupabaseFailureContext context,
  }) {
    final dynamic rawError = failure.rawError;
    if (rawError is! DioException) return failure;

    final Response<dynamic>? response = rawError.response;
    if (response == null) return failure;

    final int? statusCode = response.statusCode;
    final Map<String, dynamic>? errorData = readErrorData(response.data);
    final String serverMessage = readErrorMessage(errorData);
    final RegExpMatch? embeddedError = embeddedErrorCodePattern.firstMatch(
      serverMessage,
    );
    final String embeddedErrorCode =
        embeddedError?.group(1)?.toUpperCase() ?? '';
    final String errorCode = embeddedErrorCode.isNotEmpty
        ? embeddedErrorCode
        : readErrorCode(errorData);
    final String normalizedCode = errorCode.toLowerCase();
    final String toastCode = errorCode.isNotEmpty
        ? errorCode
        : statusCode == null
        ? 'SUPABASE_AUTH_ERROR'
        : 'HTTP_$statusCode';
    final String embeddedMessage = embeddedError?.group(2)?.trim() ?? '';
    final String normalizedServerMessage = normalizeServerMessage(
      embeddedMessage.isNotEmpty ? embeddedMessage : serverMessage,
    );
    final String message = messageForError(
      code: normalizedCode,
      context: context,
      serverMessage: normalizedServerMessage,
      statusCode: statusCode,
    );
    final StackTrace stackTrace = failure.stackTrace ?? StackTrace.current;

    if (statusCode == 429 ||
        normalizedCode.contains('rate_limit') ||
        normalizedCode.contains('too_many')) {
      return TooManyRequestsFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.sessionRefresh &&
        (statusCode == 400 ||
            statusCode == 401 ||
            normalizedCode.contains('refresh_token') ||
            normalizedCode == 'invalid_grant' ||
            normalizedCode == 'session_not_found')) {
      return RefreshTokenInvalidFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.otpVerification &&
        ((normalizedCode.contains('otp') && normalizedCode != 'otp_disabled') ||
            normalizedCode.contains('token_expired') ||
            normalizedCode.contains('invalid_token') ||
            normalizedCode == 'token_already_used' ||
            (errorCode.isEmpty && (statusCode == 400 || statusCode == 401)))) {
      return InvalidOtpFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (normalizedCode == 'email_not_confirmed') {
      return EmailNotVerifiedFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (normalizedCode == 'phone_not_confirmed') {
      return PhoneNotVerifiedFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.emailSignUp &&
        (normalizedCode == 'user_already_exists' ||
            normalizedCode == 'email_exists')) {
      return EmailAlreadyInUseFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.phoneOtpRequest &&
        (normalizedCode == 'user_already_exists' ||
            normalizedCode == 'phone_exists' ||
            normalizedCode == 'phone_already_exists')) {
      return PhoneAlreadyInUseFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.emailPasswordSignIn &&
        (normalizedCode == 'invalid_credentials' ||
            normalizedCode == 'invalid_grant' ||
            (errorCode.isEmpty && (statusCode == 400 || statusCode == 401)))) {
      return InvalidCredentialFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.profile &&
        (statusCode == 401 ||
            normalizedCode == 'bad_jwt' ||
            normalizedCode == 'session_expired')) {
      return SessionExpiredFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (normalizedCode == 'weak_password') {
      return WeakPasswordFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (normalizedCode == 'user_banned' ||
        normalizedCode == 'user_disabled' ||
        normalizedCode == 'account_disabled') {
      return UserDisabledFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (normalizedCode == 'signup_disabled' ||
        normalizedCode == 'email_provider_disabled' ||
        normalizedCode == 'phone_provider_disabled' ||
        normalizedCode == 'provider_disabled' ||
        normalizedCode == 'oauth_provider_not_supported' ||
        normalizedCode == 'otp_disabled') {
      return OperationNotAllowedFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.profile) {
      return ServerFailure(
        message: message,
        code: toastCode,
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    return AuthFailure(
      message: message,
      code: toastCode,
      rawError: rawError,
      stackTrace: stackTrace,
    );
  }

  static Map<String, dynamic>? readErrorData(dynamic responseData) {
    if (responseData is Map<String, dynamic>) return responseData;
    if (responseData is! Map) return null;

    final Map<String, dynamic> errorData = <String, dynamic>{};
    for (final MapEntry<dynamic, dynamic> entry in responseData.entries) {
      if (entry.key is String) {
        errorData[entry.key as String] = entry.value;
      }
    }
    return errorData;
  }

  static String readErrorCode(Map<String, dynamic>? errorData) {
    if (errorData == null) return '';

    final dynamic errorCode = errorData['error_code'];
    if (errorCode is String && errorCode.trim().isNotEmpty) {
      return errorCode.trim();
    }

    final dynamic code = errorData['code'];
    if (code is String && code.trim().isNotEmpty) return code.trim();

    final dynamic error = errorData['error'];
    if (error is String && error.trim().isNotEmpty) return error.trim();
    if (error is Map) {
      final dynamic nestedErrorCode = error['error_code'];
      if (nestedErrorCode is String && nestedErrorCode.trim().isNotEmpty) {
        return nestedErrorCode.trim();
      }
      final dynamic nestedCode = error['code'];
      if (nestedCode is String && nestedCode.trim().isNotEmpty) {
        return nestedCode.trim();
      }
    }

    return '';
  }

  static String readErrorMessage(Map<String, dynamic>? errorData) {
    if (errorData == null) return '';

    final dynamic error = errorData['error'];
    final List<dynamic> messages = <dynamic>[
      errorData['msg'],
      errorData['message'],
      if (error is Map) error['message'],
      if (error is Map) error['msg'],
      if (error is String) error,
    ];

    for (final dynamic message in messages) {
      if (message is String &&
          message.trim().isNotEmpty &&
          embeddedErrorCodePattern.hasMatch(message)) {
        return message.trim();
      }
    }

    for (final dynamic message in messages) {
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }

    return '';
  }

  static String normalizeServerMessage(String value) {
    final String normalizedMessage = value
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (normalizedMessage.length <= 220) return normalizedMessage;
    return '${normalizedMessage.substring(0, 217)}...';
  }

  static String messageForError({
    required String code,
    required SupabaseFailureContext context,
    required String serverMessage,
    required int? statusCode,
  }) {
    switch (code) {
      case 'invalid_credentials':
      case 'invalid_grant':
        if (context == SupabaseFailureContext.emailPasswordSignIn) {
          return 'The email or password is incorrect. Check both and try again.';
        }
        if (context == SupabaseFailureContext.sessionRefresh) {
          return 'Your saved login session is no longer valid. Sign in again.';
        }
        return 'The sign-in credentials were rejected. Sign in again and retry.';
      case 'email_not_confirmed':
        return 'This email is not verified yet. Check your inbox for the confirmation code.';
      case 'phone_not_confirmed':
        return 'This phone number is not verified yet. Request a new SMS code.';
      case 'user_already_exists':
      case 'email_exists':
        return context == SupabaseFailureContext.emailSignUp
            ? 'This email already has an account. Sign in or reset its password.'
            : 'An account already exists for this sign-in information.';
      case 'phone_exists':
      case 'phone_already_exists':
        return 'This phone number already has an account. Continue with phone sign-in.';
      case 'weak_password':
        return 'The password does not meet the server security requirements. Choose a stronger password.';
      case 'email_address_invalid':
        return 'The server rejected this email address. Check its spelling and use a real email address.';
      case 'validation_failed':
      case 'bad_json':
        return 'The server could not read the submitted information. Check the form and try again.';
      case 'email_address_not_authorized':
        return 'The email service is not allowed to send to this address. The app owner must configure an approved email provider.';
      case 'over_email_send_rate_limit':
        return 'Too many emails were requested for this address. Wait before requesting another code.';
      case 'over_sms_send_rate_limit':
        return 'Too many SMS codes were requested for this number. Wait before requesting another code.';
      case 'over_request_rate_limit':
      case 'too_many_requests':
        return 'Too many requests came from this connection. Wait a few minutes and try again.';
      case 'otp_expired':
      case 'invalid_otp':
      case 'token_expired':
      case 'invalid_token':
      case 'token_already_used':
        return 'This verification code is incorrect, expired, or already used. Request a new code.';
      case 'signup_disabled':
      case 'email_provider_disabled':
        return 'Email sign-up is disabled in the server configuration. Contact the app owner.';
      case 'phone_provider_disabled':
        return 'Phone sign-up is disabled in the server configuration. Contact the app owner.';
      case 'otp_disabled':
        return 'One-time-code sign-in is disabled in the server configuration. Contact the app owner.';
      case 'provider_disabled':
      case 'oauth_provider_not_supported':
        return 'This Google or Apple sign-in provider is disabled or unsupported in Supabase Auth.';
      case 'provider_email_needs_verification':
        return 'The social provider did not verify this email. Verify it with the provider and try again.';
      case 'user_banned':
      case 'user_disabled':
      case 'account_disabled':
        return 'This account is disabled by the server. Contact support.';
      case 'user_not_found':
        return 'The server could not find this account. Check the information or create an account.';
      case 'refresh_token_already_used':
      case 'refresh_token_not_found':
      case 'session_not_found':
      case 'session_expired':
      case 'bad_jwt':
        return 'This login session is no longer valid. Sign in again.';
      case 'hook_error':
        return 'The server could not send the verification message. Check the email or SMS delivery service.';
      case 'hook_timeout':
      case 'hook_timeout_after_retry':
        return 'The server timed out while sending the verification message. Wait briefly, then request another code.';
      case 'hook_payload_invalid_content_type':
        return 'The verification delivery hook returned an invalid response type. The app owner must fix the server hook.';
      case 'hook_payload_over_size_limit':
        return 'Supabase rejected the verification hook payload because it exceeded the allowed size.';
      case 'sms_send_failed':
        return 'The SMS provider rejected delivery. Check the SMS provider configuration and account status.';
      case 'email_send_failed':
        return 'The email provider rejected delivery. Check the email provider configuration and template.';
      case 'captcha_failed':
        return 'The server could not verify the CAPTCHA. Refresh the challenge and try again.';
      case 'conflict':
        return 'Another update to this account is in progress. Wait a moment and retry.';
      case 'request_timeout':
        return 'Supabase Auth took too long to process this request. Try again.';
      case 'same_password':
        return 'The new password must be different from the current password.';
      case 'reauthentication_needed':
        return 'Sign in again before changing this account setting.';
      case 'reauthentication_not_valid':
        return 'The reauthentication code is incorrect. Request a new code and try again.';
      case 'bad_oauth_callback':
      case 'bad_oauth_state':
      case 'bad_code_verifier':
      case 'flow_state_expired':
      case 'flow_state_not_found':
        return 'The secure Google or Apple sign-in response expired or did not match. Start sign-in again.';
      case '23505':
        return 'The profile server rejected this value because it is already in use.';
      case '23503':
        return 'The profile server could not find related account data required for this change.';
      case '23502':
        return 'The profile server is missing a required value. Update the app or contact support.';
      case '42501':
        return 'The profile server access policy rejected this request. Sign in again and retry.';
      case 'pgrst116':
        return 'The profile server returned no single profile record where one was expected.';
      case 'pgrst202':
        return 'The profile server function is missing or its deployed parameters do not match the app.';
      case 'pgrst204':
      case '42703':
        return 'The profile server database schema does not match this app version.';
      case '57014':
        return 'The profile database operation timed out. Try again.';
      case 'unexpected_failure':
        return 'Supabase Auth could not complete the request because of an internal server error.';
    }

    if (serverMessage.isNotEmpty) return serverMessage;
    if (context == SupabaseFailureContext.sessionRefresh &&
        (statusCode == 400 || statusCode == 401)) {
      return 'Your saved login session is no longer valid. Sign in again.';
    }
    if (context == SupabaseFailureContext.profile && statusCode == 401) {
      return 'Your login session is missing or expired. Sign in again.';
    }
    if (context == SupabaseFailureContext.emailPasswordSignIn &&
        (statusCode == 400 || statusCode == 401)) {
      return 'The email or password is incorrect. Check both and try again.';
    }
    if (statusCode != null && statusCode >= 500) {
      return 'The server failed while processing this request and did not provide a specific explanation.';
    }
    if (statusCode == 429) {
      return 'The server received too many requests. Wait before trying again.';
    }
    if (statusCode != null) {
      return 'The server rejected this request with HTTP $statusCode but did not provide a specific explanation.';
    }
    return 'The server returned an error without a specific explanation.';
  }
}
