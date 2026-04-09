import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';
import 'package:shopping/user/features/edit_profile/domain/repository_abstraction/edit_profile_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/network_services/submit_edit_helper.dart';

class SubmitEditUseCase {
  final EditProfileRepositoryAbstraction repositoryAbstraction;
  const SubmitEditUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, String?>> call({
    required String accessToken,
    required EditProfileEntity editProfileEntity,
    required EditImageStatus image,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.submitEdit(
    accessToken: accessToken,
    editProfileEntity: editProfileEntity,
    image: image,
    cancelToken: cancelToken,
  );
}
