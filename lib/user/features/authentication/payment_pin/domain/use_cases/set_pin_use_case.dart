import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/authentication/payment_pin/domain/repository_abstraction/set_pin_repo_abstraction.dart';

class SetPinUseCase {
  final SetPinRepoAbstraction repoAbstraction;

  SetPinUseCase({required this.repoAbstraction});

  Future<Either<AppError, Unit>> call({
    required String? pin,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.setPin(
      pin: pin,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
