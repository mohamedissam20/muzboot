import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';

import '../../../../../shared/network_services/submit_edit_helper.dart';

abstract class EditProfileRepositoryAbstraction{
  Future<Either<Failure,String?>> submitEdit({required String accessToken,required EditProfileEntity editProfileEntity,required EditImageStatus image,required CancelToken cancelToken,});
  Future<Either<Failure,bool>> checkPhoneExistence({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken,});
}