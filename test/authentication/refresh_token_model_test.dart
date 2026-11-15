import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/features/authentication/session_management/data/models/session_refresh_result_model.dart';

void main() {
  test('parses rotated Firebase refresh tokens', () {
    final SessionRefreshResultModel model = SessionRefreshResultModel.fromJson({
      'access_token': 'new-access',
      'refresh_token': 'new-refresh',
      'user_id': 'user-1',
    });

    expect(model.accessToken, 'new-access');
    expect(model.refreshToken, 'new-refresh');
    expect(model.toEntity().refreshToken, 'new-refresh');
  });

  test(
    'keeps compatibility with refresh responses without a rotated token',
    () {
      final SessionRefreshResultModel model =
          SessionRefreshResultModel.fromJson({
            'access_token': 'new-access',
            'user_id': 'user-1',
          });

      expect(model.refreshToken, isNull);
    },
  );

  test(
    'maps Firebase invalid refresh responses to a terminal auth failure',
    () {
      final request = RequestOptions(path: '/v1/token');
      final error = DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: request,
          statusCode: 400,
          data: {
            'error': {'code': 400, 'message': 'INVALID_REFRESH_TOKEN'},
          },
        ),
      );

      expect(
        FailureMapper.fromObject(error),
        isA<RefreshTokenInvalidFailure>(),
      );
    },
  );

  test('maps 422 responses to an actionable message', () {
    final request = RequestOptions(path: '/send-verification');
    final error = DioException(
      requestOptions: request,
      type: DioExceptionType.badResponse,
      response: Response<dynamic>(requestOptions: request, statusCode: 422),
    );

    final failure = FailureMapper.fromObject(error);

    expect(failure, isA<UnprocessableEntityFailure>());
    expect(
      failure.message,
      'We could not process that request. Please check your information and try again.',
    );
  });
}
