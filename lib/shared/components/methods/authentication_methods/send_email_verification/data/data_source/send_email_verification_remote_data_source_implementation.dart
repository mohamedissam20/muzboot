import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_email_verification/data/data_source/send_email_verification_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_email_verification/network/send_email_verification_helper.dart';

class SendEmailVerificationRemoteDataSourceImplementation
    implements SendEmailVerificationRemoteDataSourceAbstraction {
  final SendEmailVerificationHelper sendEmailVerificationHelper;

  SendEmailVerificationRemoteDataSourceImplementation({
    required this.sendEmailVerificationHelper,
  });

  @override
  Future<String> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, String> result = await sendEmailVerificationHelper
        .postDataToSendEmailVerification(
          email: email,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (String smsCode) => smsCode,
    );
  }
}
