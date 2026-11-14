import 'package:shopping/user/core/failures/failure.dart';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';

import '../entities/create_account_result_entity.dart';

abstract class CreateAccountRepositoryAbstraction {
  Future<Either<Failure, CreateAccountResultEntity>> createAccount({
    required UserEntity user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  });
}
