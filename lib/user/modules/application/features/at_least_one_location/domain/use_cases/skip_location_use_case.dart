import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../repository_abstraction/at_least_one_location_repository_abstraction.dart';

class SkipLocationUseCase {
  final AtLeastOneLocationRepositoryAbstraction
  atLeastOneLocationRepositoryAbstraction;

  SkipLocationUseCase({required this.atLeastOneLocationRepositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accountId,
    required CancelToken cancelToken,
  }) {
    return atLeastOneLocationRepositoryAbstraction.skipLocation(
      accountId: accountId,
      cancelToken: cancelToken,
    );
  }
}
