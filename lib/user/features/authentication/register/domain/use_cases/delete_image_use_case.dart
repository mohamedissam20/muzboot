import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/domain/repository_abstraction/deletes_repo_abstraction.dart';

class DeleteImageUseCase {
  final DeletesRepoAbstraction repoAbstraction;
  DeleteImageUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.deleteImage(
      accessToken: accessToken,
      fullPath: fullPath,
      cancelToken: cancelToken,
    );
  }
}
