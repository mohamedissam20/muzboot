import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart'
    as user_profile;
import 'package:shopping/user/core/features/user_profile/data/repository_implementation/user_profile_repository_implementation.dart'
    as user_profile;
import 'package:shopping/user/modules/application/core/entities_and_models/user_profile/gender_type.dart';
import 'package:shopping/user/modules/application/core/entities_and_models/location/location_entity.dart';
import 'package:shopping/user/modules/application/core/entities_and_models/user_profile/user_profile_entity.dart';
import 'package:shopping/user/core/failures/network_failures/network_transport_failures.dart';
import 'package:shopping/user/modules/application/features/basic_info/data/data_source/remote/remote_data_source_abstraction.dart'
    as basic_info;
import 'package:shopping/user/modules/application/features/basic_info/data/repository_implementation/basic_info_repository_implementation.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/data/data_source/local/local_data_source_abstraction.dart'
    as at_least_one_location_local;
import 'package:shopping/user/modules/application/features/at_least_one_location/data/data_source/remote/remote_data_source_abstraction.dart'
    as at_least_one_location_remote;
import 'package:shopping/user/modules/application/features/at_least_one_location/data/repository_implementation/at_least_one_location_repository_implementation.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';

void main() {
  late BasicInfoRemoteDataSourceFake basicInfoRemoteDataSource;
  late BasicInfoRepositoryImplementation basicInfoRepository;
  late AtLeastOneLocationRemoteDataSourceFake locationRemoteDataSource;
  late AtLeastOneLocationLocalDataSourceFake locationLocalDataSource;
  late AtLeastOneLocationRepositoryImplementation locationRepository;
  late UserProfileRemoteDataSourceFake userProfileRemoteDataSource;
  late user_profile.UserProfileRepositoryImplementation userProfileRepository;

  setUp(() {
    basicInfoRemoteDataSource = BasicInfoRemoteDataSourceFake();
    basicInfoRepository = BasicInfoRepositoryImplementation(
      remoteDataSourceAbstraction: basicInfoRemoteDataSource,
    );
    locationRemoteDataSource = AtLeastOneLocationRemoteDataSourceFake();
    locationLocalDataSource = AtLeastOneLocationLocalDataSourceFake();
    locationRepository = AtLeastOneLocationRepositoryImplementation(
      localDataSourceAbstraction: locationLocalDataSource,
      remoteDataSourceAbstraction: locationRemoteDataSource,
    );
    userProfileRemoteDataSource = UserProfileRemoteDataSourceFake();
    userProfileRepository = user_profile.UserProfileRepositoryImplementation(
      remoteDataSourceAbstraction: userProfileRemoteDataSource,
    );
  });

  test('saves basic information using the domain gender value', () async {
    final Either<Failure, Unit> result = await basicInfoRepository
        .saveBasicInfo(
          firstname: 'Ada',
          lastname: 'Lovelace',
          age: 36,
          gender: GenderType.other,
          cancelToken: CancelToken(),
        );

    expect(result.isRight(), isTrue);
    expect(basicInfoRemoteDataSource.calls.single.method, 'saveBasicInfo');
    expect(basicInfoRemoteDataSource.calls.single.arguments['gender'], 'other');
  });

  test('propagates profile write failures unchanged', () async {
    final Failure expectedFailure = UnknownFailure(
      message: 'profile write failed',
      rawError: StateError('database unavailable'),
    );
    basicInfoRemoteDataSource.results['saveBasicInfo'] = Left(expectedFailure);

    final Either<Failure, Unit> result = await basicInfoRepository
        .saveBasicInfo(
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
      locationRemoteDataSource.results['saveLocation'] = Right(
        locationRemoteDataSource.response(<String, dynamic>{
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

      final Either<Failure, LocationEntity> result = await locationRepository
          .saveLocation(
            accountId: 'user-1',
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

      locationRemoteDataSource.results['saveLocation'] = Right(
        locationRemoteDataSource.response(<String, dynamic>{
          'success': true,
          'location': <String, dynamic>{'id': 'location-1'},
        }),
      );
      final Either<Failure, LocationEntity> malformedResult =
          await locationRepository.saveLocation(
            accountId: 'user-1',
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
      userProfileRemoteDataSource.results['getUserProfile'] = Right(
        userProfileRemoteDataSource.response(<String, dynamic>{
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

      final Either<Failure, UserProfileEntity?> result =
          await userProfileRepository.getUserProfile(
            cancelToken: CancelToken(),
          );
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
    userProfileRemoteDataSource.results['getUserProfile'] = Right(
      userProfileRemoteDataSource.response(<String, dynamic>{
        'success': true,
        'profile': <String, dynamic>{'id': 'user-1'},
      }),
    );

    final result = await userProfileRepository.getUserProfile(
      cancelToken: CancelToken(),
    );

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

class UserProfileRemoteDataSourceFake
    implements user_profile.RemoteDataSourceAbstraction {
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
  Future<Either<Failure, Response>> getUserProfile({
    required CancelToken cancelToken,
  }) {
    return record('getUserProfile', <String, Object?>{
      'cancelToken': cancelToken,
    });
  }
}

class BasicInfoRemoteDataSourceFake extends UserProfileRemoteDataSourceFake
    implements basic_info.RemoteDataSourceAbstraction {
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
}

class AtLeastOneLocationRemoteDataSourceFake
    extends UserProfileRemoteDataSourceFake
    implements at_least_one_location_remote.RemoteDataSourceAbstraction {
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
}

class AtLeastOneLocationLocalDataSourceFake
    implements at_least_one_location_local.LocalDataSourceAbstraction {
  @override
  Future<Either<Failure, LocationLatLngAndDisplayNameEntity?>>
  getSelectedPlace({required String accountId}) async {
    return const Right(null);
  }

  @override
  Future<Either<Failure, Unit>> saveSelectedPlace({
    required String accountId,
    required LocationLatLngAndDisplayNameEntity location,
  }) async {
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteSelectedPlace({
    required String accountId,
  }) async {
    return const Right(unit);
  }
}
