import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/home/data/models/partition_model.dart';

import '../../user/core/failures/failure_abstract_class.dart';
import '../../user/features/brands/data/models/brand_model.dart';
import '../../user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';

class CreateBrandHelper {
  final DioHelper dioHelper;
  final FirebaseSharedService firebaseSharedService;

  CreateBrandHelper({
    required this.dioHelper,
    required this.firebaseSharedService,
  });

  Future<Either<AppError, Unit>> _createBrandDocument({
    required String accessToken,
    required BrandModel brandModel,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "fields": {
        BrandModel.brandIdEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandId,
        ),
        BrandModel.brandNameEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandName,
        ),
        BrandModel.brandImageEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandImage,
        ),
        BrandModel.brandCoverImageEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandCoverImage,
        ),
        BrandModel.brandDescriptionEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandDescription,
        ),
        BrandModel.brandPhoneEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandPhone,
        ),
        BrandModel.brandCountryKeyEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandCountryKey,
        ),
        BrandModel.brandCountryCodeEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandCountryCode,
        ),
        BrandModel.brandEmailEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandEmail,
        ),
        BrandModel.brandLatLngEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandLatLng,
        ),
        BrandModel.brandWrittenLocationEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandWrittenLocation,
        ),
        BrandModel.brandDeliveryEndPoint: FirestoreMapper.firestoreValue(
          BrandDeliveryModel(
            deliveryTimeFrom: brandModel.brandDelivery.deliveryTimeFrom,
            deliveryTimeTo: brandModel.brandDelivery.deliveryTimeTo,
            deliveryFee: brandModel.brandDelivery.deliveryFee,
            deliveryZones: brandModel.brandDelivery.deliveryZones,
          ).toMap(),
        ),
        BrandModel.isBrandVerifiedEndPoint: FirestoreMapper.firestoreValue(
          brandModel.isBrandVerified,
        ),
        BrandModel.brandOrdersRateEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandOrdersRate,
        ),
        BrandModel.brandRankEndPoint: FirestoreMapper.firestoreValue(
          brandModel.brandRank,
        ),
        BrandModel.isBrandOpenEndPoint: FirestoreMapper.firestoreValue(
          brandModel.isBrandOpen,
        ),
        BrandModel.brandPartitionEndPoint: FirestoreMapper.firestoreValue(
          PartitionModel(
            partitionId: brandModel.brandPartition.partitionId,
            partitionName: brandModel.brandPartition.partitionName,
            partitionImage: brandModel.brandPartition.partitionImage,
          ).toMap(),
        ),
      },
    };

    final result = await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${brandModel.brandPartition.partitionId}/${ServerEndPoints.brandsCollection}",
      data: data,
      accessToken: SpecialAccessToken(accessToken),
      options: Options(headers: {"Content-Type": "application/json"}),
      queryParameters: {"documentId": brandModel.brandId},
      cancelToken: cancelToken,
    );

    return result.fold((failure) => Left(failure), (response) => Right(unit));
  }

  Future<Either<AppError, LoginOrSignUpResultModel>> createBrand({
    required BrandModel brandModel,
    required String password,
    required File image,
    required File coverImage,
    required CancelToken cancelToken,
  }) async {
    throw UnimplementedError();
    // final Either<AppError, LoginOrSignUpResultModel> creationResult =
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

    // final Either<AppError, String>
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

    // final Either<AppError, String>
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

    // final Either<AppError, Unit> createDocBrand = await _createBrandDocument(
    //   accessToken: loginModel.accessToken,
    //   brandModel: brandModel,
    //   cancelToken: cancelToken,
    // );

    // return createDocBrand.fold(
    //   (AppError failure) => Left(failure),
    //   (_) => Right(loginModel),
    // );
  }
}
