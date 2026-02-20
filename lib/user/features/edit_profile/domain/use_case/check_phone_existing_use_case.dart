import 'package:dartz/dartz.dart';
import 'package:shopping/user/features/edit_profile/domain/repository_abstraction/edit_profile_repository_abstraction.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import 'package:dio/dio.dart';

class EditProfileCheckPhoneExistingUseCase{
  final EditProfileRepositoryAbstraction repositoryAbstraction;

  EditProfileCheckPhoneExistingUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,bool>> call({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken,})=> repositoryAbstraction.checkPhoneExistence(fullPhoneNumberWithPlusAndCountryKey: fullPhoneNumberWithPlusAndCountryKey,cancelToken: cancelToken);
}