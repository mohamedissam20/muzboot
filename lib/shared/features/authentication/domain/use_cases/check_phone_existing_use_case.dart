import 'package:dartz/dartz.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/features/authentication/domain/repository_abstraction/authentication_repo_abstraction.dart';
import 'package:dio/dio.dart';

class CheckPhoneExistingUseCase{
  final AuthenticationRepoAbstraction repoAbstraction;

  CheckPhoneExistingUseCase({required this.repoAbstraction});

  Future<Either<Failure,bool>> call({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken,})=> repoAbstraction.checkPhoneExistence(fullPhoneNumberWithPlusAndCountryKey: fullPhoneNumberWithPlusAndCountryKey,cancelToken: cancelToken);
}