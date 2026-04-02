import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_phone_existence/data/data_source/check_phone_existence_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_phone_existence/network/check_phone_existence_helper.dart';

class CheckPhoneExistenceRemoteDataSourceImplementation
    implements CheckPhoneExistenceRemoteDataSourceAbstraction {
  final CheckPhoneExistenceHelper checkPhoneExistenceHelper;

  CheckPhoneExistenceRemoteDataSourceImplementation({
    required this.checkPhoneExistenceHelper,
  });

  @override
  Future<bool> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, bool> result = await checkPhoneExistenceHelper
        .checkPhoneExistence(
          phone: fullPhoneNumberWithPlusAndCountryKey,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (bool isExistedPhone) => isExistedPhone,
    );
  }
}
