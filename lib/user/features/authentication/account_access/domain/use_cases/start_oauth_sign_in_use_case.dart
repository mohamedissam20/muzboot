import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class StartOAuthSignInUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  StartOAuthSignInUseCase({required this.accountAccessRepositoryAbstraction});

  Future<Either<Failure, OAuthAuthorizationRequestEntity>> call({
    required OAuthProvider provider,
    required String redirectUri,
  }) => accountAccessRepositoryAbstraction.startOAuthSignIn(
    provider: provider,
    redirectUri: redirectUri,
  );
}
