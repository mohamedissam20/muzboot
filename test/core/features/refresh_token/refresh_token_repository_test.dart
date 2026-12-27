import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_transport_failures.dart';
import 'package:shopping/user/core/features/refresh_token/data/repository_implementation/refresh_token_repository_implementation.dart';
import 'package:shopping/user/core/features/refresh_token/domain/failures/refresh_token_failures.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/refresh_token_repository_abstraction.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';

import 'refresh_token_test_fakes.dart';

void main() {
  late RefreshTokenLocalDataSourceFake localDataSource;
  late RefreshTokenRemoteDataSourceFake remoteDataSource;
  late FakeRefreshTokenCacheHelper cacheHelper;
  late FakeRefreshTokenSecureStorageHelper secureStorageHelper;
  late RefreshTokenRepositoryAbstraction refreshTokenRepository;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    localDataSource = RefreshTokenLocalDataSourceFake();
    cacheHelper = FakeRefreshTokenCacheHelper(
      sharedPreferences: preferences,
      localDataSource: localDataSource,
    );
    secureStorageHelper = FakeRefreshTokenSecureStorageHelper(
      localDataSource: localDataSource,
    );
    remoteDataSource = RefreshTokenRemoteDataSourceFake();
    refreshTokenRepository = RefreshTokenRepositoryImplementation(
      cacheHelper: cacheHelper,
      secureStorageHelper: secureStorageHelper,
      localDataSourceAbstraction: localDataSource,
      remoteDataSourceAbstraction: remoteDataSource,
    );
  });

  group('current and remembered session refresh', () {
    test('current-session refresh rotates active tokens', () async {
      localDataSource.activeRefreshToken = 'old-active-refresh';
      localDataSource.rememberedRefreshToken = 'different-saved-refresh';
      remoteDataSource.responseResults['refreshSession'] = Right(
        remoteDataSource.response(
          remoteDataSource.sessionJson(
            accessToken: 'new-active-access',
            refreshToken: 'new-active-refresh',
          ),
        ),
      );

      final result = await refreshTokenRepository.refreshCurrentSession(
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(localDataSource.accessToken, 'new-active-access');
      expect(localDataSource.activeRefreshToken, 'new-active-refresh');
      expect(localDataSource.rememberedRefreshToken, 'different-saved-refresh');
    });

    test(
      'current-session refresh keeps an identical saved session token rotated',
      () async {
        localDataSource.activeRefreshToken = 'same-refresh';
        localDataSource.rememberedRefreshToken = 'same-refresh';
        remoteDataSource.responseResults['refreshSession'] = Right(
          remoteDataSource.response(
            remoteDataSource.sessionJson(
              accessToken: 'new-access',
              refreshToken: 'new-refresh',
            ),
          ),
        );

        await refreshTokenRepository.refreshCurrentSession(
          cancelToken: CancelToken(),
        );

        expect(localDataSource.activeRefreshToken, 'new-refresh');
        expect(localDataSource.rememberedRefreshToken, 'new-refresh');
      },
    );

    test('invalid active refresh clears a matching saved session', () async {
      remoteDataSource.responseResults['refreshSession'] = Left(
        const RefreshTokenInvalidFailure(
          rawError: 'refresh_token_not_found',
          stackTrace: null,
        ),
      );
      localDataSource.activeRefreshToken = 'same-refresh';
      localDataSource.rememberedRefreshToken = 'same-refresh';
      localDataSource.rememberMe = true;

      final Either<Failure, SessionEntity> result = await refreshTokenRepository
          .refreshCurrentSession(cancelToken: CancelToken());

      expect(result.isLeft(), isTrue);
      expect(localDataSource.activeRefreshToken, isNull);
      expect(localDataSource.accessToken, isNull);
      expect(localDataSource.rememberedRefreshToken, isNull);
      expect(localDataSource.rememberMe, isFalse);
    });

    test(
      'invalid active refresh preserves a different saved account',
      () async {
        remoteDataSource.responseResults['refreshSession'] = Left(
          const RefreshTokenInvalidFailure(
            rawError: 'refresh_token_not_found',
            stackTrace: null,
          ),
        );
        localDataSource.activeRefreshToken = 'active-refresh';
        localDataSource.rememberedRefreshToken = 'different-saved-refresh';
        localDataSource.rememberMe = true;

        final Either<Failure, SessionEntity> result =
            await refreshTokenRepository.refreshCurrentSession(
              cancelToken: CancelToken(),
            );

        expect(result.isLeft(), isTrue);
        expect(localDataSource.accessToken, isNull);
        expect(localDataSource.activeRefreshToken, isNull);
        expect(
          localDataSource.rememberedRefreshToken,
          'different-saved-refresh',
        );
        expect(localDataSource.rememberMe, isTrue);
      },
    );

    test(
      'malformed current refresh clears the matching saved account',
      () async {
        localDataSource.activeRefreshToken = 'same-refresh';
        localDataSource.rememberedRefreshToken = 'same-refresh';
        localDataSource.rememberMe = true;
        remoteDataSource.responseResults['refreshSession'] = Right(
          remoteDataSource.response(<String, dynamic>{
            'access_token': 'partial',
          }),
        );

        final Either<Failure, SessionEntity> result =
            await refreshTokenRepository.refreshCurrentSession(
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected invalid response'),
          ),
          isA<InvalidResponseFailure>(),
        );
        expect(localDataSource.accessToken, isNull);
        expect(localDataSource.activeRefreshToken, isNull);
        expect(localDataSource.rememberedRefreshToken, isNull);
        expect(localDataSource.rememberMe, isFalse);
      },
    );

    test(
      'transient current-refresh errors preserve active and remembered tokens',
      () async {
        final Failure failure = refreshTokenTestFailure('network unavailable');
        remoteDataSource.responseResults['refreshSession'] = Left(failure);
        localDataSource.accessToken = 'active-access';
        localDataSource.activeRefreshToken = 'active-refresh';
        localDataSource.rememberedRefreshToken = 'saved-refresh';

        final result = await refreshTokenRepository.refreshCurrentSession(
          cancelToken: CancelToken(),
        );

        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          same(failure),
        );
        expect(localDataSource.accessToken, 'active-access');
        expect(localDataSource.activeRefreshToken, 'active-refresh');
        expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
      },
    );

    test(
      'remembered-session refresh rotates only the saved refresh token',
      () async {
        localDataSource.rememberedRefreshToken = 'old-saved-refresh';
        localDataSource.accessToken = 'other-active-access';
        localDataSource.activeRefreshToken = 'other-active-refresh';
        remoteDataSource.responseResults['refreshSession'] = Right(
          remoteDataSource.response(
            remoteDataSource.sessionJson(
              accessToken: 'remembered-access',
              refreshToken: 'new-saved-refresh',
              userId: 'saved-user',
            ),
          ),
        );

        final result = await refreshTokenRepository.refreshRememberedSession(
          cancelToken: CancelToken(),
        );
        final SessionEntity session = result.getOrElse(
          () => throw StateError('Expected refreshed remembered session'),
        );

        expect(session.accessToken, 'remembered-access');
        expect(session.user.id, 'saved-user');
        expect(localDataSource.rememberedRefreshToken, 'new-saved-refresh');
        expect(localDataSource.accessToken, 'other-active-access');
        expect(localDataSource.activeRefreshToken, 'other-active-refresh');
        expect(localDataSource.loggedIn, isFalse);
      },
    );

    test(
      'expired remembered refresh removes its saved token and marker',
      () async {
        localDataSource.rememberedRefreshToken = 'expired-refresh';
        localDataSource.rememberMe = true;
        remoteDataSource.responseResults['refreshSession'] = Left(
          const RefreshTokenInvalidFailure(
            rawError: 'refresh_token_not_found',
            stackTrace: null,
          ),
        );

        final result = await refreshTokenRepository.refreshRememberedSession(
          cancelToken: CancelToken(),
        );

        expect(result.isLeft(), isTrue);
        expect(localDataSource.rememberedRefreshToken, isNull);
        expect(localDataSource.rememberMe, isFalse);
        expect(localDataSource.accessToken, isNull);
        expect(localDataSource.activeRefreshToken, isNull);
      },
    );

    test(
      'transient remembered refresh errors preserve the saved account',
      () async {
        final Failure failure = refreshTokenTestFailure('network unavailable');
        localDataSource.rememberedRefreshToken = 'saved-refresh';
        localDataSource.rememberMe = true;
        remoteDataSource.responseResults['refreshSession'] = Left(failure);

        final Either<Failure, SessionEntity> result =
            await refreshTokenRepository.refreshRememberedSession(
              cancelToken: CancelToken(),
            );

        expect(
          result.swap().getOrElse(
            () => throw StateError('Expected refresh failure'),
          ),
          same(failure),
        );
        expect(localDataSource.rememberedRefreshToken, 'saved-refresh');
        expect(localDataSource.rememberMe, isTrue);
      },
    );

    test('malformed remembered refresh clears the saved account', () async {
      localDataSource.rememberedRefreshToken = 'saved-refresh';
      localDataSource.rememberMe = true;
      remoteDataSource.responseResults['refreshSession'] = Right(
        remoteDataSource.response(<String, dynamic>{'access_token': 'partial'}),
      );

      final Either<Failure, SessionEntity> result = await refreshTokenRepository
          .refreshRememberedSession(cancelToken: CancelToken());

      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected invalid response'),
        ),
        isA<InvalidResponseFailure>(),
      );
      expect(localDataSource.rememberedRefreshToken, isNull);
      expect(localDataSource.rememberMe, isFalse);
    });
  });
}
