import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';

enum SplashStartupDestination {
  onboarding,
  register,
  rememberedAccount,
  sessionRecovery,
  basicInfo,
  atLeastOneLocation,
  home,
}

class SplashStartupResolutionEntity extends Equatable {
  final SplashStartupDestination destination;
  final AuthenticationUserEntity? user;
  final SessionEntity? rememberedSession;
  final Failure? warning;

  const SplashStartupResolutionEntity({
    required this.destination,
    this.user,
    this.rememberedSession,
    this.warning,
  }) : assert(
         destination != SplashStartupDestination.basicInfo || user != null,
       ),
       assert(
         destination != SplashStartupDestination.atLeastOneLocation ||
             user != null,
       ),
       assert(destination != SplashStartupDestination.home || user != null);

  @override
  List<Object?> get props => [destination, user, rememberedSession, warning];
}
