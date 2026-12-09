import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/entities/authentication_startup_resolution_entity.dart';
import 'package:shopping/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class GetAuthenticationStartupResolutionUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  GetAuthenticationStartupResolutionUseCase({required this.authenticationRepositoryAbstraction});

  Future<Either<Failure, AuthenticationStartupResolutionEntity>> call({required CancelToken cancelToken}) {
    return authenticationRepositoryAbstraction.getAuthenticationStartupResolution(cancelToken: cancelToken);
  }
}
