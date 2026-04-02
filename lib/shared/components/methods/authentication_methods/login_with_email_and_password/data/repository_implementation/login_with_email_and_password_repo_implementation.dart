import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/login_with_email_and_password/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/login_with_email_and_password/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';

class LoginWithEmailAndPasswordRepoImplementation
    implements LoginWithEmailAndPasswordRepoAbstraction {
  final LoginWithEmailAndPasswordRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  LoginWithEmailAndPasswordRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, LoginOrSignUpResultEntity>> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    try {
      final LoginOrSignUpResultModel result = await remoteDataSourceAbstraction
          .loginWithEmailAndPassword(
            email: email,
            password: password,
            cancelToken: cancelToken,
          );

      return Right(
        LoginOrSignUpResultEntity(
          accessToken: result.accessToken,
          refreshToken: result.refreshToken,
          createdId: result.createdId,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
