import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';

class RegisterRepositoryImplementation
    implements RegisterRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final LocalDataSourceAbstraction localDataSourceAbstraction;

  RegisterRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
    required this.localDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, LoginOrSignUpResultEntity>> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = <String, dynamic>{
      'email': email,
      'password': password,
      'returnSecureToken': true,
    };

    final Either<Failure, Response> result;
    try {
      result = await remoteDataSourceAbstraction.loginWithEmailAndPassword(
        data: data,
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a sign-in response failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a sign-in response'),
    );
    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Firebase returned a non-object response');
      }
      return Right(
        LoginOrSignUpResultModel.fromJson(
          Map<String, dynamic>.from(responseData),
        ).toEntity(),
      );
    } on Failure catch (failure, stackTrace) {
      return Left(FailureMapper.fromObject(failure, stackTrace));
    } catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: 'Firebase returned an invalid sign-in response',
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> persistPreference({
    required bool rememberMe,
    required String refreshToken,
  }) async {
    final Either<Failure, Unit> refreshTokenResult;
    try {
      refreshTokenResult = await localDataSourceAbstraction.saveRefreshToken(
        refreshToken: refreshToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
    if (refreshTokenResult.isLeft()) {
      return Left(
        refreshTokenResult.swap().getOrElse(
          () => throw StateError('Expected a refresh-token storage failure'),
        ),
      );
    }

    final Either<Failure, Unit> rememberMeResult;
    try {
      rememberMeResult = await localDataSourceAbstraction.setWasRememberMe(
        wasRememberMe: rememberMe,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
    if (rememberMeResult.isLeft()) {
      return Left(
        rememberMeResult.swap().getOrElse(
          () => throw StateError('Expected a Remember Me preference failure'),
        ),
      );
    }

    final Either<Failure, Unit> sessionMarkerResult;
    try {
      sessionMarkerResult = await localDataSourceAbstraction.setSessionLoggedIn(
        isLoggedIn: true,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
    if (sessionMarkerResult.isLeft()) {
      return Left(
        sessionMarkerResult.swap().getOrElse(
          () => throw StateError('Expected a session-marker storage failure'),
        ),
      );
    }

    return const Right(unit);
  }
}
