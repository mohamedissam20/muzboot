import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/gender_type.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/location_entity.dart';
import 'package:shopping/user/features/basic_info/domain/repository_abstraction/basic_info_repository_abstraction.dart';
import 'package:shopping/user/features/basic_info/domain/use_cases/save_basic_info_use_case.dart';
import 'package:shopping/user/features/at_least_one_location/domain/repository_abstraction/at_least_one_location_repository_abstraction.dart';
import 'package:shopping/user/features/at_least_one_location/domain/use_cases/save_location_use_case.dart';
import 'package:shopping/user/features/at_least_one_location/domain/use_cases/skip_location_use_case.dart';
import 'package:shopping/user/features/at_least_one_location/domain/use_cases/get_selected_place_draft_use_case.dart';
import 'package:shopping/user/features/at_least_one_location/domain/use_cases/save_selected_place_draft_use_case.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/features/at_least_one_location/presentation/controller/at_least_one_location_cubit.dart';
import 'package:shopping/user/features/at_least_one_location/presentation/controller/at_least_one_location_states.dart';
import 'package:shopping/user/features/basic_info/presentation/controller/basic_info_cubit.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/remote_preferences_entity.dart';

void main() {
  test(
    'location step validates selection and saves the named map result',
    () async {
      final AtLeastOneLocationRepositoryFake repository =
          AtLeastOneLocationRepositoryFake();
      final AtLeastOneLocationCubit cubit = createLocationCubit(repository);
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });

      await cubit.save();
      expect(cubit.state.errorMessage, 'Choose a location on the map.');
      expect(repository.calls, isEmpty);

      await cubit.selectLocation(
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
      expect(repository.calls, <String>['saveSelectedPlace', 'saveLocation']);
      expect(repository.savedLatitude, 30.1);
      expect(repository.savedLongitude, 31.2);
      expect(repository.savedName, 'Home');
      expect(repository.savedWritten, 'Cairo, Egypt');
    },
  );

  test('location skip failure stays on the step', () async {
    final AtLeastOneLocationRepositoryFake repository =
        AtLeastOneLocationRepositoryFake()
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

BasicInfoCubit createBasicInfoCubit(BasicInfoRepositoryFake repository) {
  return BasicInfoCubit(
    authenticationUserEntity: const AuthenticationUserEntity(id: 'user'),
    firstnameCubit: NameFormFieldCubit(),
    lastnameCubit: NameFormFieldCubit(),
    saveBasicInfoUseCase: SaveBasicInfoUseCase(
      basicInfoRepositoryAbstraction: repository,
    ),
  );
}

class BasicInfoRepositoryFake implements BasicInfoRepositoryAbstraction {
  final List<String> calls = <String>[];

  @override
  Future<Either<Failure, Unit>> saveBasicInfo({
    required String firstname,
    required String lastname,
    required int age,
    required GenderType gender,
    required CancelToken cancelToken,
  }) async {
    calls.add('saveBasicInfo');
    return const Right(unit);
  }
}

AtLeastOneLocationCubit createLocationCubit(
  AtLeastOneLocationRepositoryFake repository,
) {
  return AtLeastOneLocationCubit(
    authenticationUserEntity: const AuthenticationUserEntity(
      id: 'user',
      remotePreferences: RemotePreferencesEntity(basicInfoSkipped: true),
    ),
    saveLocationUseCase: SaveLocationUseCase(
      atLeastOneLocationRepositoryAbstraction: repository,
    ),
    skipLocationUseCase: SkipLocationUseCase(
      atLeastOneLocationRepositoryAbstraction: repository,
    ),
    getSelectedPlaceDraftUseCase: GetSelectedPlaceDraftUseCase(
      atLeastOneLocationRepositoryAbstraction: repository,
    ),
    saveSelectedPlaceDraftUseCase: SaveSelectedPlaceDraftUseCase(
      atLeastOneLocationRepositoryAbstraction: repository,
    ),
  );
}

class AtLeastOneLocationRepositoryFake
    implements AtLeastOneLocationRepositoryAbstraction {
  final List<String> calls = <String>[];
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
  @override
  Future<Either<Failure, LocationEntity>> saveLocation({
    required String accountId,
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
    required String accountId,
    required CancelToken cancelToken,
  }) async {
    calls.add('skipLocation');
    lastCancelToken = cancelToken;
    return skipLocationResult;
  }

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
    calls.add('saveSelectedPlace');
    return const Right(unit);
  }
}
