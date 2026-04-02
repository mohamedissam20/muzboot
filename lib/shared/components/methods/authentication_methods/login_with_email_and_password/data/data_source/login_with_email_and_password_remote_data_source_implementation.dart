import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/login_with_email_and_password/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/login_with_email_and_password/network/login_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';

class LoginWithEmailAndPasswordRemoteDataSourceImplementation
    implements LoginWithEmailAndPasswordRemoteDataSourceAbstraction {
  final LoginHelper loginHelper;

  LoginWithEmailAndPasswordRemoteDataSourceImplementation({
    required this.loginHelper,
  });

  @override
  Future<LoginOrSignUpResultModel> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, LoginOrSignUpResultModel> result = await loginHelper
        .loginWithEmailAndPassword(
          email: email,
          password: password,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (LoginOrSignUpResultModel loginModel) => loginModel,
    );
  }
}
