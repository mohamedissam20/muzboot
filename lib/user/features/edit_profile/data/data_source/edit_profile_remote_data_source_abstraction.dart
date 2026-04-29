import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/edit_profile/data/data_source/edit_profile_remote_data_source_implementation.dart';
import '../model/edit_profile_model.dart';

abstract class EditProfileRemoteDataSourceAbstraction {
  Future<Either<AppError, String?>> submitEdit({
    required EditProfileModel editProfileModel,
    required EditImageStatus image,
    required CancelToken cancelToken,
  });
}
