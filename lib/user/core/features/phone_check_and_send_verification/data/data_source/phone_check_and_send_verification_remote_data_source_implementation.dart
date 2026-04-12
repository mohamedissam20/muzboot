import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/phone_check_and_send_verification/data/data_source/phone_check_and_send_verification_remote_data_source_abstraction.dart';

import '../../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../../shared/failures/failure_mapper.dart';
import '../../network/phone_check_and_send_verification_helper.dart';

class PhoneCheckAndSendVerificationRemoteDataSourceImplementation
    extends PhoneCheckAndSendVerificationRemoteDataSourceAbstraction {
  final PhoneCheckAndSendVerificationHelper phoneCheckAndSendVerificationHelper;

  PhoneCheckAndSendVerificationRemoteDataSourceImplementation({
    required this.phoneCheckAndSendVerificationHelper,
  });

  @override
  Future<bool> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, bool> result =
        await phoneCheckAndSendVerificationHelper.checkPhoneExistence(
          phone: fullPhoneNumberWithPlusAndCountryKey,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (bool isExistedPhone) => isExistedPhone,
    );
  }

  @override
  Future<String> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, String> result =
        await phoneCheckAndSendVerificationHelper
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
