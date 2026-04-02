import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_phone_verification/data/data_source/send_phone_verification_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_phone_verification/network/send_phone_verification_helper.dart';

class SendPhoneVerificationRemoteDataSourceImplementation
    implements SendPhoneVerificationRemoteDataSourceAbstraction {
  final SendWhatsappVerificationHelper sendWhatsappVerificationHelper;

  SendPhoneVerificationRemoteDataSourceImplementation({
    required this.sendWhatsappVerificationHelper,
  });

  @override
  Future<String> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, String> result = await sendWhatsappVerificationHelper
        .postDataToSendWhatsappVerification(
          fullPhoneNumberWithPlusAndCountryKey:
              fullPhoneNumberWithPlusAndCountryKey,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (String smsCode) => smsCode,
    );
  }
}
