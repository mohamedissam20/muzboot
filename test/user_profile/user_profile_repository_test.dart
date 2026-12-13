import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/repository_implementation/user_profile_repository_implementation.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/gender_type.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';
import 'package:shopping/user/core/failures/network_failures/network_transport_failures.dart';

void main() {
  late UserProfileRemoteDataSourceFake remoteDataSource;
  late UserProfileRepositoryImplementation repository;

  setUp(() {
    remoteDataSource = UserProfileRemoteDataSourceFake();
    repository = UserProfileRepositoryImplementation(
      remoteDataSourceAbstraction: remoteDataSource,
    );
  });

  test('saves basic information using the domain gender value', () async {
    final Either<Failure, Unit> result = await repository.saveBasicInfo(
      firstname: 'Ada',
      lastname: 'Lovelace',
      age: 36,
      gender: GenderType.other,
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(remoteDataSource.calls.single.method, 'saveBasicInfo');
    expect(remoteDataSource.calls.single.arguments['gender'], 'other');
  });

  test('propagates profile write failures unchanged', () async {
    final Failure expectedFailure = UnknownFailure(
      message: 'profile write failed',
      rawError: StateError('database unavailable'),
    );
    remoteDataSource.results['saveBasicInfo'] = Left(expectedFailure);

    final Either<Failure, Unit> result = await repository.saveBasicInfo(
      firstname: 'Ada',
      lastname: 'Lovelace',
      age: 36,
      gender: GenderType.female,
      cancelToken: CancelToken(),
    );

    expect(
      result.swap().getOrElse(() => throw StateError('Expected failure')),
      same(expectedFailure),
    );
  });

  test(
    'maps a saved location and rejects malformed location responses',
    () async {
      remoteDataSource.results['saveLocation'] = Right(
        remoteDataSource.response(<String, dynamic>{
          'success': true,
          'location': <String, dynamic>{
            'id': 'location-1',
            'latitude': 30.1,
            'longitude': 31.2,
            'name': 'Home',
            'written': 'Cairo, Egypt',
          },
        }),
      );

      final Either<Failure, LocationEntity> result = await repository
          .saveLocation(
            latitude: 30.1,
            longitude: 31.2,
            name: 'Home',
            written: 'Cairo, Egypt',
            cancelToken: CancelToken(),
          );

      expect(
        result.getOrElse(() => throw StateError('Expected saved location')),
        const LocationEntity(
          id: 'location-1',
          latitude: 30.1,
          longitude: 31.2,
          name: 'Home',
          written: 'Cairo, Egypt',
        ),
      );

      remoteDataSource.results['saveLocation'] = Right(
        remoteDataSource.response(<String, dynamic>{
          'success': true,
          'location': <String, dynamic>{'id': 'location-1'},
        }),
      );
      final Either<Failure, LocationEntity> malformedResult = await repository
          .saveLocation(
            latitude: 30.1,
            longitude: 31.2,
            name: 'Home',
            written: 'Cairo, Egypt',
            cancelToken: CancelToken(),
          );

      expect(
        malformedResult.swap().getOrElse(
          () => throw StateError('Expected malformed response failure'),
        ),
        isA<InvalidResponseFailure>(),
      );
    },
  );

  test(
    'maps profile, location, likes, and authentication preferences',
    () async {
      remoteDataSource.results['getUserProfile'] = Right(
        remoteDataSource.response(<String, dynamic>{
          'success': true,
          'profile': <String, dynamic>{
            'id': 'user-1',
            'firstname': 'Ada',
            'lastname': 'Lovelace',
            'age': 36,
            'gender': 'female',
            'email': 'ada@example.test',
            'likedProductsIds': <String>['product-1'],
            'locations': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'location-1',
                'latitude': 30.1,
                'longitude': 31.2,
                'name': 'Home',
                'written': 'Cairo, Egypt',
              },
            ],
            'authenticationUser': <String, dynamic>{
              'id': 'user-1',
              'email': 'ada@example.test',
              'user_metadata': <String, dynamic>{
                'remote_preferences': <String, dynamic>{
                  'basic_info_skipped': true,
                  'at_least_one_location_skipped': false,
                },
              },
            },
          },
        }),
      );

      final Either<Failure, UserProfileEntity?> result = await repository
          .getUserProfile(cancelToken: CancelToken());
      final UserProfileEntity? profile = result.getOrElse(
        () => throw StateError('Expected profile'),
      );

      expect(profile?.firstname, 'Ada');
      expect(profile?.gender, GenderType.female);
      expect(profile?.likedProductsIds, <String>['product-1']);
      expect(profile?.locations.single.name, 'Home');
      expect(
        profile?.authenticationUserEntity.remotePreferences.basicInfoSkipped,
        isTrue,
      );
      expect(
        profile
            ?.authenticationUserEntity
            .remotePreferences
            .atLeastOneLocationSkipped,
        isFalse,
      );
    },
  );

  test('returns InvalidResponseFailure for malformed profile data', () async {
    remoteDataSource.results['getUserProfile'] = Right(
      remoteDataSource.response(<String, dynamic>{
        'success': true,
        'profile': <String, dynamic>{'id': 'user-1'},
      }),
    );

    final result = await repository.getUserProfile(cancelToken: CancelToken());

    expect(
      result.swap().getOrElse(() => throw StateError('Expected failure')),
      isA<InvalidResponseFailure>(),
    );
  });
}

