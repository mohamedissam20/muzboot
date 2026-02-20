import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/features/authentication/domain/repository_abstraction/authentication_repo_abstraction.dart';

class DeleteFakeImageUseCase{
  final AuthenticationRepoAbstraction repositoryAbstraction;
  const DeleteFakeImageUseCase({required this.repositoryAbstraction,});

  Future<Either<Failure,Unit>> call({required String accessToken,required String fullPath,required CancelToken cancelToken,})=> repositoryAbstraction.deleteFakeImage(accessToken: accessToken, fullPath: fullPath, cancelToken: cancelToken,);
}