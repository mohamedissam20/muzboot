import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/edit_profile/data/data_source/edit_profile_remote_data_source_implementation.dart';
import 'package:shopping/user/features/edit_profile/data/model/edit_profile_model.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';
import 'package:shopping/user/features/edit_profile/domain/repository_abstraction/edit_profile_repository_abstraction.dart';

import '../data_source/edit_profile_remote_data_source_abstraction.dart';

class EditProfileRepositoryImplementation
    implements EditProfileRepositoryAbstraction {
  final EditProfileRemoteDataSourceAbstraction
  editProfileRemoteDataSourceAbstraction;

  const EditProfileRepositoryImplementation({
    required this.editProfileRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, String?>> submitEdit({
    required EditProfileEntity editProfileEntity,
    required EditImageStatus image,
    required CancelToken cancelToken,
  }) {
    return editProfileRemoteDataSourceAbstraction
        .submitEdit(
          editProfileModel: EditProfileModel(
            firstname: editProfileEntity.firstname,
            lastname: editProfileEntity.lastname,
            countryCode: editProfileEntity.countryCode,
            countryKey: editProfileEntity.countryKey,
            phone: editProfileEntity.phone,
            pin: editProfileEntity.pin,
            id: editProfileEntity.id,
          ),
          image: image,
          cancelToken: cancelToken,
        );
  }
}
