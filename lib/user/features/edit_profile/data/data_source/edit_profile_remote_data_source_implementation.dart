import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/edit_profile/network/submit_edit_helper.dart';
import 'package:shopping/user/features/edit_profile/data/data_source/edit_profile_remote_data_source_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../model/edit_profile_model.dart';

class EditProfileRemoteDataSourceImplementation
    implements EditProfileRemoteDataSourceAbstraction {
  final SubmitEditHelper submitEditHelper;

  const EditProfileRemoteDataSourceImplementation({
    required this.submitEditHelper,
  });

  @override
  Future<String?> submitEdit({
    required String accessToken,
    required EditProfileModel editProfileModel,
    required EditImageStatus image,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, String?> result = await submitEditHelper.submitEdit(
      accessToken: accessToken,
      editProfileModel: editProfileModel,
      image: image,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (String? imageUrl) => imageUrl,
    );
  }
}
