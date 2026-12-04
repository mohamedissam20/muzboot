import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';

enum SplashDestination { onBoarding, register, rememberMe, home }

class SplashResolutionEntity extends Equatable {
  final SplashDestination destination;
  final Failure? warning;

  const SplashResolutionEntity({required this.destination, this.warning});

  @override
  List<Object?> get props => [destination, warning];
}
