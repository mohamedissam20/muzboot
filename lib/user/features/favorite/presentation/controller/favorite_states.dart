import 'package:equatable/equatable.dart';

import '../../../../../shared/app_constants.dart';

class FavoriteStates extends Equatable{
  final LoadingState loadingState;
  final LoadMoreButtonStatus loadMoreButtonStatus;

  const FavoriteStates({
    required this.loadingState,
    required this.loadMoreButtonStatus,
  });

  factory FavoriteStates.initial(){
    return FavoriteStates(
      loadingState: Loading(),
      loadMoreButtonStatus: HideButton(),
    );
  }

  FavoriteStates copyWith({
    LoadingState? loadingState,
    LoadMoreButtonStatus? loadMoreButtonStatus,
  }){
    return FavoriteStates(
      loadingState: loadingState ?? this.loadingState,
      loadMoreButtonStatus: loadMoreButtonStatus ?? this.loadMoreButtonStatus,
    );
  }

  @override
  List<Object?> get props => [
    loadingState,
    loadMoreButtonStatus,
  ];
}