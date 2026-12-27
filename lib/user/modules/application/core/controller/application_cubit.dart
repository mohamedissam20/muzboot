import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user_entity.dart';
import 'package:shopping/user/core/entities_and_models/location_entity.dart';
import 'package:shopping/user/core/entities_and_models/user_profile_entity.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/entities_and_models/session_entity.dart';
import 'package:shopping/user/core/features/refresh_token/domain/failures/refresh_token_failure_mapper.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_cases/refresh_current_session_use_case.dart';
import 'package:shopping/user/core/router/animations/route_animation_flags.dart';
import 'package:shopping/user/core/services/remote/dio/session_expiration_event_channel.dart';
import 'package:shopping/user/modules/application/core/controller/application_states.dart';
import 'package:shopping/user/modules/application/core/routes/application_entry.dart';
import 'package:shopping/user/modules/application/core/routes/application_route_paths.dart';
import 'package:shopping/user/modules/application/domain/entities/logout_result_entity.dart';
import 'package:shopping/user/modules/application/domain/use_cases/get_application_user_profile_use_case.dart';
import 'package:shopping/user/modules/application/domain/use_cases/logout_use_case.dart';

class ApplicationCubit extends Cubit<ApplicationStates> {
  final LogoutUseCase logoutUseCase;
  final GetApplicationUserProfileUseCase getApplicationUserProfileUseCase;
  final RefreshCurrentSessionUseCase refreshCurrentSessionUseCase;
  final ApplicationEntry applicationEntry;
  AuthenticationUserEntity? authenticationUserEntity;
  String? pendingSessionRecoveryDestinationPath;

  late final StreamSubscription<Failure> sessionExpirationSubscription;

  ApplicationCubit({required this.logoutUseCase, required this.getApplicationUserProfileUseCase, required this.refreshCurrentSessionUseCase, required SessionExpirationEventChannel sessionExpirationEventChannel, required this.applicationEntry})
    : authenticationUserEntity = applicationEntry is AuthenticatedApplicationEntry ? applicationEntry.user : null,
      super(ApplicationStates.initial(isLoadingUserProfile: applicationEntry is AuthenticatedApplicationEntry && !applicationEntry.user.isAnonymous && ApplicationRoutePaths.destinationForUser(applicationEntry.user) != ApplicationRoutePaths.basicInfoScreen, isRestoringSession: applicationEntry is SessionRecoveryApplicationEntry)) {
    sessionExpirationSubscription = sessionExpirationEventChannel.events.listen(onSessionTerminated);
    if (applicationEntry is SessionRecoveryApplicationEntry) {
      unawaited(restoreSession());
    } else if (state.isLoadingUserProfile) {
      unawaited(loadUserProfile());
    }
  }

  CancelToken? logoutCancelToken;
  CancelToken? userProfileCancelToken;
  CancelToken? sessionRecoveryCancelToken;

  UserProfileEntity? get userProfileEntity => state.userProfileEntity;

  bool get guestMode => authenticationUserEntity?.isAnonymous ?? applicationEntry is GuestApplicationEntry;

  void updateUserProfile(UserProfileEntity userProfileEntity) {
    if (isClosed) return;
    authenticationUserEntity = userProfileEntity.authenticationUserEntity;
    emit(state.copyWith(userProfileEntity: userProfileEntity, userProfileFailure: null));
  }

  void updateUserProfileAfterLocation({required AuthenticationUserEntity authenticationUserEntity, LocationEntity? savedLocationEntity}) {
    if (isClosed) return;
    this.authenticationUserEntity = authenticationUserEntity;

    final UserProfileEntity currentUserProfileEntity = state.userProfileEntity ?? UserProfileEntity.fromAuthenticationUserEntity(authenticationUserEntity: authenticationUserEntity);
    final List<LocationEntity> locations = List<LocationEntity>.of(currentUserProfileEntity.locations);
    if (savedLocationEntity != null) {
      locations.removeWhere((LocationEntity location) => location.id == savedLocationEntity.id);
      locations.add(savedLocationEntity);
    }

    emit(
      state.copyWith(
        userProfileEntity: UserProfileEntity(
          id: currentUserProfileEntity.id,
          firstname: currentUserProfileEntity.firstname,
          lastname: currentUserProfileEntity.lastname,
          age: currentUserProfileEntity.age,
          gender: currentUserProfileEntity.gender,
          email: currentUserProfileEntity.email,
          likedProductsIds: currentUserProfileEntity.likedProductsIds,
          locations: locations,
          authenticationUserEntity: authenticationUserEntity,
        ),
        userProfileFailure: null,
      ),
    );
  }

