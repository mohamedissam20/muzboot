import 'package:dartz/dartz.dart';
import '../../../../failures/failure_abstract_class.dart';
import '../repository_abstraction/authentication_repo_abstraction.dart';
import 'package:dio/dio.dart';

class SendWhatsappVerificationUseCase{
  final AuthenticationRepoAbstraction repoAbstraction;

  SendWhatsappVerificationUseCase({required this.repoAbstraction});

  Future<Either<Failure,String>> call({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken})=> repoAbstraction.sendPhoneVerification(fullPhoneNumberWithPlusAndCountryKey: fullPhoneNumberWithPlusAndCountryKey,cancelToken: cancelToken);
}