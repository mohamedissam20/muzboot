import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/domain/repository_abstraction/deletes_repo_abstraction.dart';

class DeleteDocumentUseCase {
  final DeletesRepoAbstraction repoAbstraction;

  DeleteDocumentUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required String documentPath,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.deleteDocument(
      accessToken: accessToken,
      documentPath: documentPath,
      cancelToken: cancelToken,
    );
  }
}
