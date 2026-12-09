import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/features/authentication/domain/entities/session_entity.dart';
import 'package:shopping/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class ActivateSavedAccountUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  ActivateSavedAccountUseCase({required this.authenticationRepositoryAbstraction});

  Future<Either<Failure, AuthenticationUserEntity>> call({required SessionEntity session}) {
    return authenticationRepositoryAbstraction.activateSavedAccount(session: session);
  }
}
