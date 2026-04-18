import 'package:dio/dio.dart';
import 'package:shopping/user/features/edit_profile/data/data_source/edit_profile_remote_data_source_implementation.dart';
import '../model/edit_profile_model.dart';

abstract class EditProfileRemoteDataSourceAbstraction {
  Future<String?> submitEdit({
    required EditProfileModel editProfileModel,
    required EditImageStatus image,
    required CancelToken cancelToken,
  });
}
