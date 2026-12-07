import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';

enum AuthenticationStartupDestination {
  onboarding,
  register,
  rememberedAccount,
  home,
}

class AuthenticationStartupResolutionEntity extends Equatable {
  final AuthenticationStartupDestination destination;
  final Failure? warning;

  const AuthenticationStartupResolutionEntity({
    required this.destination,
    this.warning,
  });

  @override
  List<Object?> get props => [destination, warning];
}
