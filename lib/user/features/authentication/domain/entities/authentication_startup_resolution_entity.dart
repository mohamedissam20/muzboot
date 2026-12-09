import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/entities/authentication_user_entity.dart';

enum AuthenticationStartupDestination {
  onboarding,
  register,
  rememberedAccount,
  home,
}

class AuthenticationStartupResolutionEntity extends Equatable {
  final AuthenticationStartupDestination destination;
  final AuthenticationUserEntity? authenticationUserEntity;
  final Failure? warning;

  const AuthenticationStartupResolutionEntity({
    required this.destination,
    this.authenticationUserEntity,
    this.warning,
  }) : assert(
         destination != AuthenticationStartupDestination.home ||
             authenticationUserEntity != null,
       );

  @override
  List<Object?> get props => [destination, authenticationUserEntity, warning];
}
