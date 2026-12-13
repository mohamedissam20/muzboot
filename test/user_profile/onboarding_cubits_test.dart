import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/gender_type.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/save_basic_info_use_case.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/save_location_use_case.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/skip_basic_info_use_case.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/skip_location_use_case.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/features/at_least_one_location/presentation/controller/at_least_one_location_cubit.dart';
import 'package:shopping/user/features/at_least_one_location/presentation/controller/at_least_one_location_states.dart';
import 'package:shopping/user/features/basic_info/presentation/controller/basic_info_cubit.dart';
import 'package:shopping/user/features/basic_info/presentation/controller/basic_info_states.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/remote_preferences_entity.dart';

void main() {
  test('basic-information skip marks only its own completion flag', () async {
    final UserProfileRepositoryFake repository = UserProfileRepositoryFake();
    final BasicInfoCubit cubit = createBasicInfoCubit(repository);
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });

    await cubit.skip();

    expect(cubit.state, isA<BasicInfoCompleted>());
    final BasicInfoCompleted state = cubit.state as BasicInfoCompleted;
    expect(
      state.authenticationUserEntity.remotePreferences.basicInfoSkipped,
      isTrue,
    );
    expect(
      state
          .authenticationUserEntity
          .remotePreferences
          .atLeastOneLocationSkipped,
      isFalse,
    );
    expect(repository.calls, <String>['skipBasicInfo']);
    expect(repository.lastCancelToken?.isCancelled, isTrue);
  });

  test(
    'basic-information skip failure remains visible and does not navigate',
    () async {
      final UserProfileRepositoryFake repository = UserProfileRepositoryFake()
        ..skipBasicInfoResult = const Left(UnknownFailure(message: 'offline'));
      final BasicInfoCubit cubit = createBasicInfoCubit(repository);
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });

      await cubit.skip();

      expect(cubit.state, isA<BasicInfoStates>());
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.errorMessage, 'offline');
    },
  );

  test(
    'location step validates selection and saves the named map result',
    () async {
      final UserProfileRepositoryFake repository = UserProfileRepositoryFake();
      final AtLeastOneLocationCubit cubit = createLocationCubit(repository);
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });

      await cubit.save();
      expect(cubit.state.errorMessage, 'Choose a location on the map.');
      expect(repository.calls, isEmpty);

      cubit.selectLocation(
        const LocationLatLngAndDisplayNameEntity(
          lat: 30.1,
          lon: 31.2,
          displayName: 'Cairo, Egypt',
        ),
      );
      cubit.nameController.text = 'Home';
      await cubit.save();

      expect(cubit.state, isA<AtLeastOneLocationCompleted>());
      final AtLeastOneLocationCompleted state =
          cubit.state as AtLeastOneLocationCompleted;
      expect(
        state.authenticationUserEntity.remotePreferences.basicInfoSkipped,
        isTrue,
      );
      expect(
        state
            .authenticationUserEntity
            .remotePreferences
            .atLeastOneLocationSkipped,
        isTrue,
      );
      expect(repository.calls, <String>['saveLocation']);
      expect(repository.savedLatitude, 30.1);
      expect(repository.savedLongitude, 31.2);
      expect(repository.savedName, 'Home');
      expect(repository.savedWritten, 'Cairo, Egypt');
    },
  );

  test('location skip failure stays on the step', () async {
    final UserProfileRepositoryFake repository = UserProfileRepositoryFake()
      ..skipLocationResult = const Left(UnknownFailure(message: 'offline'));
    final AtLeastOneLocationCubit cubit = createLocationCubit(repository);
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });

    await cubit.skip();

    expect(cubit.state, isA<AtLeastOneLocationStates>());
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.errorMessage, 'offline');
  });

  test('authenticated destination follows the two flags and Guest bypass', () {
    expect(
      Routes.authenticatedDestination(
        const AuthenticationUserEntity(id: 'guest', isAnonymous: true),
      ),
      Routes.homeScreen,
    );
    expect(
      Routes.authenticatedDestination(
        const AuthenticationUserEntity(id: 'user'),
      ),
      Routes.basicInfoScreen,
    );
    expect(
      Routes.authenticatedDestination(
        const AuthenticationUserEntity(
          id: 'user',
          remotePreferences: RemotePreferencesEntity(basicInfoSkipped: true),
        ),
      ),
      Routes.atLeastOneLocationScreen,
    );
    expect(
      Routes.authenticatedDestination(
        const AuthenticationUserEntity(
          id: 'user',
          remotePreferences: RemotePreferencesEntity(
            basicInfoSkipped: true,
            atLeastOneLocationSkipped: true,
          ),
        ),
      ),
      Routes.homeScreen,
    );
    expect(RoutePaths.basicInfoScreen, Routes.basicInfoScreen);
  });
}

