import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/entities/authentication_startup_resolution_entity.dart';

class SplashStates extends Equatable {
  final bool isVideoInitialized;
  final Failure? videoFailure;

  const SplashStates({required this.isVideoInitialized, this.videoFailure});

  factory SplashStates.initial({
    bool isVideoInitialized = false,
    Failure? videoFailure,
  }) {
    return SplashStates(
      isVideoInitialized: isVideoInitialized,
      videoFailure: videoFailure,
    );
  }

  SplashStates copyWith({bool? isVideoInitialized, Failure? videoFailure}) {
    return SplashStates(
      isVideoInitialized: isVideoInitialized ?? this.isVideoInitialized,
      videoFailure: videoFailure ?? this.videoFailure,
    );
  }

  @override
  List<Object?> get props => [isVideoInitialized, videoFailure];
}

class NavigateToStartupDestination extends SplashStates {
  final AuthenticationStartupResolutionEntity resolution;

  NavigateToStartupDestination({
    required SplashStates previousState,
    required this.resolution,
  }) : super(
         isVideoInitialized: previousState.isVideoInitialized,
         videoFailure: previousState.videoFailure,
       );

  @override
  List<Object?> get props => [...super.props, resolution];
}
