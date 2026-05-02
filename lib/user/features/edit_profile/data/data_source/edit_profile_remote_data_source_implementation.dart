import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/edit_profile/data/data_source/edit_profile_remote_data_source_abstraction.dart';

class EditProfileRemoteDataSourceImplementation
    implements EditProfileRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  const EditProfileRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<AppError, Response>> submitEdit({
    required String userId,
    required Map<String, dynamic> data,
    required List<String> fieldPaths,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.patchAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId",
      queryParameters: {"updateMask.fieldPaths": fieldPaths},
      data: data,
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }
}
