import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/complete_my_profile_use_case.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_cubit.dart';

class ProfileSetupHandler {
  final ProfileSetupCubit cubit;
  final CompleteMyProfileUseCase completeMyProfileUseCase;

  CancelToken? activeCancelToken;

  ProfileSetupHandler({
    required this.cubit,
    required this.completeMyProfileUseCase,
  });

  Future<void> completeProfile() async {
    if (cubit.isClosed || cubit.state.isWorking) return;
    if (cubit.nameFormFieldCubit.formKey.currentState?.validate() != true) {
      cubit.nameFormFieldCubit.onSubmitInvalidForm();
      return;
    }
    final double? homeLatitude = cubit.state.homeLatitude;
    final double? homeLongitude = cubit.state.homeLongitude;
    if (homeLatitude == null || homeLongitude == null) {
      showToast(
        text: 'Choose your Home location on the map.',
        state: ToastStates.warning,
      );
      return;
    }
    final ProfileSetupInputEntity input = ProfileSetupInputEntity(
      fullName: cubit.nameFormFieldCubit.controller.text.trim(),
      latitude: homeLatitude,
      longitude: homeLongitude,
      imagePath: cubit.state.imagePath,
      imageMimeType: cubit.state.imageMimeType,
    );
    cubit.emitWorking();
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, CompletedUserProfileEntity> result =
          await completeMyProfileUseCase.call(
            input: input,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected profile completion failure'),
        );
        cubit.emitFailure();
        showToast(text: failure.toastMessage, state: ToastStates.error);
        return;
      }
      cubit.emitCompleted(
        profile: result.getOrElse(
          () => throw StateError('Expected a completed profile'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  void dispose() {
    activeCancelToken?.cancel();
    activeCancelToken = null;
  }
}
