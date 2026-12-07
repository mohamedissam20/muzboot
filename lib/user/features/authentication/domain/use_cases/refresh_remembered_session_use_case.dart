import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/entities/session_entity.dart';
import 'package:shopping/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class RefreshRememberedSessionUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  RefreshRememberedSessionUseCase({
    required this.authenticationRepositoryAbstraction,
  });

  Future<Either<Failure, SessionEntity>> call({
    required CancelToken cancelToken,
  }) {
    return authenticationRepositoryAbstraction.refreshRememberedSession(
      cancelToken: cancelToken,
    );
  }
}
