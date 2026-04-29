import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/edit_profile/data/data_source/edit_profile_remote_data_source_abstraction.dart';

import '../../../../core/failures/failure_mapper.dart';
import '../model/edit_profile_model.dart';

abstract class EditImageStatus {
  const EditImageStatus();
}

class NewImage extends EditImageStatus {
  final File croppedImage;
  const NewImage({required this.croppedImage});
}

class OldImage extends EditImageStatus {
  final String oldImage;
  const OldImage({required this.oldImage});
}

class RemoveImage extends EditImageStatus {}

class EditProfileRemoteDataSourceImplementation
    implements EditProfileRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final FirebaseSharedService firebaseSharedService;

  const EditProfileRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.firebaseSharedService,
  });

  @override
  Future<Either<AppError, String?>> submitEdit({
    required EditProfileModel editProfileModel,
    required EditImageStatus image,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> baseFields = {
      UserModel.firstnameEndPoint: FirestoreMapper.firestoreValue(
        editProfileModel.firstname,
      ),
      UserModel.lastnameEndPoint: FirestoreMapper.firestoreValue(
        editProfileModel.lastname,
      ),
      UserModel.phoneEndPoint: FirestoreMapper.firestoreValue(
        editProfileModel.phone,
      ),
      UserModel.pinEndPoint: FirestoreMapper.firestoreValue(
        editProfileModel.pin,
      ),
      UserModel.countryKeyEndPoint: FirestoreMapper.firestoreValue(
        editProfileModel.countryKey,
      ),
      UserModel.countryCodeEndPoint: FirestoreMapper.firestoreValue(
        editProfileModel.countryCode,
      ),
    };

    String? imageUrl;

    if (image is NewImage) {
      final Either<AppError, String>
      uploadImageResult = await firebaseSharedService.uploadImage(
        fullPath:
            "${ServerEndPoints.userImageEndPoint}/${editProfileModel.id}/${ServerEndPoints.userImageFolder}",
        image: image.croppedImage,
        cancelToken: cancelToken,
      );
      if (uploadImageResult.isLeft()) {
        final AppError failure = uploadImageResult.swap().getOrElse(
          () => throw Exception(),
        );
        return Left(failure);
      }
      imageUrl = uploadImageResult.getOrElse(() => "");
      baseFields[UserModel.imageEndPoint] = FirestoreMapper.firestoreValue(
        imageUrl,
      );
    } else if (image is RemoveImage) {
      baseFields[UserModel.imageEndPoint] = FirestoreMapper.firestoreValue(
        null,
      );
    }

    final Map<String, dynamic> data = {"fields": baseFields};
    final Either<AppError, Response> result = await dioHelper.patchAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/${editProfileModel.id}",
      queryParameters: {
        "updateMask.fieldPaths": baseFields.keys.toList()..sort(),
      },
      data: data,
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (Response response) {
        if (image is NewImage) {
          return Right(imageUrl);
        } else if (image is OldImage) {
          return Right(image.oldImage);
        } else {
          return Right(null);
        }
      },
    );
  }
}
