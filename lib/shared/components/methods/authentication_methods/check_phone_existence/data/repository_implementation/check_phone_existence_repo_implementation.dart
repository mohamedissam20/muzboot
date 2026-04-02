import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_phone_existence/data/data_source/check_phone_existence_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_phone_existence/domain/repository_abstraction/check_phone_existence_repo_abstraction.dart';

class CheckPhoneExistenceRepoImplementation
    implements CheckPhoneExistenceRepoAbstraction {
  final CheckPhoneExistenceRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  CheckPhoneExistenceRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, bool>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    try {
      final bool result = await remoteDataSourceAbstraction.checkPhoneExistence(
        fullPhoneNumberWithPlusAndCountryKey:
            fullPhoneNumberWithPlusAndCountryKey,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
