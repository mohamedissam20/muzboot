import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

class HomeStates extends Equatable {

  final LoadingState loadingState;
  final bool isSearchState;

  const HomeStates({
    required this.loadingState,
    required this.isSearchState,
  });

  factory HomeStates.initial() => HomeStates(loadingState: Loading(), isSearchState: false);

  HomeStates copyWith({
    LoadingState? loadingState,
    bool? isSearchState,
  }) {
    return HomeStates(
      loadingState: loadingState ?? this.loadingState,
      isSearchState: isSearchState ?? this.isSearchState,
    );
  }

  @override
  List<Object?> get props => <Object?>[loadingState, isSearchState];
}
