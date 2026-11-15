import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';

class RegisterRepositoryImplementation
    implements RegisterRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  RegisterRepositoryImplementation({required this.remoteDataSourceAbstraction});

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

    final Either<Failure, Response> responseResult;
    try {
      responseResult = await remoteDataSourceAbstraction
          .loginWithEmailAndPassword(data: data, cancelToken: cancelToken);
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected a sign-in response failure'),
      );
      return Left(failure);
    }

    final Response response = responseResult.getOrElse(
      () => throw StateError('Expected a sign-in response'),
    );

    final LoginOrSignUpResultEntity loginResult;
    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('Firebase returned a non-object response');
      }
      loginResult = LoginOrSignUpResultModel.fromJson(
        Map<String, dynamic>.from(responseData),
      ).toEntity();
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

    return Right(loginResult);
  }
}
