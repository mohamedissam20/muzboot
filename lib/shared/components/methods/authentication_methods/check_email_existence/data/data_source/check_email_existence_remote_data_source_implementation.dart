import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_email_existence/data/data_source/check_email_existence_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_email_existence/network/check_email_existence_helper.dart';

class CheckEmailExistenceRemoteDataSourceImplementation
    implements CheckEmailExistenceRemoteDataSourceAbstraction {
  final CheckEmailExistenceHelper checkEmailExistenceHelper;

  CheckEmailExistenceRemoteDataSourceImplementation({
    required this.checkEmailExistenceHelper,
  });

  @override
  Future<bool> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, bool> result = await checkEmailExistenceHelper
        .checkEmailExistence(email: email, cancelToken: cancelToken);

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (bool isExistedEmail) => isExistedEmail,
    );
  }
}
