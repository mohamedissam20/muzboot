import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_phone_verification/data/data_source/send_phone_verification_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_phone_verification/domain/repository_abstraction/send_phone_verification_repo_abstraction.dart';

class SendPhoneVerificationRepoImplementation
    implements SendPhoneVerificationRepoAbstraction {
  final SendPhoneVerificationRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  SendPhoneVerificationRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    try {
      final String result = await remoteDataSourceAbstraction
          .sendPhoneVerification(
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
