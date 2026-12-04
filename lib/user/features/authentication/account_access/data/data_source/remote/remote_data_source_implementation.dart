import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/failures/supabase_failure_mapper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/account_access/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/models/supabase_session_model.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final SupabaseRestConfiguration configuration;

  RemoteDataSourceImplementation({
    required this.dioHelper,
    required this.configuration,
  });

  Options requestOptions() => Options(
    headers: {
      'apikey': configuration.publishableKey,
      'Content-Type': 'application/json',
    },
  );

  @override
  Future<Either<Failure, Unit>> signUpWithEmail({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/signup',
          data: {'email': email, 'password': password},
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    final Either<Failure, Unit> result = unitResult(
      responseResult,
      context: SupabaseFailureContext.emailSignUp,
    );
    if (result.isLeft()) return result;

    final Response<dynamic> response = responseResult.getOrElse(
      () => throw StateError('Expected a Supabase email-signup response'),
    );
    if (isExistingEmailResponse(response.data)) {
      return Left(
        EmailAlreadyInUseFailure(
          message:
              'An account with this email already exists. Sign in instead.',
          rawError: StateError('Supabase returned an existing email identity'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    return result;
  }

  bool isExistingEmailResponse(dynamic responseData) {
    if (responseData is! Map<String, dynamic>) return false;
    final dynamic user = responseData['user'];
    final Map<String, dynamic> userData = user is Map<String, dynamic>
        ? user
        : responseData;
    final dynamic identities = userData['identities'];
    return identities is List && identities.isEmpty;
  }

  @override
  Future<Either<Failure, Unit>> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> requestData = {
      'phone': phone,
      'create_user': createUser,
    };
    if (createUser) {
      requestData['data'] = {
        'country_code': countryCode,
        'country_key': countryKey,
      };
    }

    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/otp',
          data: requestData,
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return unitResult(
      responseResult,
      context: SupabaseFailureContext.phoneOtpRequest,
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> signInWithEmailPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/token',
          queryParameters: const {'grant_type': 'password'},
          data: {'email': email, 'password': password},
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return sessionResult(
      responseResult,
      context: SupabaseFailureContext.emailPasswordSignIn,
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
    required CancelToken cancelToken,
  }) async {
    final String type = switch (challenge.purpose) {
      VerificationPurpose.emailSignUp => 'signup',
      VerificationPurpose.phoneAccess => 'sms',
      VerificationPurpose.passwordRecovery => 'recovery',
    };
    final bool isEmail =
        challenge.purpose == VerificationPurpose.emailSignUp ||
        challenge.purpose == VerificationPurpose.passwordRecovery;
    final Map<String, dynamic> requestData = {
      'type': type,
      'token': code,
      if (isEmail) 'email': challenge.recipient,
      if (!isEmail) 'phone': challenge.recipient,
    };

    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/verify',
          data: requestData,
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return sessionResult(
      responseResult,
      context: SupabaseFailureContext.otpVerification,
    );
  }

  @override
  Future<Either<Failure, Unit>> resendCode({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  }) async {
    final String endpoint =
        challenge.purpose == VerificationPurpose.passwordRecovery
        ? 'recover'
        : 'resend';
    final Map<String, dynamic> requestData =
        challenge.purpose == VerificationPurpose.passwordRecovery
        ? {'email': challenge.recipient}
        : {
            'type': challenge.purpose == VerificationPurpose.emailSignUp
                ? 'signup'
                : 'sms',
            if (challenge.purpose == VerificationPurpose.emailSignUp)
              'email': challenge.recipient,
            if (challenge.purpose != VerificationPurpose.emailSignUp)
              'phone': challenge.recipient,
          };
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/$endpoint',
          data: requestData,
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return unitResult(
      responseResult,
      context: SupabaseFailureContext.authentication,
    );
  }

  @override
  Uri createOAuthAuthorizationUri({
    required OAuthProvider provider,
    required String redirectUri,
    required String codeChallenge,
    required String state,
  }) {
    final String providerName = provider == OAuthProvider.google
        ? 'google'
        : 'apple';
    final Uri callbackUri = Uri.parse(redirectUri)
        .replace(queryParameters: {'state': state});
    return Uri.parse('${configuration.authUrl}/authorize').replace(
      queryParameters: {
        'apikey': configuration.publishableKey,
        'provider': providerName,
        'redirect_to': callbackUri.toString(),
        'code_challenge': codeChallenge,
        'code_challenge_method': 's256',
      },
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> exchangeOAuthCode({
    required String code,
    required String codeVerifier,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/token',
          queryParameters: const {'grant_type': 'pkce'},
          data: {'auth_code': code, 'code_verifier': codeVerifier},
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return sessionResult(
      responseResult,
      context: SupabaseFailureContext.authentication,
    );
  }

  @override
  Future<Either<Failure, Unit>> requestPasswordRecovery({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/recover',
          data: {'email': email},
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return unitResult(
      responseResult,
      context: SupabaseFailureContext.authentication,
    );
  }

  @override
  Future<Either<Failure, Unit>> updatePassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .put<dynamic>(
          url: '${configuration.authUrl}/user',
          data: {'password': password},
          accessToken: SpecialAccessToken(accessToken),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return unitResult(
      responseResult,
      context: SupabaseFailureContext.authentication,
    );
  }

  Either<Failure, Unit> unitResult(
    Either<Failure, Response<dynamic>> responseResult, {
    required SupabaseFailureContext context,
  }) {
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected a Supabase request failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(failure: failure, context: context),
      );
    }
    return const Right(unit);
  }

  Either<Failure, SupabaseSessionEntity> sessionResult(
    Either<Failure, Response<dynamic>> responseResult, {
    required SupabaseFailureContext context,
  }) {
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected a Supabase authentication failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(failure: failure, context: context),
      );
    }

    final Response<dynamic> response = responseResult.getOrElse(
      () => throw StateError('Expected a Supabase authentication response'),
    );
    try {
      final dynamic responseData = response.data;
      if (responseData is! Map<String, dynamic>) {
        throw const FormatException('Supabase did not return a session object');
      }
      return Right(SupabaseSessionModel.fromJson(responseData).toEntity());
    } on FormatException catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: error.message,
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    } on TypeError catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(rawError: error, stackTrace: stackTrace),
      );
    }
  }
}
