import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';

import '../../domain/repository_abstraction/reset_password_repository_abstraction.dart';
import '../data_source/remote/remote_data_source_abstraction.dart';

class ResetPasswordRepositoryImplementation
    extends ResetPasswordRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  ResetPasswordRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      'requestType': 'PASSWORD_RESET',
      'email': email,
    };

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .sendResetPasswordEmail(data: data, cancelToken: cancelToken);

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      return Left(failure);
    }

    final Object? responseBody = result.getOrElse(() => throw Exception()).data;
    if (responseBody is! Map || responseBody['email'] is! String) {
      return Left(
        InvalidResponseFailure(
          rawError: responseBody,
          stackTrace: StackTrace.current,
        ),
      );
    }

    final String responseEmail = responseBody['email'] as String;
    final Object? responseRequestType = responseBody['requestType'];
    if (responseEmail.trim().isEmpty ||
        (responseRequestType != null &&
            responseRequestType != 'PASSWORD_RESET')) {
      return Left(
        InvalidResponseFailure(
          rawError: responseBody,
          stackTrace: StackTrace.current,
        ),
      );
    }

    return Right(unit);
  }
}
