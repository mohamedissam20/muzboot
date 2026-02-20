import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../failures/failure_abstract_class.dart';
import '../../../../../user/core/shared_entities_and_models/user/user/user_entity.dart';
import '../repository_abstraction/authentication_repo_abstraction.dart';

class GetUserUseCase{
  final AuthenticationRepoAbstraction repositoryAbstraction;
  const GetUserUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,UserEntity>> call({required String userId,required String accessToken,required CancelToken cancelToken})=> repositoryAbstraction.getUser(userId: userId, accessToken: accessToken, cancelToken: cancelToken);
}