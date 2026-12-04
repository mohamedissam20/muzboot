import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';

import '../../user/features/brands/data/models/brand_model.dart';
import '../../user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';

class CreateBrandHelper {
  final DioHelper dioHelper;

  CreateBrandHelper({required this.dioHelper});

  Future<Either<Failure, LoginOrSignUpResultModel>> createBrand({
    required BrandModel brandModel,
    required String password,
    required File image,
    required File coverImage,
    required CancelToken cancelToken,
  }) async {
    throw UnimplementedError();
    // final Either<Failure, LoginOrSignUpResultModel> creationResult =
    //     await firebaseSharedService.signUpWithEmailAndPassword(
    //       email: brandModel.brandEmail,
    //       password: password,
    //       cancelToken: cancelToken,
    //       isBrand: false,
    //     );

    // final LoginOrSignUpResultModel loginModel;

    // if (creationResult.isLeft()) {
    //   final Failure failure = creationResult.swap().getOrElse(
    //     () => throw Exception(),
    //   );
    //   return Left(failure);
    // } else {
    //   loginModel = creationResult.getOrElse(() => throw Exception());
    //   brandModel = brandModel.copyWith(brandId: loginModel.createdId);
    // }

    // final Either<Failure, String>
    // uploadBrandMainImage = await dioHelper.uploadImage(
    //   fullPath:
    //       "${ServerEndPoints.partitionsImagesFolder}/${brandModel.brandPartition.partitionId}/${ServerEndPoints.brandsImagesFolder}/${brandModel.brandId}/${ServerEndPoints.brandMainImageFolder}",
    //   image: image,
    //   cancelToken: cancelToken,
    //   accessToken: SpecialAccessToken(loginModel.accessToken),
    // );

    // final String brandMainImageUrl;

    // if (uploadBrandMainImage.isLeft()) {
    //   final Failure failure = uploadBrandMainImage.swap().getOrElse(
    //     () => throw Exception(),
    //   );
    //   return Left(failure);
    // } else {
    //   brandMainImageUrl = uploadBrandMainImage.getOrElse(
    //     () => throw Exception(),
    //   );
    // }

    // final Either<Failure, String>
    // uploadBrandCoverImage = await dioHelper.uploadImage(
    //   fullPath:
    //       "${ServerEndPoints.partitionsImagesFolder}/${brandModel.brandPartition.partitionId}/${ServerEndPoints.brandsImagesFolder}/${brandModel.brandId}/${ServerEndPoints.brandCoverImageFolder}",
    //   image: coverImage,
    //   cancelToken: cancelToken,
    //   accessToken: SpecialAccessToken(loginModel.accessToken),
    // );

    // final String brandCoverImageUrl;

    // if (uploadBrandCoverImage.isLeft()) {
    //   final Failure failure = uploadBrandCoverImage.swap().getOrElse(
    //     () => throw Exception(),
    //   );
    //   return Left(failure);
    // } else {
    //   brandCoverImageUrl = uploadBrandCoverImage.getOrElse(
    //     () => throw Exception(),
    //   );
    // }

    // brandModel = brandModel.copyWith(
    //   brandImage: brandMainImageUrl,
    //   brandCoverImage: brandCoverImageUrl,
    // );

    // final Either<Failure, Unit> createDocBrand = await _createBrandDocument(
    //   accessToken: loginModel.accessToken,
    //   brandModel: brandModel,
    //   cancelToken: cancelToken,
    // );

    // return createDocBrand.fold(
    //   (Failure failure) => Left(failure),
    //   (_) => Right(loginModel),
    // );
  }
}
