import 'package:equatable/equatable.dart';

import '../../../../core/features/user_data/domain/entities/user_data_entity.dart';

class SplashStates extends Equatable {

  final bool startIndicator;

  const SplashStates({required this.startIndicator,});

  factory SplashStates.initial() {
    return SplashStates(
      startIndicator: false,
    );
  }

  SplashStates copyWith({
    bool? startIndicator,
  }){
    return SplashStates(
      startIndicator: startIndicator ?? this.startIndicator,
    );
  }

  @override
  List<Object?> get props => [
    startIndicator
  ];
}

class NavigateTo extends SplashStates {
  final String route;
  final UserDataEntity? extra;
  NavigateTo({required SplashStates previousState,required this.route,this.extra}) : super(
    startIndicator: previousState.startIndicator,
  );
}
