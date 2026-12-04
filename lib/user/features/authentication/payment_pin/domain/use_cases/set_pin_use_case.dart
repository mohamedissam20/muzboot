import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/error_mapper.dart';
import 'package:shopping/user/features/authentication/payment_pin/domain/repository_abstraction/payment_pin_repository_abstraction.dart';

class SetPinUseCase {
  final PaymentPinRepositoryAbstraction paymentPinRepositoryAbstraction;

  SetPinUseCase({required this.paymentPinRepositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String pin,
    required String userId,
    required CancelToken cancelToken,
  }) {
    if (!RegExp(r'^[0-9]{6}$').hasMatch(pin)) {
      return Future<Either<Failure, Unit>>.value(
        Left(
          ArgumentErrorFailure(
            message: 'PIN must contain exactly six digits.',
            rawError: ArgumentError.value(pin.length, 'pin'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
    }

    if (userId.trim().isEmpty) {
      return Future<Either<Failure, Unit>>.value(
        Left(
          ArgumentErrorFailure(
            message: 'A user ID is required to save the PIN.',
            rawError: ArgumentError.value(userId, 'userId'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
    }

    return paymentPinRepositoryAbstraction.setPin(
      pin: pin,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
