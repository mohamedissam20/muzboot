import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/modules/authentication/core/failures/authentication_failure_mapper.dart';

import '../../../../../core/services/remote/server_end_points.dart';
import 'authentication_remote_data_source_abstraction.dart';

class AuthenticationRemoteDataSourceImplementation implements AuthenticationRemoteDataSourceAbstraction {

  static const String authenticationPath = '/auth/v1';
  static const String loginGrantType = 'password';
  static const String refreshGrantType = 'refresh_token';

  final DioHelper dioHelper;

  AuthenticationRemoteDataSourceImplementation({required this.dioHelper});

  String get authenticationUrl => '${ServerEndPoints.supabaseBaseUrl}$authenticationPath';

  @override
  Future<Either<Failure, Response>> login({required String email, required String password, required CancelToken cancelToken}) async {
    return mapAuthenticationResponse(dioHelper.post(url: '$authenticationUrl/token', data: {'email': email, 'password': password}, queryParameters: {'grant_type': loginGrantType}, jwt: JwtType.non, apiKey: ApiKeyType.stored, cancelToken: cancelToken));
  }

  @override
  Future<Either<Failure, Response>> createAccount({required String email, required String password, required String registrationAttemptId, required CancelToken cancelToken}) async {
    return mapAuthenticationResponse(dioHelper.post(url: '$authenticationUrl/signup', data: {
      'email': email,
      'password': password,
      'data': {
        'remote_preferences': {
          'basic_info_skipped': false,
          'at_least_one_location_skipped': false,
        },
        'registration_attempt_id': registrationAttemptId,
      },
    }, jwt: JwtType.non, apiKey: ApiKeyType.stored, cancelToken: cancelToken));
  }

  @override
  Future<Either<Failure, Response>> signInAnonymously({required CancelToken cancelToken}) async {
    return mapAuthenticationResponse(dioHelper.post(url: '$authenticationUrl/signup', data: <String, dynamic>{}, jwt: JwtType.non, apiKey: ApiKeyType.stored, cancelToken: cancelToken));
  }

  @override
  Future<Either<Failure, Response>> resendSignupConfirmation({required String email, String? redirectTo, required CancelToken cancelToken}) async {
    return mapAuthenticationResponse(dioHelper.post(url: '$authenticationUrl/resend', data: {'type': 'signup', 'email': email}, queryParameters: redirectTo == null ? null : {'redirect_to': redirectTo}, jwt: JwtType.non, apiKey: ApiKeyType.stored, cancelToken: cancelToken));
  }

  @override
  Future<Either<Failure, Response>> verifyOtp({required String email, required String otp, required String type, required CancelToken cancelToken}) async {
    return mapAuthenticationResponse(dioHelper.post(url: '$authenticationUrl/verify', data: {'email': email, 'token': otp, 'type': type}, jwt: JwtType.non, apiKey: ApiKeyType.stored, cancelToken: cancelToken));
  }

  @override
  Future<Either<Failure, Response>> requestPasswordRecovery({required String email, String? redirectTo, required CancelToken cancelToken}) async {
    return mapAuthenticationResponse(dioHelper.post(url: '$authenticationUrl/recover', data: {'email': email}, queryParameters: redirectTo == null ? null : {'redirect_to': redirectTo}, jwt: JwtType.non, apiKey: ApiKeyType.stored, cancelToken: cancelToken));
  }

  @override
  Future<Either<Failure, Response>> resetPassword({required String password, required String accessToken, required CancelToken cancelToken}) async {
    return mapAuthenticationResponse(dioHelper.put(url: '$authenticationUrl/user', data: {'password': password}, jwt: JwtType.special, token: accessToken, apiKey: ApiKeyType.stored, cancelToken: cancelToken));
  }

  @override
  Future<Either<Failure, Response>> refreshSession({required String refreshToken, required CancelToken cancelToken}) async {
    final Either<Failure, Response> refreshResult = await mapAuthenticationResponse(dioHelper.post(
      url: '$authenticationUrl/token',
      data: {'refresh_token': refreshToken},
      queryParameters: {'grant_type': refreshGrantType},
      jwt: JwtType.non,
      apiKey: ApiKeyType.stored,
      options: Options(extra: {DioHelper.refreshSessionRequestExtraKey: true}),
      cancelToken: cancelToken,
    ));

    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(() => throw StateError('Expected a refresh-session failure'));
      return Left(AuthenticationFailureMapper.fromRefreshFailure(failure));
    }

    return Right(refreshResult.getOrElse(() => throw StateError('Expected a refresh-session response')));
  }

  Future<Either<Failure, Response>> mapAuthenticationResponse(Future<Either<Failure, Response>> request) async {
    final Either<Failure, Response> result = await request;
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected an authentication request failure'));
      return Left(AuthenticationFailureMapper.fromFailure(failure));
    }

    return Right(result.getOrElse(() => throw StateError('Expected an authentication response')));
  }

  @override
  Future<Either<Failure, Unit>> logout({required CancelToken cancelToken}) async {
    final Either<Failure, Response> logoutResult = await mapAuthenticationResponse(dioHelper.post(url: '$authenticationUrl/logout', queryParameters: {'scope': 'local'}, jwt: JwtType.stored, apiKey: ApiKeyType.stored, cancelToken: cancelToken));

    if (logoutResult.isLeft()) {
      return Left(logoutResult.swap().getOrElse(() => throw StateError('Expected a logout failure')));
    }

    return const Right(unit);
  }
}