BasicInfoCubit createBasicInfoCubit(UserProfileRepositoryFake repository) {
  return BasicInfoCubit(
    authenticationUserEntity: const AuthenticationUserEntity(id: 'user'),
    firstnameCubit: NameFormFieldCubit(),
    lastnameCubit: NameFormFieldCubit(),
    saveBasicInfoUseCase: SaveBasicInfoUseCase(
      userProfileRepositoryAbstraction: repository,
    ),
    skipBasicInfoUseCase: SkipBasicInfoUseCase(
      userProfileRepositoryAbstraction: repository,
    ),
  );
}

AtLeastOneLocationCubit createLocationCubit(
  UserProfileRepositoryFake repository,
) {
  return AtLeastOneLocationCubit(
    authenticationUserEntity: const AuthenticationUserEntity(
      id: 'user',
      remotePreferences: RemotePreferencesEntity(basicInfoSkipped: true),
    ),
    saveLocationUseCase: SaveLocationUseCase(
      userProfileRepositoryAbstraction: repository,
    ),
    skipLocationUseCase: SkipLocationUseCase(
      userProfileRepositoryAbstraction: repository,
    ),
  );
}

class UserProfileRepositoryFake implements UserProfileRepositoryAbstraction {
  final List<String> calls = <String>[];
  Either<Failure, Unit> skipBasicInfoResult = const Right(unit);
  Either<Failure, Unit> skipLocationResult = const Right(unit);
  Either<Failure, LocationEntity> saveLocationResult = const Right(
    LocationEntity(
      latitude: 30.1,
      longitude: 31.2,
      id: 'location-1',
      name: 'Home',
      written: 'Cairo, Egypt',
    ),
  );
  CancelToken? lastCancelToken;
  double? savedLatitude;
  double? savedLongitude;
  String? savedName;
  String? savedWritten;

  @override
  Future<Either<Failure, Unit>> saveBasicInfo({
    required String firstname,
    required String lastname,
    required int age,
    required GenderType gender,
    required CancelToken cancelToken,
  }) async {
    calls.add('saveBasicInfo');
    lastCancelToken = cancelToken;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> skipBasicInfo({
    required CancelToken cancelToken,
  }) async {
    calls.add('skipBasicInfo');
    lastCancelToken = cancelToken;
    return skipBasicInfoResult;
  }

  @override
  Future<Either<Failure, LocationEntity>> saveLocation({
    required double latitude,
    required double longitude,
    required String name,
    required String written,
    required CancelToken cancelToken,
  }) async {
    calls.add('saveLocation');
    lastCancelToken = cancelToken;
    savedLatitude = latitude;
    savedLongitude = longitude;
    savedName = name;
    savedWritten = written;
    return saveLocationResult;
  }

  @override
  Future<Either<Failure, Unit>> skipLocation({
    required CancelToken cancelToken,
  }) async {
    calls.add('skipLocation');
    lastCancelToken = cancelToken;
    return skipLocationResult;
  }

  @override
  Future<Either<Failure, UserProfileEntity?>> getUserProfile({
    required CancelToken cancelToken,
  }) async {
    calls.add('getUserProfile');
    lastCancelToken = cancelToken;
    return const Right(null);
  }
}
