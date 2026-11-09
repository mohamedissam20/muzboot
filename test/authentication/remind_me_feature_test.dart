import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/features/refresh_token/domain/entity/refresh_token_result_entity.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/check_and_get_user_data_repository_abstraction.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_case/refresh_token_use_case.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remember_me_local_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/remember_me_persistence_entity.dart';
import 'package:shopping/user/features/authentication/remind_me/controller/remind_me_cubit.dart';
import 'package:shopping/user/features/authentication/remind_me/controller/remind_me_states.dart';
import 'package:shopping/user/features/authentication/remind_me/screen/remind_me_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<RememberMePersistenceEntity> persistRememberMePreference({
    required bool rememberMe,
    required String refreshToken,
    required SecureStorageHelper secureStorageHelper,
    required CacheHelper cacheHelper,
  }) {
    return RememberMeLocalDataSourceImplementation(
      secureStorageHelper: secureStorageHelper,
      cacheHelper: cacheHelper,
    ).persistPreference(rememberMe: rememberMe, refreshToken: refreshToken);
  }

  group('Remember-me persistence', () {
    test(
      'stores the refresh token and auto-login marker when enabled',
      () async {
        final secureStorage = _FakeSecureStorage();
        final cache = await _FakeCacheHelper.create();

        final result = await persistRememberMePreference(
          rememberMe: true,
          refreshToken: 'new-refresh-token',
          secureStorageHelper: secureStorage,
          cacheHelper: cache,
        );

        expect(result.automaticLoginEnabled, isTrue);
        expect(result.failures, isEmpty);
        expect(secureStorage.values['refresh_token'], 'new-refresh-token');
        expect(cache.values['isLoggedIn'], isTrue);
      },
    );

    test(
      'does not auto-login with an old token when unchecking fails',
      () async {
        final secureStorage = _FakeSecureStorage()
          ..values['refresh_token'] = 'old-account-token'
          ..removeFailure = const UnknownFailure(
            message: 'secure delete failed',
          );
        final cache = await _FakeCacheHelper.create();

        final result = await persistRememberMePreference(
          rememberMe: false,
          refreshToken: 'new-account-token',
          secureStorageHelper: secureStorage,
          cacheHelper: cache,
        );

        expect(result.automaticLoginEnabled, isFalse);
        expect(result.failures, hasLength(1));
        expect(cache.values['isLoggedIn'], isFalse);
        expect(secureStorage.values['refresh_token'], 'old-account-token');
      },
    );

    test(
      'removes the old token and disables automatic login when unchecked',
      () async {
        final secureStorage = _FakeSecureStorage()
          ..values['refresh_token'] = 'old-account-token';
        final cache = await _FakeCacheHelper.create();

        final result = await persistRememberMePreference(
          rememberMe: false,
          refreshToken: 'new-account-token',
          secureStorageHelper: secureStorage,
          cacheHelper: cache,
        );

        expect(result.automaticLoginEnabled, isFalse);
        expect(result.failures, isEmpty);
        expect(secureStorage.values, isEmpty);
        expect(cache.values['isLoggedIn'], isFalse);
      },
    );

    test('clears a previous token if saving the new one fails', () async {
      final secureStorage = _FakeSecureStorage()
        ..values['refresh_token'] = 'old-account-token'
        ..saveFailure = const UnknownFailure(message: 'secure write failed');
      final cache = await _FakeCacheHelper.create();

      final result = await persistRememberMePreference(
        rememberMe: true,
        refreshToken: 'new-account-token',
        secureStorageHelper: secureStorage,
        cacheHelper: cache,
      );

      expect(result.automaticLoginEnabled, isFalse);
      expect(result.failures, hasLength(1));
      expect(secureStorage.values, isEmpty);
      expect(cache.values['isLoggedIn'], isFalse);
    });

    test('reports failure to persist the auto-login marker', () async {
      final secureStorage = _FakeSecureStorage();
      final cache = await _FakeCacheHelper.create();
      cache.saveFailure = const UnknownFailure(message: 'cache write failed');

      final result = await persistRememberMePreference(
        rememberMe: true,
        refreshToken: 'new-refresh-token',
        secureStorageHelper: secureStorage,
        cacheHelper: cache,
      );

      expect(result.automaticLoginEnabled, isFalse);
      expect(result.failures, hasLength(1));
      expect(secureStorage.values['refresh_token'], 'new-refresh-token');
    });
  });

  group('RemindMe recoverable failures', () {
    test('a missing saved token routes back to registration', () async {
      final storage = _FakeSecureStorage()
        ..readResult = Left(
          const CacheKeyNotFoundFailure(
            key: 'refresh_token',
            rawError: 'missing',
            stackTrace: null,
          ),
        );
      final cache = await _FakeCacheHelper.create();
      final cubit = _createCubit(
        secureStorage: storage,
        cache: cache,
        refreshResult: Left(const UnknownFailure()),
      );

      await cubit.getUserData(userData: null);

      expect(cubit.state, isA<FailureState>());
      expect((cubit.state as FailureState).shouldGoToLogin, isTrue);
      expect(cubit.state.startLoading, isFalse);
      await cubit.close();
    });

    test(
      'an invalid refresh token clears the saved session and routes to login',
      () async {
        final storage = _FakeSecureStorage()
          ..values['refresh_token'] = 'revoked-token';
        final cache = await _FakeCacheHelper.create();
        cache.values['isLoggedIn'] = true;
        final cubit = _createCubit(
          secureStorage: storage,
          cache: cache,
          refreshResult: const Left(
            RefreshTokenInvalidFailure(rawError: 'revoked', stackTrace: null),
          ),
        );

        await cubit.getUserData(userData: null);

        expect((cubit.state as FailureState).shouldGoToLogin, isTrue);
        expect(storage.values, isEmpty);
        expect(cache.values, isEmpty);
        expect(AppConstants.accessToken, isNull);
        expect(AppConstants.refreshToken, isNull);
        await cubit.close();
      },
    );

    test('loads the saved user and persists a rotated token', () async {
      final storage = _FakeSecureStorage()
        ..values['refresh_token'] = 'old-refresh-token';
      final cache = await _FakeCacheHelper.create();
      final userDataRepository = _FakeUserDataRepository(
        userResult: Right(_user()),
        likesResult: const Right([
          ProductAddressHeadersEntity(
            productPartition: 'partition',
            productBrand: 'brand',
            productCategory: 'category',
            productId: 'product-1',
          ),
        ]),
      );
      final cubit = RemindMeCubit(
        refreshTokenUseCase: RefreshTokenUseCase(
          repoAbstraction: _FakeRefreshRepository(
            const Right(
              RefreshTokenResultEntity(
                accessToken: 'access-token',
                userId: 'user-1',
                refreshToken: 'rotated-refresh-token',
              ),
            ),
          ),
        ),
        getUserUseCase: GetUserUseCase(repoAbstraction: userDataRepository),
        getLikesUseCase: GetLikesUseCase(repoAbstraction: userDataRepository),
        secureStorageHelper: storage,
        cacheHelper: cache,
      );

      await cubit.getUserData(userData: null);

      expect(cubit.state, isNot(isA<FailureState>()));
      expect(cubit.state.startLoading, isFalse);
      expect(cubit.name, 'Ada Lovelace');
      expect(cubit.navigationUserDataEntity?.likes, hasLength(1));
      expect(storage.values['refresh_token'], 'rotated-refresh-token');
      expect(AppConstants.accessToken, 'access-token');
      await cubit.close();
      AppConstants.accessToken = null;
      AppConstants.refreshToken = null;
    });

    test('shows a storage error as a retryable, non-loading state', () async {
      final storage = _FakeSecureStorage()
        ..readResult = Left(
          const UnknownFailure(message: 'storage unavailable'),
        );
      final cache = await _FakeCacheHelper.create();
      final cubit = _createCubit(
        secureStorage: storage,
        cache: cache,
        refreshResult: Left(const UnknownFailure()),
      );

      await cubit.getUserData(userData: null);

      expect(cubit.state, isA<FailureState>());
      final state = cubit.state as FailureState;
      expect(state.startLoading, isFalse);
      expect(state.failure.message, 'storage unavailable');
      expect(state.shouldGoToLogin, isFalse);
      await cubit.close();
    });

    testWidgets('renders the error and a working retry control', (
      tester,
    ) async {
      final storage = _FakeSecureStorage()
        ..readResult = Left(
          const UnknownFailure(message: 'storage unavailable'),
        );
      final cache = await _FakeCacheHelper.create();
      final cubit = _createCubit(
        secureStorage: storage,
        cache: cache,
        refreshResult: Left(const UnknownFailure()),
      );

      await cubit.getUserData(userData: null);
      await tester.pumpWidget(_remindMeScreen(cubit));
      await tester.pump();

      expect(find.text('storage unavailable'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(storage.readCount, 1);

      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(storage.readCount, 2);

      expect(find.text('storage unavailable'), findsOneWidget);
      await cubit.close();
    });

    test('preserves the saved account if token deletion fails', () async {
      final storage = _FakeSecureStorage()
        ..values['refresh_token'] = 'saved-token'
        ..removeFailure = const UnknownFailure(message: 'secure delete failed');
      final cache = await _FakeCacheHelper.create();
      cache.values['isLoggedIn'] = true;
      final cubit = _createCubit(
        secureStorage: storage,
        cache: cache,
        refreshResult: Left(const UnknownFailure()),
      );

      final result = await cubit.removeSavedAccount();

      expect(result.savedAccountRemoved, isFalse);
      expect(result.sessionCleanupFailure, isNull);
      expect(storage.values['refresh_token'], 'saved-token');
      expect(cache.values['isLoggedIn'], isTrue);
      await cubit.close();
    });

    test('reports cache cleanup failure after deleting the token', () async {
      final storage = _FakeSecureStorage()
        ..values['refresh_token'] = 'saved-token';
      final cache = await _FakeCacheHelper.create();
      cache.removeFailure = const UnknownFailure(
        message: 'cache delete failed',
      );
      final cubit = _createCubit(
        secureStorage: storage,
        cache: cache,
        refreshResult: Left(const UnknownFailure()),
      );

      final result = await cubit.removeSavedAccount();

      expect(result.savedAccountRemoved, isTrue);
      expect(result.sessionCleanupFailure?.message, 'cache delete failed');
      expect(storage.values, isEmpty);
      await cubit.close();
    });

    test(
      'keeps the saved account available after a refresh network error',
      () async {
        final storage = _FakeSecureStorage()
          ..values['refresh_token'] = 'refresh-token';
        final cache = await _FakeCacheHelper.create();
        final cubit = _createCubit(
          secureStorage: storage,
          cache: cache,
          refreshResult: Left(
            const UnknownFailure(message: 'network unavailable'),
          ),
        );

        await cubit.getUserData(userData: null);

        expect(cubit.state, isA<FailureState>());
        final state = cubit.state as FailureState;
        expect(state.startLoading, isFalse);
        expect(state.failure.message, 'network unavailable');
        expect(state.shouldGoToLogin, isFalse);
        expect(storage.values['refresh_token'], 'refresh-token');
        await cubit.close();
      },
    );
  });
}

Widget _remindMeScreen(RemindMeCubit cubit) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    home: BlocProvider.value(
      value: cubit,
      child: const RemindMeScreen(userDataEntity: null),
    ),
  ),
);

