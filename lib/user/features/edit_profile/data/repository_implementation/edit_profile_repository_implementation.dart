import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/edit_profile/data/model/edit_profile_model.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';
import 'package:shopping/user/features/edit_profile/domain/repository_abstraction/edit_profile_repository_abstraction.dart';

import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/network_services/submit_edit_helper.dart';
import '../data_source/edit_profile_remote_data_source_abstraction.dart';

class EditProfileRepositoryImplementation implements EditProfileRepositoryAbstraction{

  final EditProfileRemoteDataSourceAbstraction editProfileRemoteDataSourceAbstraction;

  const EditProfileRepositoryImplementation({required this.editProfileRemoteDataSourceAbstraction});

  @override
  Future<Either<Failure, String?>> submitEdit({required String accessToken, required EditProfileEntity editProfileEntity,required EditImageStatus image, required CancelToken cancelToken}) async {
    try{
      final String? result = await editProfileRemoteDataSourceAbstraction.submitEdit(accessToken: accessToken, editProfileModel: EditProfileModel(firstname: editProfileEntity.firstname, lastname: editProfileEntity.lastname, countryCode: editProfileEntity.countryCode, countryKey: editProfileEntity.countryKey, phone: editProfileEntity.phone, pin: editProfileEntity.pin, id: editProfileEntity.id,),image: image, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, bool>> checkPhoneExistence({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken,}) async {
    try{
      final bool result = await editProfileRemoteDataSourceAbstraction.checkPhoneExistence(fullPhoneNumberWithPlusAndCountryKey: fullPhoneNumberWithPlusAndCountryKey,cancelToken:cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}