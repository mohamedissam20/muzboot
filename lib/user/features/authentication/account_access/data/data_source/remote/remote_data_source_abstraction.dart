import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, Unit>> signUpWithEmail({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity>> signInWithEmailPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity>> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> resendCode({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  });

  Uri createOAuthAuthorizationUri({
    required OAuthProvider provider,
    required String redirectUri,
    required String codeChallenge,
    required String state,
  });

  Future<Either<Failure, SupabaseSessionEntity>> exchangeOAuthCode({
    required String code,
    required String codeVerifier,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> requestPasswordRecovery({
    required String email,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> updatePassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  });
}
