import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import 'authentication_remote_data_source_abstraction.dart';

class AuthenticationRemoteDataSourceImplementation
    implements AuthenticationRemoteDataSourceAbstraction {
  static const String authenticationPath = '/auth/v1';
  static const String loginGrantType = 'password';
  static const String refreshGrantType = 'refresh_token';

  final DioHelper dioHelper;

  AuthenticationRemoteDataSourceImplementation({required this.dioHelper});

  String get authenticationUrl =>
      '${ServerEndPoints.supabaseUrl}$authenticationPath';

  @override
  Future<Either<Failure, Response>> login({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.post(
      url: '$authenticationUrl/token',
      data: {'email': email, 'password': password},
      queryParameters: {'grant_type': loginGrantType},
      jwt: JwtType.non,
      apiKey: ApiKeyType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> createAccount({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.post(
      url: '$authenticationUrl/signup',
      data: {'email': email, 'password': password},
      jwt: JwtType.non,
      apiKey: ApiKeyType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> signInAnonymously({
    required CancelToken cancelToken,
  }) async {
    return dioHelper.post(
      url: '$authenticationUrl/signup',
      data: <String, dynamic>{},
      jwt: JwtType.non,
      apiKey: ApiKeyType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> resendSignupConfirmation({
    required String email,
    String? redirectTo,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.post(
      url: '$authenticationUrl/resend',
      data: {'type': 'signup', 'email': email},
      queryParameters: redirectTo == null ? null : {'redirect_to': redirectTo},
      jwt: JwtType.non,
      apiKey: ApiKeyType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> verifyOtp({
    required String email,
    required String otp,
    required String type,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.post(
      url: '$authenticationUrl/verify',
      data: {'email': email, 'token': otp, 'type': type},
      jwt: JwtType.non,
      apiKey: ApiKeyType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> requestPasswordRecovery({
    required String email,
    String? redirectTo,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.post(
      url: '$authenticationUrl/recover',
      data: {'email': email},
      queryParameters: redirectTo == null ? null : {'redirect_to': redirectTo},
      jwt: JwtType.non,
      apiKey: ApiKeyType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> resetPassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.put(
      url: '$authenticationUrl/user',
      data: {'password': password},
      jwt: JwtType.special,
      token: accessToken,
      apiKey: ApiKeyType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> refreshResult = await dioHelper.post(
      url: '$authenticationUrl/token',
      data: {'refresh_token': refreshToken},
      queryParameters: {'grant_type': refreshGrantType},
      jwt: JwtType.non,
      apiKey: ApiKeyType.stored,
      options: Options(extra: {DioHelper.refreshSessionRequestExtraKey: true}),
      cancelToken: cancelToken,
    );

    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(
        () => throw StateError('Expected a refresh-session failure'),
      );
      final Object? rawError = failure.rawError;
      if (rawError is DioException) {
        final Failure? invalidRefreshTokenFailure =
            mapInvalidRefreshTokenFailure(rawError, failure.stackTrace);
        if (invalidRefreshTokenFailure != null) {
          return Left(invalidRefreshTokenFailure);
        }
      }
      return Left(failure);
    }

    return Right(
      refreshResult.getOrElse(
        () => throw StateError('Expected a refresh-session response'),
      ),
    );
  }

  Failure? mapInvalidRefreshTokenFailure(
    DioException error,
    StackTrace? stackTrace,
  ) {
    final Object? responseData = error.response?.data;
    if (responseData is! Map) return null;

    final Object? responseCode = responseData['code'];
    if (responseCode is! String) return null;

    final String normalizedCode = responseCode.trim().toLowerCase();
    if (normalizedCode != 'refresh_token_not_found' &&
        normalizedCode != 'refresh_token_already_used') {
      return null;
    }

    return RefreshTokenInvalidFailure(
      message: 'This session has expired. Sign in again to continue.',
      code: normalizedCode,
      rawError: error,
      stackTrace: stackTrace,
    );
  }

  @override
  Future<Either<Failure, Unit>> logout({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> logoutResult = await dioHelper.post(
      url: '$authenticationUrl/logout',
      queryParameters: {'scope': 'local'},
      jwt: JwtType.stored,
      apiKey: ApiKeyType.stored,
      cancelToken: cancelToken,
    );

    if (logoutResult.isLeft()) {
      return Left(
        logoutResult.swap().getOrElse(
          () => throw StateError('Expected a logout failure'),
        ),
      );
    }

    return const Right(unit);
  }
}
