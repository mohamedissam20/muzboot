import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/create_account/data/data_source/create_account_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/create_account/network/create_account_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

class CreateAccountRemoteDataSourceImplementation
    implements CreateAccountRemoteDataSourceAbstraction {
  final CreateAccountHelper createAccountHelper;

  CreateAccountRemoteDataSourceImplementation({
    required this.createAccountHelper,
  });

  @override
  Future<LoginOrSignUpResultModel> createAccount({
    required UserModel user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, LoginOrSignUpResultModel> result =
        await createAccountHelper.createAccount(
          user: user,
          password: password,
          image: image,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (LoginOrSignUpResultModel loginModel) => loginModel,
    );
  }
}
