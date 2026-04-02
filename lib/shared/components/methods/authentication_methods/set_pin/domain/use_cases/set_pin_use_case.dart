import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/authentication_methods/set_pin/domain/repository_abstraction/set_pin_repo_abstraction.dart';

class SetPinUseCase {
  final SetPinRepoAbstraction repoAbstraction;

  SetPinUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required String? pin,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.setPin(
      accessToken: accessToken,
      pin: pin,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
