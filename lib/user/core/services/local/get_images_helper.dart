import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopping/user/core/failures/argument_error_failure.dart';
import 'package:shopping/user/core/failures/format_and_file_system_failures.dart';
import 'package:shopping/user/core/failures/image_failure.dart';
import 'package:shopping/user/core/failures/out_of_memory_failure.dart';
import 'permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/platform_failure.dart';
import 'package:shopping/user/core/failures/unknown_failure.dart';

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
    return await granted.fold((Failure failure) => Left(failure), (_) async {
      final Either<Failure, XFile> picked = await _pickImage(
        imageSource: imageSource,
      );
      return await picked.fold((Failure failure) => Left(failure), (
        XFile pickedImage,
      ) async {
        final Either<Failure, CroppedFile> crop = await _cropImage(
          pickedImage.path,
          isCover: isCover,
        );
        return crop.fold(
          (Failure failure) => Left(failure),
          (CroppedFile croppedFile) => Right(File(croppedFile.path)),
        );
      });
    });
  }

  Future<Either<Failure, XFile>> _pickImage({
    required ImageSource imageSource,
  }) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: imageSource);
      if (pickedFile == null) {
        return Left(CancelImageFailure('No image Has been selected'));
      }
      return Right(pickedFile);
    } on PlatformException catch (e) {
      return Left(
        PlatformFailure(e.message ?? 'Platform Failure', code: e.code),
      );
    } on FileSystemException catch (e) {
      return Left(FileSystemFailure(e.message));
    } on ArgumentError catch (e) {
      return Left(ArgumentErrorFailure(e.message));
    } on FormatException catch (e) {
      return Left(FormatFailure(e.message));
    } on OutOfMemoryError catch (e) {
      return Left(OutOfMemoryFailure(e.toString()));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, CroppedFile>> _cropImage(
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
        return Left(CancelImageFailure('No image Has been selected'));
      }
      return Right(result);
    } on PlatformException catch (e) {
      return Left(
        PlatformFailure(e.message ?? 'Platform Failure', code: e.code),
      );
    } on FileSystemException catch (e) {
      return Left(FileSystemFailure(e.message));
    } on ArgumentError catch (e) {
      return Left(ArgumentErrorFailure(e.message));
    } on FormatException catch (e) {
      return Left(FormatFailure(e.message));
    } on OutOfMemoryError catch (e) {
      return Left(OutOfMemoryFailure(e.toString()));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