RemindMeCubit _createCubit({
  required _FakeSecureStorage secureStorage,
  required _FakeCacheHelper cache,
  required Either<Failure, RefreshTokenResultEntity> refreshResult,
}) {
  return RemindMeCubit(
    refreshTokenUseCase: RefreshTokenUseCase(
      repoAbstraction: _FakeRefreshRepository(refreshResult),
    ),
    getUserUseCase: GetUserUseCase(repoAbstraction: _FakeUserDataRepository()),
    getLikesUseCase: GetLikesUseCase(
      repoAbstraction: _FakeUserDataRepository(),
    ),
    secureStorageHelper: secureStorage,
    cacheHelper: cache,
  );
}

class _FakeSecureStorage extends SecureStorageHelper {
  _FakeSecureStorage() : super(flutterSecureStorage: FlutterSecureStorage());

  final Map<String, String> values = {};
  Either<Failure, String> readResult = const Left(
    UnknownFailure(message: 'refresh token missing'),
  );
  Failure? saveFailure;
  Failure? removeFailure;
  int readCount = 0;

  @override
  Future<Either<Failure, String>> getData({required String key}) async {
    readCount++;
    if (values.containsKey(key)) return Right(values[key]!);
    return readResult;
  }

  @override
  Future<Either<Failure, Unit>> saveData({
    required String key,
    required dynamic value,
  }) async {
    if (saveFailure case final failure?) return Left(failure);
    values[key] = value.toString();
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> removeData({required String key}) async {
    if (removeFailure case final failure?) return Left(failure);
    values.remove(key);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, bool>> containsKey({required String key}) async =>
      Right(values.containsKey(key));
}

class _FakeCacheHelper extends CacheHelper {
  _FakeCacheHelper({required super.sharedPreferences});

  static Future<_FakeCacheHelper> create() async {
    SharedPreferences.setMockInitialValues({});
    return _FakeCacheHelper(
      sharedPreferences: await SharedPreferences.getInstance(),
    );
  }

  final Map<String, dynamic> values = {};
  Failure? saveFailure;
  Failure? removeFailure;

  @override
  Future<Either<Failure, Unit>> saveData({
    required String key,
    required dynamic value,
  }) async {
    if (saveFailure case final failure?) return Left(failure);
    values[key] = value;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> removeData({required String key}) async {
    if (removeFailure case final failure?) return Left(failure);
    values.remove(key);
    return const Right(unit);
  }
}

class _FakeRefreshRepository implements RefreshTokenDataRepositoryAbstraction {
  const _FakeRefreshRepository(this.result);

  final Either<Failure, RefreshTokenResultEntity> result;

  @override
  Future<Either<Failure, RefreshTokenResultEntity>> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async => result;
}

class _FakeUserDataRepository implements GetUserDataRepositoryAbstraction {
  final Either<Failure, UserEntity>? userResult;
  final Either<Failure, List<ProductAddressHeadersEntity>>? likesResult;

  const _FakeUserDataRepository({this.userResult, this.likesResult});

  @override
  Future<Either<Failure, List<ProductAddressHeadersEntity>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async =>
      likesResult ??
      (throw UnimplementedError('getLikes should not be called'));

  @override
  Future<Either<Failure, UserEntity>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async =>
      userResult ?? (throw UnimplementedError('getUser should not be called'));
}

UserEntity _user() => const UserEntity(
  firstname: 'Ada',
  lastname: 'Lovelace',
  phone: '+201000000000',
  email: 'ada@example.com',
  lat: null,
  lng: null,
  id: 'user-1',
  writtenLocation: 'Cairo',
  image: null,
  pin: null,
  countryKey: 'EG',
  countryCode: '+20',
);
