import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class GetAccessTokenUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  GetAccessTokenUseCase({required this.authenticationRepositoryAbstraction});

  Future<Either<Failure, String>> call() {
    return authenticationRepositoryAbstraction.getAccessToken();
  }
}
