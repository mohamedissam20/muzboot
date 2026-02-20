import 'package:dartz/dartz.dart';
import '../../../../failures/failure_abstract_class.dart';
import '../repository_abstraction/authentication_repo_abstraction.dart';
import 'package:dio/dio.dart';

class SetPinUseCase{
  final AuthenticationRepoAbstraction repoAbstraction;

  SetPinUseCase({required this.repoAbstraction});

  Future<Either<Failure,Unit>> call({required String accessToken,required String? pin,required String userId, required CancelToken cancelToken,})=> repoAbstraction.setPin(accessToken: accessToken,pin: pin,userId: userId,cancelToken: cancelToken);
}