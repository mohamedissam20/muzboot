import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/refresh_token_repository_abstraction.dart';

class RefreshRememberedSessionUseCase {
  final RefreshTokenRepositoryAbstraction refreshTokenRepositoryAbstraction;

  const RefreshRememberedSessionUseCase({
    required this.refreshTokenRepositoryAbstraction,
  });

  Future<Either<Failure, SessionEntity>> call({
    required CancelToken cancelToken,
  }) {
    return refreshTokenRepositoryAbstraction.refreshRememberedSession(
      cancelToken: cancelToken,
    );
  }
}
