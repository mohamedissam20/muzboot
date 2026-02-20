import 'package:equatable/equatable.dart';

import '../../../../../shared/app_constants.dart';

class BrandsStates extends Equatable{
  final LoadingState loadingState;

  const BrandsStates({
    required this.loadingState,
  });

  factory BrandsStates.initial(){
    return BrandsStates(
      loadingState: Loading(),
    );
  }

  BrandsStates copyWith({
    LoadingState? loadingState,
  }){
    return BrandsStates(
      loadingState: loadingState ?? this.loadingState,
    );
  }


  @override
  List<Object?> get props => [
    loadingState,
  ];
}