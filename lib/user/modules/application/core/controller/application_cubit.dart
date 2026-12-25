import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/router/animations/route_animation_flags.dart';
import 'package:shopping/user/core/services/remote/dio/session_expiration_event_channel.dart';
import 'package:shopping/user/modules/application/core/controller/application_states.dart';
import 'package:shopping/user/modules/application/core/routes/application_route_parameters.dart';
import 'package:shopping/user/modules/application/domain/entities/logout_result_entity.dart';
import 'package:shopping/user/modules/application/domain/use_cases/logout_use_case.dart';

import '../../../../core/entities_and_models/user_profile_entity.dart';

class ApplicationCubit extends Cubit<ApplicationStates> {
  final LogoutUseCase logoutUseCase;
  final UserProfileEntity? userProfileEntity;
  final bool guestMode;

  late final StreamSubscription<Failure> sessionExpirationSubscription;
  ApplicationCubit({
    required this.logoutUseCase,
    required SessionExpirationEventChannel sessionExpirationEventChannel,
    required ApplicationRouteParameters applicationRouteParameters,
  }) : userProfileEntity = applicationRouteParameters.userProfileEntity,
       guestMode = applicationRouteParameters.guestMode,
       super(ApplicationStates.initial()) {
    sessionExpirationSubscription = sessionExpirationEventChannel.events.listen(
      onSessionExpired,
    );
  }

  CancelToken? logoutCancelToken;

  @override
  void emit(ApplicationStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  void onSessionExpired(Failure failure) {
    if (isClosed ||
        state.isLoggingOut ||
        state is ApplicationSessionExpired ||
        state is NavigateToAuthenticationAfterLogout) {
      return;
    }

    emit(ApplicationSessionExpired(failure: failure));
  }

  Future<void> logout({bool revokeRemoteSession = true}) async {
    if (isClosed ||
        state.isLoggingOut ||
        state is NavigateToAuthenticationAfterLogout) {
      return;
    }

    logoutCancelToken?.cancel();
    logoutCancelToken = CancelToken();
    emit(state.copyWith(isLoggingOut: true));

    late final Either<Failure, LogoutResultEntity> logoutResult;
    try {
      logoutResult = await logoutUseCase.call(
        cancelToken: logoutCancelToken!,
        revokeRemoteSession: revokeRemoteSession,
      );
    } finally {
      logoutCancelToken?.cancel();
      logoutCancelToken = null;
    }

    if (isClosed) {
      return;
    }

    if (logoutResult.isLeft()) {
      final Failure failure = logoutResult.swap().getOrElse(
        () => throw StateError('Expected an application logout failure'),
      );
      showToast(text: failure.message, state: ToastStates.error);
      emit(state.copyWith(isLoggingOut: false));
      return;
    }

    final LogoutResultEntity result = logoutResult.getOrElse(
      () => throw StateError('Expected a completed application logout'),
    );
    final Failure? warningFailure = result.warningFailure;
    if (warningFailure != null) {
      showToast(text: warningFailure.message, state: ToastStates.error);
    }
    RouteAnimationFlagsManager.isLogOut = true;
    emit(NavigateToAuthenticationAfterLogout(logoutResult: result));
  }

  @override
  Future<void> close() async {
    logoutCancelToken?.cancel();
    logoutCancelToken = null;
    await sessionExpirationSubscription.cancel();
    await super.close();
  }
}
