import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/refresh_token/refresh_token_result_entity.dart';
import 'package:shopping/shared/features/authentication/domain/repository_abstraction/authentication_repo_abstraction.dart';

import '../../../../failures/failure_abstract_class.dart';

class RefreshTokenUseCase{
  final AuthenticationRepoAbstraction repoAbstraction;
  const RefreshTokenUseCase({required this.repoAbstraction});

  Future<Either<Failure,RefreshTokenResultEntity>> call({required String refreshToken,required CancelToken cancelToken})=> repoAbstraction.refreshToken(refreshToken: refreshToken, cancelToken: cancelToken,);
}