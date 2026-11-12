import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/persist_guest_session_use_case.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';

class ContinueAsGuestHandler {
  final RegisterCubit cubit;
  final AppCubit appCubit;
  final PersistGuestSessionUseCase persistGuestSessionUseCase;

  ContinueAsGuestHandler(
    this.cubit, {
    required this.appCubit,
    required this.persistGuestSessionUseCase,
  });

  Future<bool> continueAsGuest() async {
    if (cubit.isClosed || cubit.state.startLoading) return false;

    cubit.emit(cubit.state.copyWith(startLoading: true));

    try {
      final Either<Failure, Unit> persistenceResult =
          await persistGuestSessionUseCase.call();

      if (cubit.isClosed) return false;

      if (persistenceResult.isLeft()) {
        final Failure failure = persistenceResult.swap().getOrElse(
          () => throw StateError('Expected a session persistence failure'),
        );
        showToast(text: failure.message, state: ToastStates.error);
        return false;
      }

      appCubit.clearAppData();

      return true;
    } catch (error, stackTrace) {
      if (cubit.isClosed) return false;
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      showToast(text: failure.message, state: ToastStates.error);
      return false;
    } finally {
      if (!cubit.isClosed && cubit.state.startLoading) {
        cubit.emit(cubit.state.copyWith(startLoading: false));
      }
    }
  }
}
