import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/modules/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class ActivateSavedAccountUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  ActivateSavedAccountUseCase({
    required this.authenticationRepositoryAbstraction,
  });

  Future<Either<Failure, AuthenticationUserEntity>> call({
    required SessionEntity session,
  }) {
    return authenticationRepositoryAbstraction.activateSavedAccount(
      session: session,
    );
  }
}
