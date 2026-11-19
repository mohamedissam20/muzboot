import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_implementation.dart';
import 'package:shopping/user/core/features/refresh_tokens/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/refresh_tokens/data/repository_implementation/refresh_tokens_repository_implementation.dart';
import 'package:shopping/user/features/authentication/session_management/data/repository_implementation/session_management_repository_implementation.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/activate_saved_account_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/clear_invalid_session_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/remove_saved_account_use_case.dart';
import 'package:shopping/user/features/authentication/remember_me/feature.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Either<Failure, Unit>> persistRememberMePreference({
    required bool rememberMe,
    required String refreshToken,
    required SecureStorageHelper secureStorageHelper,
    required CacheHelper cacheHelper,
  }) {
    final LocalDataSourceImplementation localDataSource =
        LocalDataSourceImplementation(
          cacheHelper: cacheHelper,
          secureStorageHelper: secureStorageHelper,
        );
    final SessionManagementRepositoryImplementation repository =
        SessionManagementRepositoryImplementation(
          localDataSourceAbstraction: localDataSource,
        );
    return repository.persistSession(
      rememberMe: rememberMe,
      refreshToken: refreshToken,
      accessToken: 'test-access-token',
    );
  }

  group('Remember Me persistence', () {
    test(
      'stores the refresh token, Remember Me choice, and active session when enabled',
      () async {
        final FakeSecureStorage secureStorage = FakeSecureStorage();
        final FakeCacheHelper cache = await FakeCacheHelper.create();

        final Either<Failure, Unit> result = await persistRememberMePreference(
          rememberMe: true,
          refreshToken: 'new-refresh-token',
          secureStorageHelper: secureStorage,
          cacheHelper: cache,
        );

        expect(result.isRight(), isTrue);
        expect(secureStorage.values['refresh_token'], 'new-refresh-token');
        expect(
          secureStorage.values['remembered_refresh_token'],
          'new-refresh-token',
        );
        expect(cache.values['wasRememberMe'], isTrue);
        expect(cache.values['isLoggedIn'], isTrue);
      },
    );

    test(
      'stores the refresh token and false Remember Me choice when disabled',
      () async {
        final FakeSecureStorage secureStorage = FakeSecureStorage()
          ..values['refresh_token'] = 'old-account-token';
        final FakeCacheHelper cache = await FakeCacheHelper.create();

        final Either<Failure, Unit> result = await persistRememberMePreference(
          rememberMe: false,
          refreshToken: 'new-account-token',
          secureStorageHelper: secureStorage,
          cacheHelper: cache,
        );

        expect(result.isRight(), isTrue);
        expect(secureStorage.values['refresh_token'], 'new-account-token');
        expect(secureStorage.values['remembered_refresh_token'], isNull);
        expect(cache.values['wasRememberMe'], isFalse);
        expect(cache.values['isLoggedIn'], isTrue);
      },
    );

    test(
      'rejects Remember Me when saving the token fails without deleting old data',
      () async {
        final FakeSecureStorage secureStorage = FakeSecureStorage()
          ..values['refresh_token'] = 'old-account-token'
          ..saveFailure = const UnknownFailure(message: 'secure write failed');
        final FakeCacheHelper cache = await FakeCacheHelper.create();

        final Either<Failure, Unit> result = await persistRememberMePreference(
          rememberMe: true,
          refreshToken: 'new-account-token',
          secureStorageHelper: secureStorage,
          cacheHelper: cache,
        );

        expect(result.isLeft(), isTrue);
        expect(secureStorage.values['refresh_token'], 'old-account-token');
        expect(cache.values, isEmpty);
      },
    );

    test(
      'rejects Remember Me when saving the active-session marker fails',
      () async {
        final FakeSecureStorage secureStorage = FakeSecureStorage();
        final FakeCacheHelper cache = await FakeCacheHelper.create();
        cache.saveFailure = const UnknownFailure(message: 'cache write failed');
        cache.saveFailureKey = 'isLoggedIn';

        final Either<Failure, Unit> result = await persistRememberMePreference(
          rememberMe: true,
          refreshToken: 'new-refresh-token',
          secureStorageHelper: secureStorage,
          cacheHelper: cache,
        );

        expect(result.isLeft(), isTrue);
        expect(secureStorage.values['refresh_token'], 'new-refresh-token');
        expect(cache.values['wasRememberMe'], isTrue);
        expect(cache.values.containsKey('isLoggedIn'), isFalse);
      },
    );

    test(
      'rejects Remember Me off when writing the active-session marker fails',
      () async {
        final FakeSecureStorage secureStorage = FakeSecureStorage()
          ..values['refresh_token'] = 'old-account-token';
        final FakeCacheHelper cache = await FakeCacheHelper.create();
        cache.saveFailure = const UnknownFailure(message: 'cache write failed');
        cache.saveFailureKey = 'isLoggedIn';

        final Either<Failure, Unit> result = await persistRememberMePreference(
          rememberMe: false,
          refreshToken: 'unused-refresh-token',
          secureStorageHelper: secureStorage,
          cacheHelper: cache,
        );

        expect(result.isLeft(), isTrue);
        expect(secureStorage.values['refresh_token'], 'unused-refresh-token');
        expect(cache.values['wasRememberMe'], isFalse);
        expect(cache.values.containsKey('isLoggedIn'), isFalse);
      },
    );
  });

  group('Remember Me recoverable failures', () {
    test('a missing saved token routes back to registration', () async {
      final FakeSecureStorage storage = FakeSecureStorage()
        ..readResult = Left(
          const CacheKeyNotFoundFailure(
            key: 'remembered_refresh_token',
            rawError: 'missing',
            stackTrace: null,
          ),
        );
      final FakeCacheHelper cache = await FakeCacheHelper.create();
      final RememberMeCubit cubit = createCubit(
        secureStorage: storage,
        cache: cache,
        refreshResult: Left(const UnknownFailure()),
      );

      await cubit.getUserData(userData: null);

      expect(cubit.state, isA<RememberMeFailureState>());
      expect((cubit.state as RememberMeFailureState).shouldGoToLogin, isTrue);
      expect(cubit.state.startLoading, isFalse);
      await cubit.close();
    });

    test(
      'keeps an invalid saved token until the user removes the account',
      () async {
        final FakeSecureStorage storage = FakeSecureStorage()
          ..values['refresh_token'] = 'revoked-token';
        final FakeCacheHelper cache = await FakeCacheHelper.create();
        cache.values['isLoggedIn'] = true;
        cache.values['wasRememberMe'] = true;
        final RememberMeCubit cubit = createCubit(
          secureStorage: storage,
          cache: cache,
          refreshResult: const Left(
            RefreshTokenInvalidFailure(rawError: 'revoked', stackTrace: null),
          ),
        );

        await cubit.getUserData(userData: null);

        expect(
          (cubit.state as RememberMeFailureState).shouldGoToLogin,
          isFalse,
        );
        expect(storage.values['remembered_refresh_token'], 'revoked-token');
        expect(storage.values.containsKey('refresh_token'), isFalse);
        expect(cache.values['isLoggedIn'], isFalse);
        expect(cache.values['wasRememberMe'], isTrue);
        expect(AppConstants.accessToken, isNull);
        expect(AppConstants.refreshToken, isNull);
        await cubit.close();
      },
    );

    test('loads the saved user and persists a rotated token', () async {
      final FakeSecureStorage storage = FakeSecureStorage()
        ..values['refresh_token'] = 'old-refresh-token';
      final FakeCacheHelper cache = await FakeCacheHelper.create();
      cache.values['wasRememberMe'] = true;
      final FakeUserDataRepository userDataRepository = FakeUserDataRepository(
        userResult: Right(createUser()),
        likesResult: const Right([
          ProductAddressHeadersEntity(
            productPartition: 'partition',
            productBrand: 'brand',
            productCategory: 'category',
            productId: 'product-1',
          ),
        ]),
      );
      final RememberMeCubit cubit = createCubit(
        secureStorage: storage,
        cache: cache,
        refreshResult: const Right(
          SessionRefreshResultEntity(
            accessToken: 'access-token',
            userId: 'user-1',
            refreshToken: 'rotated-refresh-token',
          ),
        ),
        userDataRepository: userDataRepository,
      );

      await cubit.getUserData(userData: null);

      expect(cubit.state, isNot(isA<RememberMeFailureState>()));
      expect(cubit.state.startLoading, isFalse);
      expect(cubit.state.userDataEntity?.userEntity.firstname, 'Ada');
      expect(cubit.state.userDataEntity?.likes, hasLength(1));
      expect(
        storage.values['remembered_refresh_token'],
        'rotated-refresh-token',
      );
      expect(AppConstants.accessToken, 'access-token');
      await cubit.close();
      AppConstants.accessToken = null;
      AppConstants.refreshToken = null;
    });

    test('shows a storage error as a retryable, non-loading state', () async {
      final FakeSecureStorage storage = FakeSecureStorage()
        ..readResult = Left(
          const UnknownFailure(message: 'storage unavailable'),
        );
      final FakeCacheHelper cache = await FakeCacheHelper.create();
      final RememberMeCubit cubit = createCubit(
        secureStorage: storage,
        cache: cache,
        refreshResult: Left(const UnknownFailure()),
      );

      await cubit.getUserData(userData: null);

      expect(cubit.state, isA<RememberMeFailureState>());
      final RememberMeFailureState state =
          cubit.state as RememberMeFailureState;
      expect(state.startLoading, isFalse);
      expect(state.failure.message, 'storage unavailable');
      expect(state.shouldGoToLogin, isFalse);
      await cubit.close();
    });

    testWidgets('renders the error and a working retry control', (
      tester,
    ) async {
      final FakeSecureStorage storage = FakeSecureStorage()
        ..readResult = Left(
          const UnknownFailure(message: 'storage unavailable'),
        );
      final FakeCacheHelper cache = await FakeCacheHelper.create();
      final RememberMeCubit cubit = createCubit(
        secureStorage: storage,
        cache: cache,
        refreshResult: Left(const UnknownFailure()),
      );

      await cubit.getUserData(userData: null);
      await tester.pumpWidget(rememberMeScreen(cubit));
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

    test('keeps the saved account if token deletion fails', () async {
      final FakeSecureStorage storage = FakeSecureStorage()
        ..values['remembered_refresh_token'] = 'saved-token'
        ..removeFailure = const UnknownFailure(message: 'secure delete failed');
      final FakeCacheHelper cache = await FakeCacheHelper.create();
      cache.values['isLoggedIn'] = true;
      final RememberMeCubit cubit = createCubit(
        secureStorage: storage,
        cache: cache,
        refreshResult: Left(const UnknownFailure()),
      );

      final RemoveSavedAccountResultEntity result = await cubit
          .removeSavedAccount();

      expect(result.savedAccountRemoved, isFalse);
      expect(result.sessionCleanupFailure, isNull);
      expect(storage.values['remembered_refresh_token'], 'saved-token');
      expect(cache.values['isLoggedIn'], isFalse);
      await cubit.close();
    });

    test('does not delete the token if session cleanup fails', () async {
      final FakeSecureStorage storage = FakeSecureStorage()
        ..values['remembered_refresh_token'] = 'saved-token';
      final FakeCacheHelper cache = await FakeCacheHelper.create();
      cache.saveFailure = const UnknownFailure(message: 'cache delete failed');
      cache.saveFailureKey = 'isLoggedIn';
      final RememberMeCubit cubit = createCubit(
        secureStorage: storage,
        cache: cache,
        refreshResult: Left(const UnknownFailure()),
      );

      final RemoveSavedAccountResultEntity result = await cubit
          .removeSavedAccount();

      expect(result.savedAccountRemoved, isFalse);
      expect(result.sessionCleanupFailure?.message, 'cache delete failed');
      expect(storage.values['remembered_refresh_token'], 'saved-token');
      await cubit.close();
    });

    test(
      'keeps the saved account available after a refresh network error',
      () async {
        final FakeSecureStorage storage = FakeSecureStorage()
          ..values['refresh_token'] = 'refresh-token';
        final FakeCacheHelper cache = await FakeCacheHelper.create();
        cache.values['wasRememberMe'] = true;
        final RememberMeCubit cubit = createCubit(
          secureStorage: storage,
          cache: cache,
          refreshResult: Left(
            const UnknownFailure(message: 'network unavailable'),
          ),
        );

        await cubit.getUserData(userData: null);

        expect(cubit.state, isA<RememberMeFailureState>());
        final RememberMeFailureState state =
            cubit.state as RememberMeFailureState;
        expect(state.startLoading, isFalse);
        expect(state.failure.message, 'network unavailable');
        expect(state.shouldGoToLogin, isFalse);
        expect(storage.values['remembered_refresh_token'], 'refresh-token');
        await cubit.close();
      },
    );
  });
}

Widget rememberMeScreen(RememberMeCubit cubit) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    home: BlocProvider.value(value: cubit, child: const RememberMeScreen()),
  ),
);

