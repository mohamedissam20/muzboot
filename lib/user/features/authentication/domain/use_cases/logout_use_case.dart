import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class LogoutUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  LogoutUseCase({required this.authenticationRepositoryAbstraction});

  Future<Either<Failure, SessionLogoutResultEntity>> call({
    required CancelToken cancelToken,
  }) {
    return authenticationRepositoryAbstraction.logout(cancelToken: cancelToken);
  }
}
