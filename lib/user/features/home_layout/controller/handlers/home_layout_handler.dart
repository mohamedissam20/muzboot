import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/home_layout/domain/use_cases/load_home_layout_user_data_use_case.dart';

import '../home_layout_cubit.dart';

class HomeLayoutHandler {
  final HomeLayoutCubit cubit;
  final LoadHomeLayoutUserDataUseCase loadHomeLayoutUserDataUseCase;

  CancelToken? retryCancelToken;

  HomeLayoutHandler(this.cubit, {required this.loadHomeLayoutUserDataUseCase});

  Future<void> retry({required CompletedUserProfileEntity? profile}) async {
    if (cubit.isClosed) return;

    if (profile != null) {
      await completeRetry(profile);
      return;
    }

    if (cubit.state.loadingState is Loading) return;
    cubit.guestMode = false;
    cubit.emit(cubit.state.copyWith(loadingState: Loading()));

    retryCancelToken?.cancel();
    retryCancelToken = CancelToken();
    final Either<Failure, CompletedUserProfileEntity?> profileResult;
    try {
      profileResult = await loadHomeLayoutUserDataUseCase.call(
        cancelToken: retryCancelToken!,
      );
    } finally {
      retryCancelToken?.cancel();
      retryCancelToken = null;
    }

    if (cubit.isClosed) return;
    if (profileResult.isLeft()) {
      final Failure failure = profileResult.swap().getOrElse(
        () => throw StateError('Expected profile loading failure'),
      );
      emitFailure(failure);
      return;
    }

    final CompletedUserProfileEntity? loadedProfile =
        profileResult.getOrElse(() => null);
    if (loadedProfile == null) {
      cubit.guestMode = true;
      try {
        await AppConstants.appCubit.setPresenceUserId(null);
      } catch (error, stackTrace) {
        emitFailure(FailureMapper.fromObject(error, stackTrace));
        return;
      }
      if (cubit.isClosed) return;
      cubit.emit(cubit.state.copyWith(loadingState: SuccessfulLoading()));
      return;
    }

    await completeRetry(loadedProfile);
  }

  Future<void> completeRetry(CompletedUserProfileEntity profile) async {
    if (cubit.isClosed) return;
    cubit.guestMode = false;

    try {
      await AppConstants.appCubit.setPresenceUserId(profile.profile.id);
    } catch (error, stackTrace) {
      emitFailure(FailureMapper.fromObject(error, stackTrace));
      return;
    }
    if (cubit.isClosed) return;

    final List<String> nameParts = profile.profile.fullName
        .trim()
        .split(RegExp(r'\s+'));
    final String firstName = nameParts.first;
    final String lastName = nameParts.length > 1
        ? nameParts.skip(1).join(' ')
        : '';
    AppConstants.appCubit.emit(
      AppConstants.appCubit.state.copyWith(
        image: profile.profile.imageLink,
        firstName: firstName,
        lastName: lastName,
        writtenLocation: profile.homeLocation.name,
      ),
    );
    cubit.emit(cubit.state.copyWith(loadingState: SuccessfulLoading()));
  }

  void emitFailure(Failure failure) {
    if (cubit.isClosed) return;
    cubit.emit(
      cubit.state.copyWith(loadingState: FailureLoading(failure.message)),
    );
  }

  void dispose() {
    retryCancelToken?.cancel();
    retryCancelToken = null;
  }
}
