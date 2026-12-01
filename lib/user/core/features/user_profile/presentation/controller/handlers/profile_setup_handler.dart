import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/complete_my_profile_use_case.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_states.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_cubit.dart';

class ProfileSetupHandler {
  final ProfileSetupCubit cubit;
  final CompleteMyProfileUseCase completeMyProfileUseCase;

  CancelToken? activeCancelToken;

  ProfileSetupHandler({
    required this.cubit,
    required this.completeMyProfileUseCase,
  });

  Future<void> completeProfile({required ProfileSetupInputEntity input}) async {
    if (cubit.isClosed || cubit.state is ProfileSetupWorking) return;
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
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected profile completion failure'),
              )
              .message,
        );
        return;
      }
      cubit.emitCompleted(
        state: ProfileSetupCompleted(
          profile: result.getOrElse(
            () => throw StateError('Expected a completed profile'),
          ),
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
