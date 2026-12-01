import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/data/models/profile_image_data_model.dart';

abstract class LocalDataSourceAbstraction {
  Future<Either<Failure, ProfileImageDataModel>> readProfileImage({
    required String imagePath,
    required String mimeType,
  });
}
