import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class SignInAnonymouslyUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  SignInAnonymouslyUseCase({required this.authenticationRepositoryAbstraction});

  Future<Either<Failure, Unit>> call({required CancelToken cancelToken}) {
    return authenticationRepositoryAbstraction.signInAnonymously(cancelToken: cancelToken);
  }
}
