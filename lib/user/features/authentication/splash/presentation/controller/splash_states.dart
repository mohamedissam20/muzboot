import 'package:equatable/equatable.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';

class SplashStates extends Equatable {
  final bool startIndicator;

  const SplashStates({required this.startIndicator});

  factory SplashStates.initial() => const SplashStates(startIndicator: false);

  SplashStates copyWith({bool? startIndicator}) {
    return SplashStates(startIndicator: startIndicator ?? this.startIndicator);
  }

  @override
  List<Object?> get props => [startIndicator];
}

class NavigateTo extends SplashStates {
  final SplashResolutionEntity resolution;

  NavigateTo({required SplashStates previousState, required this.resolution})
    : super(startIndicator: previousState.startIndicator);

  @override
  List<Object?> get props => [...super.props, resolution];
}
