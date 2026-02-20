import 'package:equatable/equatable.dart';

import '../../../../../shared/app_constants.dart';

class HomeStates extends Equatable{

  final LoadingState loadingState;

  const HomeStates({
    required this.loadingState
  });

  factory HomeStates.initial(){
    return HomeStates(
      loadingState: Loading(),
    );
  }

  HomeStates copyWith({
    LoadingState? loadingState,
  }){
    return HomeStates(
      loadingState: loadingState ?? this.loadingState,
    );
  }

  @override
  List<Object?> get props => [
    loadingState,
  ];
}