import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/on_boarding/domain/use_cases/complete_on_boarding_use_case.dart';

import 'on_boarding_states.dart';

class OnBoardingCubit extends Cubit<OnBoardingStates> {
  static const int pageCount = 3;

  final PageController pageController;
  final CompleteOnBoardingUseCase completeOnBoardingUseCase;

  OnBoardingCubit({required this.completeOnBoardingUseCase})
    : pageController = PageController(),
      super(OnBoardingStates.initial());

  @override
  Future<void> close() {
    pageController.dispose();
    return super.close();
  }

  void onPageChanged(int currentPage) {
    if (isClosed ||
        state.startLoading ||
        currentPage < 0 ||
        currentPage >= pageCount ||
        currentPage == state.currentPage) {
      return;
    }

    emit(state.copyWith(currentPage: currentPage));
  }

  Future<void> nextPage() async {
    if (isClosed ||
        state.startLoading ||
        !pageController.hasClients ||
        pageController.position.isScrollingNotifier.value ||
        state.currentPage >= pageCount - 1) {
      return;
    }

    await pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> completeOnBoarding() async {
    if (isClosed ||
        state.startLoading ||
        state.currentPage != pageCount - 1 ||
        state is NavigateToRegisterScreen) {
      return;
    }

    emit(state.copyWith(startLoading: true));

    final Either<Failure, Unit> result = await completeOnBoardingUseCase.call();

    if (isClosed) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected an onboarding completion failure'),
      );
      emit(state.copyWith(startLoading: false));
      showToast(text: failure.message, state: ToastStates.error);
      return;
    }

    result.getOrElse(
      () => throw StateError('Expected onboarding completion to succeed'),
    );
    emit(NavigateToRegisterScreen(previousState: state));
  }
}