class UserProfileRemoteCall {
  final String method;
  final Map<String, Object?> arguments;

  const UserProfileRemoteCall({required this.method, required this.arguments});
}

class UserProfileRemoteDataSourceFake implements RemoteDataSourceAbstraction {
  final List<UserProfileRemoteCall> calls = <UserProfileRemoteCall>[];
  final Map<String, Either<Failure, Response>> results =
      <String, Either<Failure, Response>>{};

  Response<dynamic> response(Object? data) {
    return Response<dynamic>(
      requestOptions: RequestOptions(path: '/user-profile'),
      data: data,
    );
  }

  Future<Either<Failure, Response>> record(
    String method,
    Map<String, Object?> arguments,
  ) async {
    calls.add(UserProfileRemoteCall(method: method, arguments: arguments));
    return results[method] ??
        Right(response(<String, dynamic>{'success': true}));
  }

  @override
  Future<Either<Failure, Response>> saveBasicInfo({
    required String firstname,
    required String lastname,
    required int age,
    required String gender,
    required CancelToken cancelToken,
  }) {
    return record('saveBasicInfo', <String, Object?>{
      'firstname': firstname,
      'lastname': lastname,
      'age': age,
      'gender': gender,
      'cancelToken': cancelToken,
    });
  }

  @override
  Future<Either<Failure, Response>> skipBasicInfo({
    required CancelToken cancelToken,
  }) {
    return record('skipBasicInfo', <String, Object?>{
      'cancelToken': cancelToken,
    });
  }

  @override
  Future<Either<Failure, Response>> saveLocation({
    required double latitude,
    required double longitude,
    required String name,
    required String written,
    required CancelToken cancelToken,
  }) {
    return record('saveLocation', <String, Object?>{
      'latitude': latitude,
      'longitude': longitude,
      'name': name,
      'written': written,
      'cancelToken': cancelToken,
    });
  }

  @override
  Future<Either<Failure, Response>> skipLocation({
    required CancelToken cancelToken,
  }) {
    return record('skipLocation', <String, Object?>{
      'cancelToken': cancelToken,
    });
  }

  @override
  Future<Either<Failure, Response>> getUserProfile({
    required CancelToken cancelToken,
  }) {
    return record('getUserProfile', <String, Object?>{
      'cancelToken': cancelToken,
    });
  }
}
