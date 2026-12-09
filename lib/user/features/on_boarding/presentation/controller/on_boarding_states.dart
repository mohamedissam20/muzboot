import 'package:equatable/equatable.dart';

class OnBoardingStates extends Equatable {
  final int currentPage;
  final bool startLoading;

  const OnBoardingStates({
    required this.currentPage,
    required this.startLoading,
  });

  factory OnBoardingStates.initial() {
    return const OnBoardingStates(currentPage: 0, startLoading: false);
  }

  OnBoardingStates copyWith({int? currentPage, bool? startLoading}) {
    return OnBoardingStates(
      currentPage: currentPage ?? this.currentPage,
      startLoading: startLoading ?? this.startLoading,
    );
  }

  @override
  List<Object?> get props => [currentPage, startLoading];
}

class NavigateToRegisterScreen extends OnBoardingStates {
  NavigateToRegisterScreen({required OnBoardingStates previousState})
    : super(currentPage: previousState.currentPage, startLoading: false);
}
