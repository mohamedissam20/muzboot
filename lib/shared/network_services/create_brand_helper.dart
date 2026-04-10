import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/network_services/upload_image_mixin.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_model.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import '../shared_entities_and_models/brand/brand_model.dart';
import '../shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import 'firebase_helpers.dart';

class CreateBrandHelper
    with
        ToFirestoreValueMixin,
        UploadImageMixin,
        SignUpWithEmailAndPasswordMixin {
  final Dio dio;

  CreateBrandHelper({required this.dio});

  Future<Either<Failure, Unit>> _createBrandDocument({
    required String accessToken,
    required BrandModel brandModel,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "fields": {
        BrandModel.brandIdEndPoint: firestoreValue(brandModel.brandId),
        BrandModel.brandNameEndPoint: firestoreValue(brandModel.brandName),
        BrandModel.brandImageEndPoint: firestoreValue(brandModel.brandImage),
        BrandModel.brandCoverImageEndPoint: firestoreValue(
          brandModel.brandCoverImage,
        ),
        BrandModel.brandDescriptionEndPoint: firestoreValue(
          brandModel.brandDescription,
        ),
        BrandModel.brandPhoneEndPoint: firestoreValue(brandModel.brandPhone),
        BrandModel.brandCountryKeyEndPoint: firestoreValue(
          brandModel.brandCountryKey,
        ),
        BrandModel.brandCountryCodeEndPoint: firestoreValue(
          brandModel.brandCountryCode,
        ),
        BrandModel.brandEmailEndPoint: firestoreValue(brandModel.brandEmail),
        BrandModel.brandLatLngEndPoint: firestoreValue(brandModel.brandLatLng),
        BrandModel.brandWrittenLocationEndPoint: firestoreValue(
          brandModel.brandWrittenLocation,
        ),
        BrandModel.brandDeliveryEndPoint: firestoreValue(
          BrandDeliveryModel(
            deliveryTimeFrom: brandModel.brandDelivery.deliveryTimeFrom,
            deliveryTimeTo: brandModel.brandDelivery.deliveryTimeTo,
            deliveryFee: brandModel.brandDelivery.deliveryFee,
            deliveryZones: brandModel.brandDelivery.deliveryZones,
          ).toMap(),
        ),
        BrandModel.isBrandVerifiedEndPoint: firestoreValue(
          brandModel.isBrandVerified,
        ),
        BrandModel.brandOrdersRateEndPoint: firestoreValue(
          brandModel.brandOrdersRate,
        ),
        BrandModel.brandRankEndPoint: firestoreValue(brandModel.brandRank),
        BrandModel.isBrandOpenEndPoint: firestoreValue(brandModel.isBrandOpen),
        BrandModel.brandPartitionEndPoint: firestoreValue(
          PartitionModel(
            partitionId: brandModel.brandPartition.partitionId,
            partitionName: brandModel.brandPartition.partitionName,
            partitionImage: brandModel.brandPartition.partitionImage,
          ).toMap(),
        ),
      },
    };

    try {
      await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${brandModel.brandPartition.partitionId}/${ServerEndPoints.brandsCollection}",
        data: data,
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": 'Bearer $accessToken',
          },
        ),
        queryParameters: {"documentId": brandModel.brandId},
        cancelToken: cancelToken,
      );
      return Right(unit);
    } on DioException catch (e) {
      print('CreateBrand Firestore error status: ${e.response?.statusCode}');
      print('CreateBrand Firestore error data: ${e.response?.data}');
      return Left(FailureMapper.fromException(e));
    } on Exception catch (e) {
      print(e);
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, LoginOrSignUpResultModel>> createBrand({
    required BrandModel brandModel,
    required String password,
    required File image,
    required File coverImage,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, LoginOrSignUpResultModel> creationResult =
        await signUpWithEmailAndPassword(
          dio: dio,
          email: brandModel.brandEmail,
          password: password,
          cancelToken: cancelToken,
          isBrand: false,
        );

    final LoginOrSignUpResultModel loginModel;

    if (creationResult.isLeft()) {
      final Failure failure = creationResult.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(failure);
    } else {
      loginModel = creationResult.getOrElse(() => throw Exception());
      brandModel = brandModel.copyWith(brandId: loginModel.createdId);
    }

    final Either<Failure, String> uploadBrandMainImage = await uploadImage(
      fullPath:
          "${ServerEndPoints.partitionsImagesFolder}/${brandModel.brandPartition.partitionId}/${ServerEndPoints.brandsImagesFolder}/${brandModel.brandId}/${ServerEndPoints.brandMainImageFolder}",
      image: image,
      cancelToken: cancelToken,
      accessToken: loginModel.accessToken,
      dio: dio,
    );

    final String brandMainImageUrl;

    if (uploadBrandMainImage.isLeft()) {
      final Failure failure = uploadBrandMainImage.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(failure);
    } else {
      brandMainImageUrl = uploadBrandMainImage.getOrElse(
        () => throw Exception(),
      );
    }

    final Either<Failure, String> uploadBrandCoverImage = await uploadImage(
      fullPath:
          "${ServerEndPoints.partitionsImagesFolder}/${brandModel.brandPartition.partitionId}/${ServerEndPoints.brandsImagesFolder}/${brandModel.brandId}/${ServerEndPoints.brandCoverImageFolder}",
      image: coverImage,
      cancelToken: cancelToken,
      accessToken: loginModel.accessToken,
      dio: dio,
    );

    final String brandCoverImageUrl;

    if (uploadBrandCoverImage.isLeft()) {
      final Failure failure = uploadBrandCoverImage.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(failure);
    } else {
      brandCoverImageUrl = uploadBrandCoverImage.getOrElse(
        () => throw Exception(),
      );
    }

    brandModel = brandModel.copyWith(
      brandImage: brandMainImageUrl,
      brandCoverImage: brandCoverImageUrl,
    );

    final Either<Failure, Unit> createDocBrand = await _createBrandDocument(
      accessToken: loginModel.accessToken,
      brandModel: brandModel,
      cancelToken: cancelToken,
    );

    return createDocBrand.fold(
      (Failure failure) => Left(failure),
      (_) => Right(loginModel),
    );
  }
}
