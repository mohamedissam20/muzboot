import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import '../../domain/repository_abstraction/email_availability_repository_abstraction.dart';
import '../data_source/remote/remote_data_source_abstraction.dart';

class EmailAvailabilityRepositoryImplementation
    implements EmailAvailabilityRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  EmailAvailabilityRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, bool>> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      'structuredQuery': {
        'from': [
          {'collectionId': ServerEndPoints.usersCollection},
        ],
        'where': {
          'fieldFilter': {
            'field': {'fieldPath': UserModel.emailEndPoint},
            'op': 'EQUAL',
            'value': {'stringValue': email},
          },
        },
      },
    };

    final Either<Failure, Response<dynamic>> result =
        await remoteDataSourceAbstraction.checkEmailExistence(
          data: data,
          cancelToken: cancelToken,
        );
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected an email lookup failure'),
        ),
      );
    }

    final dynamic rawData = result
        .getOrElse(() => throw StateError('Expected an email lookup response'))
        .data;
    if (rawData is! List || rawData.any((Object? item) => item is! Map)) {
      return Left(
        InvalidResponseFailure(
          rawError: rawData,
          stackTrace: StackTrace.current,
        ),
      );
    }

    bool exists = false;
    for (final dynamic item in rawData) {
      final Map<dynamic, dynamic> queryResult = item as Map<dynamic, dynamic>;
      if (queryResult.containsKey('error')) {
        return Left(
          InvalidResponseFailure(
            rawError: queryResult,
            stackTrace: StackTrace.current,
          ),
        );
      }
      if (!queryResult.containsKey('document')) continue;

      final dynamic document = queryResult['document'];
      if (document is! Map || document['name'] is! String) {
        return Left(
          InvalidResponseFailure(
            rawError: queryResult,
            stackTrace: StackTrace.current,
          ),
        );
      }
      exists = true;
    }

    return Right(exists);
  }
}
