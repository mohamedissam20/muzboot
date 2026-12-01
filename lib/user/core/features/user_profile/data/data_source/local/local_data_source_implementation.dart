import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/media_failures/media_failures.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/models/profile_image_data_model.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  static const int maximumImageBytes = 5242880;

  @override
  Future<Either<Failure, ProfileImageDataModel>> readProfileImage({
    required String imagePath,
    required String mimeType,
  }) async {
    final String imageExtension = switch (mimeType) {
      'image/jpeg' => 'jpg',
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => '',
    };
    if (imageExtension.isEmpty) {
      return Left(
        MediaDecodeFailure(
          rawError: FormatException('Unsupported profile image type'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    try {
      final File imageFile = File(imagePath);
      final bool exists = await imageFile.exists();
      if (!exists) {
        return Left(
          MediaDecodeFailure(
            rawError: FileSystemException('Profile image was not found'),
            stackTrace: StackTrace.current,
          ),
        );
      }

      final Uint8List imageBytes = await imageFile.readAsBytes();
      if (imageBytes.isEmpty || imageBytes.length > maximumImageBytes) {
        return Left(
          MediaFailure(
            message: 'Choose an image smaller than 5 MB',
            rawError: StateError('Profile image size was outside the limit'),
            stackTrace: StackTrace.current,
          ),
        );
      }

      return Right(
        ProfileImageDataModel(
          bytes: imageBytes,
          mimeType: mimeType,
          extension: imageExtension,
        ),
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }
}