RememberMeCubit createCubit({
  required FakeSecureStorage secureStorage,
  required FakeCacheHelper cache,
  required Either<Failure, SessionRefreshResultEntity> refreshResult,
  GetUserDataRepositoryAbstraction? userDataRepository,
}) {
  final SessionManagementRepositoryAbstraction sessionRepository =
      SessionManagementRepositoryImplementation(
        localDataSourceAbstraction: LocalDataSourceImplementation(
          cacheHelper: cache,
          secureStorageHelper: secureStorage,
        ),
      );
  final RefreshRememberedSessionUseCase refreshRememberedSessionUseCase =
      RefreshRememberedSessionUseCase(
        refreshTokensRepositoryAbstraction:
            RefreshTokensRepositoryImplementation(
              remoteDataSourceAbstraction: FakeRefreshRepository(refreshResult),
            ),
        sessionManagementRepositoryAbstraction: sessionRepository,
      );
  return RememberMeCubit(
    loadRememberedAccountUseCase: LoadRememberedAccountUseCase(
      refreshRememberedSessionUseCase: refreshRememberedSessionUseCase,
      getUserDataRepositoryAbstraction:
          userDataRepository ?? FakeUserDataRepository(),
    ),
    activateSavedAccountUseCase: ActivateSavedAccountUseCase(
      sessionManagementRepositoryAbstraction: sessionRepository,
    ),
    removeSavedAccountUseCase: RemoveSavedAccountUseCase(
      sessionManagementRepositoryAbstraction: sessionRepository,
    ),
    clearInvalidSessionUseCase: ClearInvalidSessionUseCase(
      sessionManagementRepositoryAbstraction: sessionRepository,
    ),
  );
}

