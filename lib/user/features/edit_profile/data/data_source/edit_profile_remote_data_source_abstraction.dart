import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../../shared/network_services/submit_edit_helper.dart';
import '../model/edit_profile_model.dart';

abstract class EditProfileRemoteDataSourceAbstraction{
  Future<String?> submitEdit({required String accessToken,required EditProfileModel editProfileModel,required EditImageStatus image,required CancelToken cancelToken,});
  Future<bool> checkPhoneExistence({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken,});
}