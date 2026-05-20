import 'package:equatable/equatable.dart';

import '../../../core/utils/app_constants.dart';

class HomeLayoutStates extends Equatable {

  final LoadingState loadingState;
  final bool logOuting;

  const HomeLayoutStates({
    required this.loadingState,
    required this.logOuting,
  });

  factory HomeLayoutStates.initial() {
    return HomeLayoutStates(
      loadingState: SuccessfulLoading(),
      logOuting: false,
    );
  }

  HomeLayoutStates copyWith({
    LoadingState? loadingState,
    bool? logOuting,
  }) {
    return HomeLayoutStates(
      loadingState: loadingState ?? this.loadingState,
      logOuting: logOuting ?? this.logOuting,
    );
  }

  @override
  List<Object?> get props => [
    loadingState,
    logOuting,
  ];
}
