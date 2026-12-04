import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/email_availability/domain/repository_abstraction/email_availability_repository_abstraction.dart';

class CheckEmailExistenceUseCase {
  final EmailAvailabilityRepositoryAbstraction
  emailAvailabilityRepositoryAbstraction;

  CheckEmailExistenceUseCase({
    required this.emailAvailabilityRepositoryAbstraction,
  });

  Future<Either<Failure, bool>> call({
    required String email,
    required CancelToken cancelToken,
  }) => emailAvailabilityRepositoryAbstraction.checkEmailExistence(
    email: email,
    cancelToken: cancelToken,
  );
}