class FakeSecureStorage extends SecureStorageHelper {
  FakeSecureStorage() : super(flutterSecureStorage: FlutterSecureStorage());

  final Map<String, String> values = {};
  Either<Failure, String> readResult = const Left(
    CacheKeyNotFoundFailure(
      key: 'remembered_refresh_token',
      rawError: 'missing',
      stackTrace: null,
    ),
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
    if (saveFailure case final Failure failure?) return Left(failure);
    values[key] = value.toString();
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> removeData({required String key}) async {
    if (removeFailure case final Failure failure?) return Left(failure);
    values.remove(key);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, bool>> containsKey({required String key}) async =>
      Right(values.containsKey(key));
}

class FakeCacheHelper extends CacheHelper {
  FakeCacheHelper({required super.sharedPreferences});

  static Future<FakeCacheHelper> create() async {
    SharedPreferences.setMockInitialValues({});
    return FakeCacheHelper(
      sharedPreferences: await SharedPreferences.getInstance(),
    );
  }

  final Map<String, dynamic> values = {};
  Failure? saveFailure;
  String? saveFailureKey;
  Failure? removeFailure;

  @override
  Either<Failure, dynamic> getData({required String key}) {
    if (values.containsKey(key)) return Right(values[key]);
    return Left(
      CacheKeyNotFoundFailure(
        key: key,
        rawError: 'missing',
        stackTrace: StackTrace.current,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> saveData({
    required String key,
    required dynamic value,
  }) async {
    if (saveFailure case final Failure failure?) {
      if (saveFailureKey == null || saveFailureKey == key) return Left(failure);
    }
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

class FakeRefreshRepository implements RemoteDataSourceAbstraction {
  const FakeRefreshRepository(this.result);

  final Either<Failure, SessionRefreshResultEntity> result;

  @override
  Future<Either<Failure, Response>> refreshSession({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a refresh failure'),
        ),
      );
    }
    final SessionRefreshResultEntity refreshedSession = result.getOrElse(
      () => throw StateError('Expected refreshed session data'),
    );
    return Right(
      Response<dynamic>(
        requestOptions: RequestOptions(path: '/v1/token'),
        data: <String, dynamic>{
          'access_token': refreshedSession.accessToken,
          'user_id': refreshedSession.userId,
          if (refreshedSession.refreshToken != null)
            'refresh_token': refreshedSession.refreshToken,
        },
      ),
    );
  }
}

class FakeUserDataRepository implements GetUserDataRepositoryAbstraction {
  final Either<Failure, UserEntity>? userResult;
  final Either<Failure, List<ProductAddressHeadersEntity>>? likesResult;

  const FakeUserDataRepository({this.userResult, this.likesResult});

  @override
  Future<Either<Failure, UserDataEntity>> getUserData({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, UserEntity>? userResult = this.userResult;
    if (userResult == null) {
      return Left(UnknownFailure(message: 'User data result was not set'));
    }
    if (userResult.isLeft()) {
      return Left(
        userResult.swap().getOrElse(
          () => throw StateError('Expected a user-data failure'),
        ),
      );
    }

    final Either<Failure, List<ProductAddressHeadersEntity>>? likesResult =
        this.likesResult;
    if (likesResult == null) {
      return Left(UnknownFailure(message: 'Likes result was not set'));
    }
    if (likesResult.isLeft()) {
      return Left(
        likesResult.swap().getOrElse(
          () => throw StateError('Expected a favorites failure'),
        ),
      );
    }

    return Right(
      UserDataEntity(
        userEntity: userResult.getOrElse(
          () => throw StateError('Expected user data'),
        ),
        likes: likesResult.getOrElse(
          () => throw StateError('Expected favorites data'),
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, UserEntity>> getUserProfile({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async =>
      userResult ?? Left(UnknownFailure(message: 'Profile result was not set'));
}

UserEntity createUser() => const UserEntity(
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
