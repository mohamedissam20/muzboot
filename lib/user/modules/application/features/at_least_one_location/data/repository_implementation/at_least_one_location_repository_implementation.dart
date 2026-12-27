import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/modules/application/data/models/location_model.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/modules/application/core/entities_and_models/location/location_entity.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/domain/repository_abstraction/at_least_one_location_repository_abstraction.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';


class AtLeastOneLocationRepositoryImplementation
    implements AtLeastOneLocationRepositoryAbstraction {
  final LocalDataSourceAbstraction localDataSourceAbstraction;
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  AtLeastOneLocationRepositoryImplementation({
    required this.localDataSourceAbstraction,
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, LocationEntity>> saveLocation({
    required String accountId,
    required double latitude,
    required double longitude,
    required String name,
    required String written,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .saveLocation(
          latitude: latitude,
          longitude: longitude,
          name: name,
          written: written,
          cancelToken: cancelToken,
        );
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a location save failure'),
      );
      return Left(failure);
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a location response'),
    );
    final Object? responseData = response.data;
    final LocationModel locationModel;
    try {
      if (responseData is! Map || responseData['success'] != true) {
        throw const FormatException(
          'The location save response did not report success.',
        );
      }
      final Object? location = responseData['location'];
      if (location is! Map) {
        throw const FormatException(
          'The location save response is missing the saved location.',
        );
      }
      locationModel = LocationModel.fromJson(
        Map<String, dynamic>.from(location),
      );
    } catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: 'The server returned an invalid saved location.',
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    }

    await localDataSourceAbstraction.deleteSelectedPlace(accountId: accountId);
    return Right(locationModel);
  }

  @override
  Future<Either<Failure, Unit>> skipLocation({
    required String accountId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .skipLocation(cancelToken: cancelToken);
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a location skip failure'),
      );
      return Left(failure);
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a location skip response'),
    );
    final Object? responseData = response.data;
    if (responseData is! Map || responseData['success'] != true) {
      return Left(
        InvalidResponseFailure(
          message: 'The server returned an invalid profile update response.',
          rawError:
              responseData ?? const FormatException('Missing response body'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    await localDataSourceAbstraction.deleteSelectedPlace(accountId: accountId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, LocationLatLngAndDisplayNameEntity?>>
  getSelectedPlace({required String accountId}) {
    return localDataSourceAbstraction.getSelectedPlace(accountId: accountId);
  }

  @override
  Future<Either<Failure, Unit>> saveSelectedPlace({
    required String accountId,
    required LocationLatLngAndDisplayNameEntity location,
  }) {
    return localDataSourceAbstraction.saveSelectedPlace(
      accountId: accountId,
      location: location,
    );
  }
}
