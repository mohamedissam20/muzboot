import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/features/authentication/domain/repository_abstraction/authentication_repo_abstraction.dart';

class DeleteFakeAuthAccountUseCase{
  final AuthenticationRepoAbstraction repositoryAbstraction;
  const DeleteFakeAuthAccountUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,Unit>> call({required String accessToken,required CancelToken cancelToken,})=> repositoryAbstraction.deleteFakeAuthAccount(accessToken: accessToken, cancelToken: cancelToken);
}