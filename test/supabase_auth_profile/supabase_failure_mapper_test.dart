import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/failures/supabase_failure_mapper.dart';

void main() {
  group('Supabase REST failure mapping', () {
    test('existing email on signup stays a duplicate-account failure', () {
      final Failure mappedFailure = mapSupabaseFailure(
        statusCode: 422,
        errorCode: 'user_already_exists',
        context: SupabaseFailureContext.emailSignUp,
      );

      expect(mappedFailure, isA<EmailAlreadyInUseFailure>());
    });

    test(
      'existing phone on OTP signup can trigger the repository fallback',
      () {
        final Failure mappedFailure = mapSupabaseFailure(
          statusCode: 422,
          errorCode: 'phone_exists',
          context: SupabaseFailureContext.phoneOtpRequest,
        );

        expect(mappedFailure, isA<PhoneAlreadyInUseFailure>());
      },
    );

    test('wrong credentials become an authentication failure', () {
      final Failure mappedFailure = mapSupabaseFailure(
        statusCode: 400,
        errorCode: 'invalid_credentials',
        context: SupabaseFailureContext.emailPasswordSignIn,
      );

      expect(mappedFailure, isA<InvalidCredentialFailure>());
    });

    test('wrong or expired OTP becomes an OTP failure', () {
      final Failure mappedFailure = mapSupabaseFailure(
        statusCode: 400,
        errorCode: 'otp_expired',
        context: SupabaseFailureContext.otpVerification,
      );

      expect(mappedFailure, isA<InvalidOtpFailure>());
    });

    test('rate limit remains visible across Auth contexts', () {
      final Failure mappedFailure = mapSupabaseFailure(
        statusCode: 429,
        errorCode: 'over_email_send_rate_limit',
        context: SupabaseFailureContext.emailSignUp,
      );

      expect(mappedFailure, isA<TooManyRequestsFailure>());
    });

    test(
      'invalid refresh is distinguishable from a temporary network error',
      () {
        final Failure mappedFailure = mapSupabaseFailure(
          statusCode: 401,
          errorCode: 'invalid_refresh_token',
          context: SupabaseFailureContext.sessionRefresh,
        );

        expect(mappedFailure, isA<RefreshTokenInvalidFailure>());
      },
    );

    test('unrecognized provider code preserves the original failure', () {
      final Failure originalFailure = UnknownFailure(
        message: 'provider rejected request',
        rawError: DioException(
          requestOptions: RequestOptions(path: '/auth/v1/verify'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/auth/v1/verify'),
            statusCode: 400,
            data: <String, dynamic>{'error_code': 'future_unknown_code'},
          ),
        ),
        stackTrace: StackTrace.current,
      );

      final Failure mappedFailure = SupabaseFailureMapper.mapFailure(
        failure: originalFailure,
        context: SupabaseFailureContext.otpVerification,
      );

      expect(identical(mappedFailure, originalFailure), isTrue);
    });
  });
}

Failure mapSupabaseFailure({
  required int statusCode,
  required String errorCode,
  required SupabaseFailureContext context,
}) {
  final RequestOptions requestOptions = RequestOptions(path: '/auth/v1/test');
  final DioException dioException = DioException(
    requestOptions: requestOptions,
    response: Response<dynamic>(
      requestOptions: requestOptions,
      statusCode: statusCode,
      data: <String, dynamic>{'error_code': errorCode},
    ),
  );
  final Failure failure = UnknownFailure(
    message: 'Supabase rejected request',
    rawError: dioException,
    stackTrace: StackTrace.current,
  );

  return SupabaseFailureMapper.mapFailure(failure: failure, context: context);
}
