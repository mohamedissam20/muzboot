import 'dart:io';

import 'package:shopping/shared/failures/unknown_failure.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/upload_image_mixin.dart';

import '../data/model/edit_profile_model.dart';
import '../../../../shared/failures/failure_mapper.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import '../../../core/features/get_user_data/data/models/user_model.dart';
import '../../../../shared/failures/failure_abstract_class.dart';
import 'package:dio/dio.dart';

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

class SubmitEditHelper with ToFirestoreValueMixin, UploadImageMixin {
  final Dio dio;
  SubmitEditHelper({required this.dio});

  Future<Either<Failure, String?>> submitEdit({
    required String accessToken,
    required EditProfileModel editProfileModel,
    required EditImageStatus image,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> baseFields = {
      UserModel.firstnameEndPoint: firestoreValue(editProfileModel.firstname),
      UserModel.lastnameEndPoint: firestoreValue(editProfileModel.lastname),
      UserModel.phoneEndPoint: firestoreValue(editProfileModel.phone),
      UserModel.pinEndPoint: firestoreValue(editProfileModel.pin),
      UserModel.countryKeyEndPoint: firestoreValue(editProfileModel.countryKey),
      UserModel.countryCodeEndPoint: firestoreValue(
        editProfileModel.countryCode,
      ),
    };

    String? imageUrl;

    if (image is NewImage) {
      final Either<Failure, String> uploadImageResult = await uploadImage(
        fullPath:
            "${ServerEndPoints.userImageEndPoint}/${editProfileModel.id}/${ServerEndPoints.userImageFolder}",
        image: image.croppedImage,
        cancelToken: cancelToken,
        accessToken: accessToken,
        dio: dio,
      );
      if (uploadImageResult.isLeft()) {
        return uploadImageResult.fold(
          Left.new,
          (_) => Left(UnknownFailure("Unexpected")),
        );
      }
      imageUrl = uploadImageResult.getOrElse(() => "");
      baseFields[UserModel.imageEndPoint] = firestoreValue(imageUrl);
    } else if (image is RemoveImage) {
      baseFields[UserModel.imageEndPoint] = firestoreValue(null);
    }

    final Map<String, dynamic> data = {"fields": baseFields};

    try {
      await dio.patch(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/${editProfileModel.id}",
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": 'Bearer $accessToken',
          },
        ),
        queryParameters: {
          "updateMask.fieldPaths": baseFields.keys.toList()..sort(),
        },
        data: data,
        cancelToken: cancelToken,
      );
      if (image is NewImage) {
        return Right(imageUrl);
      } else if (image is OldImage) {
        return Right(image.oldImage);
      } else {
        return Right(null);
      }
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