  void completeSessionRecoveryNavigation() {
    if (state is! NavigateAfterSessionRecovery) return;
    pendingSessionRecoveryDestinationPath = null;
    emit(state.copyWith(isRestoringSession: false, isLoadingUserProfile: false));
  }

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
    sessionRecoveryCancelToken?.cancel();
    emit(
      ApplicationAccessTerminated(
        failure: failure,
        previousState: applicationEntry is SessionRecoveryApplicationEntry && authenticationUserEntity == null ? state.copyWith(isRestoringSession: false, sessionRecoveryFailure: failure) : state,
      ),
    );
  }

  Future<void> restoreSession() async {
    if (isClosed || applicationEntry is! SessionRecoveryApplicationEntry || authenticationUserEntity != null || state.isLoggingOut || sessionRecoveryCancelToken != null || state is NavigateAfterSessionRecovery || state is ApplicationAccessTerminated || state is NavigateToAuthenticationAfterLogout) {
      return;
    }

    sessionRecoveryCancelToken = CancelToken();
    emit(state.copyWith(isRestoringSession: true, sessionRecoveryFailure: null));
    late final Either<Failure, SessionEntity> result;
    try {
      result = await refreshCurrentSessionUseCase.call(cancelToken: sessionRecoveryCancelToken!);
      if (sessionRecoveryCancelToken!.isCancelled) return;
    } finally {
      sessionRecoveryCancelToken?.cancel();
      sessionRecoveryCancelToken = null;
    }

    if (isClosed || state.isLoggingOut || state is ApplicationAccessTerminated || state is NavigateToAuthenticationAfterLogout) {
      return;
    }
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected a session recovery failure'));
      if (RefreshTokenFailureMapper.isTerminalRefreshFailure(failure)) {
        onSessionTerminated(failure);
      } else {
        emit(state.copyWith(isRestoringSession: false, sessionRecoveryFailure: failure));
      }
      return;
    }

    final SessionEntity session = result.getOrElse(() => throw StateError('Expected a restored session'));
    authenticationUserEntity = session.user;
    final String destinationPath = ApplicationRoutePaths.destinationForUser(session.user);
    if (destinationPath == ApplicationRoutePaths.basicInfoScreen) {
      emit(
        NavigateAfterSessionRecovery(
          user: session.user,
          previousState: state.copyWith(sessionRecoveryFailure: null),
        ),
      );
      return;
    }

    if (session.user.isAnonymous) {
      emit(state.copyWith(isRestoringSession: false, sessionRecoveryFailure: null));
      return;
    }

    if (destinationPath == ApplicationRoutePaths.atLeastOneLocationScreen) {
      pendingSessionRecoveryDestinationPath = destinationPath;
    }

    emit(state.copyWith(isRestoringSession: false, isLoadingUserProfile: true, sessionRecoveryFailure: null));
    await loadUserProfile();
  }

  Future<void> loadUserProfile() async {
    if (isClosed || state.isLoggingOut || state is ApplicationAccessTerminated || state is NavigateAfterSessionRecovery || state is NavigateToAuthenticationAfterLogout || authenticationUserEntity == null || userProfileCancelToken != null) {
      return;
    }

    userProfileCancelToken = CancelToken();
    emit(state.copyWith(isLoadingUserProfile: true, userProfileFailure: null));

    late final Either<Failure, UserProfileEntity> profileResult;
    try {
      profileResult = await getApplicationUserProfileUseCase.call(authenticationUserEntity: authenticationUserEntity!, cancelToken: userProfileCancelToken!);
      if (userProfileCancelToken!.isCancelled) return;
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

    if (pendingSessionRecoveryDestinationPath == ApplicationRoutePaths.atLeastOneLocationScreen) {
      emit(
        NavigateAfterSessionRecovery(
          user: authenticationUserEntity!,
          previousState: state.copyWith(
            isLoadingUserProfile: true,
            userProfileEntity: profile,
            userProfileFailure: null,
          ),
        ),
      );
      return;
    }

    emit(state.copyWith(isLoadingUserProfile: false, userProfileEntity: profile, userProfileFailure: null));
  }

  Future<void> logout({bool revokeRemoteSession = true}) async {
    if (isClosed || state.isLoggingOut || state is NavigateToAuthenticationAfterLogout) {
      return;
    }

    userProfileCancelToken?.cancel();
    sessionRecoveryCancelToken?.cancel();
    pendingSessionRecoveryDestinationPath = null;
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
    sessionRecoveryCancelToken?.cancel();
    userProfileCancelToken?.cancel();
    logoutCancelToken?.cancel();
    logoutCancelToken = null;
    await sessionExpirationSubscription.cancel();
    await super.close();
  }
}
