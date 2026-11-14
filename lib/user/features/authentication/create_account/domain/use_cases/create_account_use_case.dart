import 'package:shopping/user/core/failures/failure.dart';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';

import '../entities/create_account_result_entity.dart';

class CreateAccountUseCase {
  final CreateAccountRepositoryAbstraction repositoryAbstraction;

  CreateAccountUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, CreateAccountResultEntity>> call({
    required UserEntity user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.createAccount(
      user: user,
      password: password,
      image: image,
      cancelToken: cancelToken,
    );
  }
}
