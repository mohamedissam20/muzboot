import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/core/entities_and_models/user_profile/gender_type.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';

import '../../domain/repository_abstraction/basic_info_repository_abstraction.dart';
import '../data_source/remote/remote_data_source_abstraction.dart';

class BasicInfoRepositoryImplementation
    implements BasicInfoRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  BasicInfoRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> saveBasicInfo({
    required String firstname,
    required String lastname,
    required int age,
    required GenderType gender,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .saveBasicInfo(
          firstname: firstname,
          lastname: lastname,
          age: age,
          gender: gender.name,
          cancelToken: cancelToken,
        );
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a basic-information save failure'),
      );
      return Left(failure);
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a basic-information response'),
    );
    final Object? responseData = response.data;
    if (responseData is Map && responseData['success'] == true) {
      return const Right(unit);
    }

    return Left(
      InvalidResponseFailure(
        message: 'The server returned an invalid profile update response.',
        rawError:
            responseData ?? const FormatException('Missing response body'),
        stackTrace: StackTrace.current,
      ),
    );
  }
}
