import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/edit_profile/data/data_source/edit_profile_remote_data_source_implementation.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';

abstract class EditProfileRepositoryAbstraction {
  Future<Either<Failure, String?>> submitEdit({
    required EditProfileEntity editProfileEntity,
    required EditImageStatus image,
    required CancelToken cancelToken,
  });
}
