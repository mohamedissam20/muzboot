import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/logout/domain/entities/logout_result_entity.dart';
import 'package:shopping/user/core/features/logout/domain/use_cases/logout_use_case.dart';
import 'package:shopping/user/core/router/animations/route_animation_flags.dart';
import 'package:shopping/user/modules/application/core/controller/application_states.dart';

class ApplicationCubit extends Cubit<ApplicationStates> {
  final LogoutUseCase logoutUseCase;
  CancelToken? logoutCancelToken;

  ApplicationCubit({required this.logoutUseCase})
    : super(ApplicationStates.initial());

  Future<void> logout() async {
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
      logoutResult = await logoutUseCase.call(cancelToken: logoutCancelToken!);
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
      emit(ApplicationLogoutFailureState(failure: failure));
      return;
    }

    final LogoutResultEntity result = logoutResult.getOrElse(
      () => throw StateError('Expected a completed application logout'),
    );
    RouteAnimationFlagsManager.isLogOut = true;
    emit(NavigateToAuthenticationAfterLogout(logoutResult: result));
  }

  @override
  Future<void> close() {
    logoutCancelToken?.cancel();
    logoutCancelToken = null;
    return super.close();
  }
}
