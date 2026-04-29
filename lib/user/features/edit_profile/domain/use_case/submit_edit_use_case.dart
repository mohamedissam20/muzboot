import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/edit_profile/data/data_source/edit_profile_remote_data_source_implementation.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';
import 'package:shopping/user/features/edit_profile/domain/repository_abstraction/edit_profile_repository_abstraction.dart';

import '../../../../core/failures/failure_abstract_class.dart';

class SubmitEditUseCase {
  final EditProfileRepositoryAbstraction repositoryAbstraction;
  const SubmitEditUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, String?>> call({
    required EditProfileEntity editProfileEntity,
    required EditImageStatus image,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.submitEdit(
    editProfileEntity: editProfileEntity,
    image: image,
    cancelToken: cancelToken,
  );
}
