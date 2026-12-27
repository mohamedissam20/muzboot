import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/activate_saved_account_use_case.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_cases/refresh_remembered_session_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/remove_saved_account_use_case.dart';
import 'package:shopping/user/modules/authentication/features/remember_me/controller/remember_me_cubit.dart';
import 'package:shopping/user/modules/authentication/features/remember_me/controller/remember_me_states.dart';

import 'authentication_presentation_test_support.dart';

void main() {
  test('loads the saved session and guards duplicate activation', () async {
    final AuthenticationPresentationRepositoryFake repository =
        AuthenticationPresentationRepositoryFake();
    repository.result = Future<Either<Failure, SessionEntity>>.value(
      Right(authenticationPresentationTestSession()),
    );
    final RememberMeCubit cubit = createRememberMeCubit(repository);
    addTearDown(() async {
      if (!cubit.isClosed) await cubit.close();
    });

    await cubit.loadSavedAccount();
    expect(cubit.state.sessionEntity, authenticationPresentationTestSession());

    final Completer<Either<Failure, AuthenticationUserEntity>> resultCompleter =
        Completer<Either<Failure, AuthenticationUserEntity>>();
    repository.result = resultCompleter.future;
    final Future<void> activation = cubit.activateSavedAccount();
    expect(cubit.state.isAnyActionLoading, isTrue);
    expect(cubit.state.isActivatingSavedAccount, isTrue);
    expect(cubit.state.isLoadingSavedAccount, isFalse);
    expect(cubit.state.isRemovingSavedAccount, isFalse);
    await cubit.activateSavedAccount();
    expect(
      repository.invocations.where(
        (Invocation invocation) =>
            invocation.memberName == #activateSavedAccount,
      ),
      hasLength(1),
    );

    resultCompleter.complete(Right(authenticationPresentationTestUser()));
    await activation;

    expect(cubit.state, isA<NavigateToHomeAfterSavedAccountActivated>());
    expect(
      (cubit.state as NavigateToHomeAfterSavedAccountActivated)
          .authenticationUserEntity
          .id,
      'test-user',
    );
  });

  test(
    'classifies missing and temporary saved-session failures separately',
    () async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      final RememberMeCubit cubit = createRememberMeCubit(repository);
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });

      repository.result = Future<Either<Failure, SessionEntity>>.value(
        Left(
          CacheKeyNotFoundFailure(
            key: 'remembered_refresh_token',
            rawError: StateError('missing saved token'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
      await cubit.loadSavedAccount();
      expect(cubit.state, isA<RememberMeFailureState>());
      expect((cubit.state as RememberMeFailureState).shouldGoToSignIn, isTrue);

      repository.result = Future<Either<Failure, SessionEntity>>.value(
        const Left(UnknownFailure(message: 'network unavailable')),
      );
      await cubit.loadSavedAccount();
      expect(cubit.state, isA<RememberMeFailureState>());
      expect((cubit.state as RememberMeFailureState).shouldGoToSignIn, isFalse);
    },
  );

  test(
    'preserves a completed saved-account removal with a cleanup warning',
    () async {
      const UnknownFailure cleanupFailure = UnknownFailure(
        message: 'active session cleanup was incomplete',
      );
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake()
            ..result =
                Future<Either<Failure, RemoveSavedAccountResultEntity>>.value(
                  const Right(
                    RemoveSavedAccountResultEntity(
                      savedAccountRemoved: true,
                      sessionCleanupFailure: cleanupFailure,
                    ),
                  ),
                );
      final RememberMeCubit cubit = createRememberMeCubit(repository);
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });

      await cubit.removeSavedAccount();

      expect(cubit.state, isA<NavigateToSignInAfterSavedAccountRemoved>());
      expect(
        (cubit.state as NavigateToSignInAfterSavedAccountRemoved)
            .sessionCleanupFailure,
        same(cleanupFailure),
      );
      expect(repository.invocations.single.memberName, #removeSavedAccount);
    },
  );

  test(
    'tracks saved-account removal independently while it is pending',
    () async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      final Completer<Either<Failure, RemoveSavedAccountResultEntity>>
      resultCompleter =
          Completer<Either<Failure, RemoveSavedAccountResultEntity>>();
      repository.methodResults[#removeSavedAccount] = resultCompleter.future;
      final RememberMeCubit cubit = createRememberMeCubit(repository);
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });

      final Future<void> removal = cubit.removeSavedAccount();

      expect(cubit.state.isRemovingSavedAccount, isTrue);
      expect(cubit.state.isActivatingSavedAccount, isFalse);
      expect(cubit.state.isLoadingSavedAccount, isFalse);
      expect(cubit.state.isAnyActionLoading, isTrue);

      resultCompleter.complete(
        const Right(RemoveSavedAccountResultEntity(savedAccountRemoved: true)),
      );
      await removal;

      expect(cubit.state, isA<NavigateToSignInAfterSavedAccountRemoved>());
      expect(cubit.state.isAnyActionLoading, isFalse);
    },
  );

  test(
    'cancels an in-flight remembered-session request when the screen closes',
    () async {
      final AuthenticationPresentationRepositoryFake repository =
          AuthenticationPresentationRepositoryFake();
      final Completer<Either<Failure, SessionEntity>> resultCompleter =
          Completer<Either<Failure, SessionEntity>>();
      repository.result = resultCompleter.future;
      final RememberMeCubit cubit = createRememberMeCubit(repository);

      final Future<void> load = cubit.loadSavedAccount();
      expect(cubit.state.isLoadingSavedAccount, isTrue);
      expect(cubit.state.isActivatingSavedAccount, isFalse);
      expect(cubit.state.isRemovingSavedAccount, isFalse);
      final CancelToken requestCancelToken =
          repository.invocations.single.namedArguments[#cancelToken]!
              as CancelToken;
      expect(requestCancelToken.isCancelled, isFalse);

      await cubit.close();
      expect(requestCancelToken.isCancelled, isTrue);
      resultCompleter.complete(Right(authenticationPresentationTestSession()));
      await load;

      expect(cubit.state, isA<RememberMeStates>());
    },
  );
}

RememberMeCubit createRememberMeCubit(
  AuthenticationPresentationRepositoryFake repository,
) {
  return RememberMeCubit(
    refreshRememberedSessionUseCase: RefreshRememberedSessionUseCase(
      authenticationRepositoryAbstraction: repository,
    ),
    activateSavedAccountUseCase: ActivateSavedAccountUseCase(
      authenticationRepositoryAbstraction: repository,
    ),
    removeSavedAccountUseCase: RemoveSavedAccountUseCase(
      authenticationRepositoryAbstraction: repository,
    ),
  );
}
