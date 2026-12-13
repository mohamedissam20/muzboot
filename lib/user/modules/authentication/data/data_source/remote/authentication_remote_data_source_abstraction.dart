import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class AuthenticationRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> login({required String email, required String password, required CancelToken cancelToken});

  Future<Either<Failure, Response>> createAccount({required String email, required String password, required String registrationAttemptId, required CancelToken cancelToken});

  Future<Either<Failure, Response>> signInAnonymously({required CancelToken cancelToken});

  Future<Either<Failure, Response>> resendSignupConfirmation({required String email, String? redirectTo, required CancelToken cancelToken});

  Future<Either<Failure, Response>> verifyOtp({required String email, required String otp, required String type, required CancelToken cancelToken});

  Future<Either<Failure, Response>> requestPasswordRecovery({required String email, String? redirectTo, required CancelToken cancelToken});

  Future<Either<Failure, Response>> resetPassword({required String password, required String accessToken, required CancelToken cancelToken});

  Future<Either<Failure, Response>> refreshSession({required String refreshToken, required CancelToken cancelToken});

  Future<Either<Failure, Unit>> logout({required CancelToken cancelToken});
}
