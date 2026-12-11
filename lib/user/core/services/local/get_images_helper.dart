import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../../failures/failure_mapper.dart';
import '../../failures/media_failures/media_failure_mapper.dart';
import 'permission_handler.dart';

import 'package:material_ui/material_ui.dart';

class GetImagesHelper {
  final PermissionHandlerService permissionHandler;
  const GetImagesHelper({required this.permissionHandler});

  Future<Either<Failure, File>> getImage({
    required ImageSource imageSource,
    bool isCover = false,
  }) async {
    final Either<Failure, Unit> granted = await permissionHandler
        .requestPermission(
          type: imageSource == ImageSource.camera
              ? AppPermissionType.camera
              : AppPermissionType.gallery,
        );
    if (granted.isLeft()) {
      final Failure failure = granted.swap().getOrElse(
        () => throw StateError('Expected a permission failure'),
      );
      return Left(failure);
    }

    final Either<Failure, XFile> picked = await pickImage(
      imageSource: imageSource,
    );
    if (picked.isLeft()) {
      final Failure failure = picked.swap().getOrElse(
        () => throw StateError('Expected an image-picking failure'),
      );
      return Left(failure);
    }

    final XFile pickedImage = picked.getOrElse(
      () => throw StateError('Expected a picked image'),
    );
    final Either<Failure, CroppedFile> crop = await cropImage(
      pickedImage.path,
      isCover: isCover,
    );
    if (crop.isLeft()) {
      final Failure failure = crop.swap().getOrElse(
        () => throw StateError('Expected an image-cropping failure'),
      );
      return Left(failure);
    }

    final CroppedFile croppedFile = crop.getOrElse(
      () => throw StateError('Expected a cropped image'),
    );
    return Right(File(croppedFile.path));
  }

  Future<Either<Failure, XFile>> pickImage({
    required ImageSource imageSource,
  }) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: imageSource);
      if (pickedFile == null) {
        return Left(MediaFailureMapper.fromPickerCancellation());
      }
      return Right(pickedFile);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<Either<Failure, CroppedFile>> cropImage(
    String path, {
    bool isCover = false,
  }) async {
    try {
      final CroppedFile? result = await ImageCropper().cropImage(
        sourcePath: path,
        aspectRatio: isCover
            ? const CropAspectRatio(ratioX: 16, ratioY: 9)
            : const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Cropper',
            backgroundColor: Colors.black,
            activeControlsWidgetColor: Colors.green,
            toolbarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: isCover
                ? CropAspectRatioPreset.ratio16x9
                : CropAspectRatioPreset.square,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Cropper',
            aspectRatioLockEnabled: true,
            aspectRatioPickerButtonHidden: true,
            resetAspectRatioEnabled: false,
            minimumAspectRatio: 1.0,
          ),
        ],
      );

      if (result == null) {
        return Left(MediaFailureMapper.fromPickerCancellation());
      }
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
