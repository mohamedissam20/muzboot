import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class RequestPhoneOtpUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  RequestPhoneOtpUseCase({required this.accountAccessRepositoryAbstraction});

  Future<Either<Failure, VerificationChallengeEntity>> call({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  }) {
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone)) {
      return Future.value(
        Left(
          InvalidArgumentFailure(
            message: 'Choose a valid mobile number',
            rawError: ArgumentError.value(phone, 'phone'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
    }

    return accountAccessRepositoryAbstraction.requestPhoneOtp(
      phone: phone,
      createUser: createUser,
      countryCode: countryCode,
      countryKey: countryKey,
      cancelToken: cancelToken,
    );
  }
}
