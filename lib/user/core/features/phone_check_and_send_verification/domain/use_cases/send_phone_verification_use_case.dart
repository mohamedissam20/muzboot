import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';

class SendPhoneVerificationUseCase {
  final PhoneCheckAndSendVerificationRepositoryAbstraction repoAbstraction;

  SendPhoneVerificationUseCase({required this.repoAbstraction});

  Future<Either<AppError, String>> call({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.sendPhoneVerification(
      fullPhoneNumberWithPlusAndCountryKey:
          fullPhoneNumberWithPlusAndCountryKey,
      cancelToken: cancelToken,
    );
  }
}
