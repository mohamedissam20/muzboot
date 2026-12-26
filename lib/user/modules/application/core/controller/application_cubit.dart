import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user_entity.dart';
import 'package:shopping/user/core/entities_and_models/user_profile_entity.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/router/animations/route_animation_flags.dart';
import 'package:shopping/user/core/services/remote/dio/session_expiration_event_channel.dart';
import 'package:shopping/user/modules/application/core/controller/application_states.dart';
import 'package:shopping/user/modules/application/domain/entities/logout_result_entity.dart';
import 'package:shopping/user/modules/application/domain/use_cases/get_application_user_profile_use_case.dart';
import 'package:shopping/user/modules/application/domain/use_cases/logout_use_case.dart';

class ApplicationCubit extends Cubit<ApplicationStates> {
  final LogoutUseCase logoutUseCase;
  final GetApplicationUserProfileUseCase getApplicationUserProfileUseCase;
  final AuthenticationUserEntity? authenticationUserEntity;

  late final StreamSubscription<Failure> sessionExpirationSubscription;

  ApplicationCubit({required this.logoutUseCase, required this.getApplicationUserProfileUseCase, required SessionExpirationEventChannel sessionExpirationEventChannel, required this.authenticationUserEntity}) : super(ApplicationStates.initial(isLoadingUserProfile: authenticationUserEntity != null)) {
    sessionExpirationSubscription = sessionExpirationEventChannel.events.listen(onSessionTerminated);
    if (authenticationUserEntity != null) {
      unawaited(loadUserProfile());
    }
  }

  CancelToken? logoutCancelToken;
  CancelToken? userProfileCancelToken;

  UserProfileEntity? get userProfileEntity => state.userProfileEntity;

  bool get guestMode => state.userProfileEntity == null && !state.isLoadingUserProfile && state.userProfileFailure == null;

  @override
  void emit(ApplicationStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  void onSessionTerminated(Failure failure) {
    if (isClosed || state.isLoggingOut || state is ApplicationAccessTerminated || state is NavigateToAuthenticationAfterLogout) {
      return;
    }

    userProfileCancelToken?.cancel();
    userProfileCancelToken = null;
    emit(ApplicationAccessTerminated(failure: failure, previousState: state));
  }

  Future<void> loadUserProfile() async {
    if (isClosed || state.isLoggingOut || state is NavigateToAuthenticationAfterLogout || authenticationUserEntity == null || userProfileCancelToken != null) {
      return;
    }

    userProfileCancelToken = CancelToken();
    emit(state.copyWith(isLoadingUserProfile: true, userProfileFailure: null));

    late final Either<Failure, UserProfileEntity> profileResult;
    try {
      profileResult = await getApplicationUserProfileUseCase.call(authenticationUserEntity: authenticationUserEntity!, cancelToken: userProfileCancelToken!);
    } finally {
      userProfileCancelToken?.cancel();
      userProfileCancelToken = null;
    }

    if (isClosed || state.isLoggingOut || state is ApplicationAccessTerminated || state is NavigateToAuthenticationAfterLogout) {
      return;
    }

    if (profileResult.isLeft()) {
      final Failure failure = profileResult.swap().getOrElse(() => throw StateError('Expected an application profile failure'));
      emit(state.copyWith(isLoadingUserProfile: false, userProfileFailure: failure));
      return;
    }

    final UserProfileEntity profile = profileResult.getOrElse(() => throw StateError('Expected an application user profile'));

    emit(state.copyWith(isLoadingUserProfile: false, userProfileEntity: profile, userProfileFailure: null));
  }

  Future<void> logout({bool revokeRemoteSession = true}) async {
    if (isClosed || state.isLoggingOut || state is NavigateToAuthenticationAfterLogout) {
      return;
    }

    userProfileCancelToken?.cancel();
    userProfileCancelToken = null;
    logoutCancelToken?.cancel();
    logoutCancelToken = CancelToken();
    emit(state.copyWith(isLoggingOut: true));

    late final Either<Failure, LogoutResultEntity> logoutResult;
    try {
      logoutResult = await logoutUseCase.call(cancelToken: logoutCancelToken!, revokeRemoteSession: revokeRemoteSession);
    } finally {
      logoutCancelToken?.cancel();
      logoutCancelToken = null;
    }

    if (isClosed) {
      return;
    }

    if (logoutResult.isLeft()) {
      final Failure failure = logoutResult.swap().getOrElse(() => throw StateError('Expected an application logout failure'));
      showToast(text: failure.message, state: ToastStates.error);
      emit(state.copyWith(isLoggingOut: false));
      return;
    }

    final LogoutResultEntity result = logoutResult.getOrElse(() => throw StateError('Expected a completed application logout'));
    final Failure? warningFailure = result.warningFailure;
    if (warningFailure != null) {
      showToast(text: warningFailure.message, state: ToastStates.error);
    }
    RouteAnimationFlagsManager.isLogOut = true;
    emit(NavigateToAuthenticationAfterLogout(logoutResult: result, previousState: state));
  }

  @override
  Future<void> close() async {
    userProfileCancelToken?.cancel();
    userProfileCancelToken = null;
    logoutCancelToken?.cancel();
    logoutCancelToken = null;
    await sessionExpirationSubscription.cancel();
    await super.close();
  }
}
