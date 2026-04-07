import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/domain/repository_abstraction/deletes_repo_abstraction.dart';

class DeleteFakeImageUseCase {
  final DeletesRepoAbstraction repoAbstraction;
  DeleteFakeImageUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.deleteFakeImage(
      accessToken: accessToken,
      fullPath: fullPath,
      cancelToken: cancelToken,
    );
  }
}
