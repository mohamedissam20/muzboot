import 'package:equatable/equatable.dart';
import 'package:shopping/user/features/authentication/splash/domain/entities/splash_resolution_entity.dart';

class SplashStates extends Equatable {
  const SplashStates();

  factory SplashStates.initial() => const SplashStates();

  @override
  List<Object?> get props => [];
}

class NavigateTo extends SplashStates {
  final SplashResolutionEntity resolution;

  const NavigateTo({required this.resolution});

  @override
  List<Object?> get props => [resolution];
}
