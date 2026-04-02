import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_phone_verification/domain/repository_abstraction/send_phone_verification_repo_abstraction.dart';

class SendPhoneVerificationUseCase {
  final SendPhoneVerificationRepoAbstraction repoAbstraction;

  SendPhoneVerificationUseCase({required this.repoAbstraction});

  Future<Either<Failure, String>> call({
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
