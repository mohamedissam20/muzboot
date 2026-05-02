import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/edit_profile/data/repository_implementation/edit_profile_repository_implementation.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';
import 'package:shopping/user/features/edit_profile/domain/repository_abstraction/edit_profile_repository_abstraction.dart';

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
