import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';
import 'package:shopping/user/features/edit_profile/domain/repository_abstraction/edit_profile_repository_abstraction.dart';

import '../data_source/edit_profile_remote_data_source_abstraction.dart';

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

class EditProfileRepositoryImplementation
    implements EditProfileRepositoryAbstraction {
  final EditProfileRemoteDataSourceAbstraction
  editProfileRemoteDataSourceAbstraction;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  const EditProfileRepositoryImplementation({
    required this.editProfileRemoteDataSourceAbstraction,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<Failure, String?>> submitEdit({
    required EditProfileEntity editProfileEntity,
    required EditImageStatus image,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> baseFields = {
      UserModel.firstnameEndPoint: FirestoreMapper.firestoreValue(
        editProfileEntity.firstname,
      ),
      UserModel.lastnameEndPoint: FirestoreMapper.firestoreValue(
        editProfileEntity.lastname,
      ),
      UserModel.phoneEndPoint: FirestoreMapper.firestoreValue(
        editProfileEntity.phone,
      ),
      UserModel.pinEndPoint: FirestoreMapper.firestoreValue(
        editProfileEntity.pin,
      ),
      UserModel.countryKeyEndPoint: FirestoreMapper.firestoreValue(
        editProfileEntity.countryKey,
      ),
      UserModel.countryCodeEndPoint: FirestoreMapper.firestoreValue(
        editProfileEntity.countryCode,
      ),
    };

    String? imageUrl;

    if (image is NewImage) {
      final Either<Failure, String>
      uploadImageResult = await sharedRepositoryImplementationMethods.uploadImage(
        fullPath:
            "${ServerEndPoints.userImageEndPoint}/${editProfileEntity.id}/${ServerEndPoints.userImageFolder}/${image.croppedImage.path}",
        image: image.croppedImage,
        cancelToken: cancelToken,
        accessToken: "AppConstants.accessToken" ?? '',
      );
      if (uploadImageResult.isLeft()) {
        final Failure failure = uploadImageResult.swap().getOrElse(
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
    final Either<Failure, Response> result =
        await editProfileRemoteDataSourceAbstraction.submitEdit(
          userId: editProfileEntity.id,
          data: data,
          fieldPaths: baseFields.keys.toList()..sort(),
          cancelToken: cancelToken,
        );

    return result.fold((Failure failure) => Left(failure), (Response response) {
      if (image is NewImage) {
        return Right(imageUrl);
      } else if (image is OldImage) {
        return Right(image.oldImage);
      } else {
        return Right(null);
      }
    });
  }
}
