import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/home/data/data_source/home_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/home/data/models/banner_model.dart';

import '../../../../core/failures/failure_mapper.dart';
import '../../domain/entities/banners_with_real_offer_values.dart';
import '../models/partition_model.dart';

class HomeRemoteDataSourceImplementation
    implements HomeRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final FirebaseSharedService firebaseSharedService;

  HomeRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.firebaseSharedService,
  });

  @override
  Future<List<BannersWithRealOfferValues>> getBanners({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.bannersCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (Response response) async {
        final List banners = response.data["documents"] ?? [];

        final List<BannerModel> initialBanners = banners.map((banner) {
          final Map<String, dynamic> docFields = banner['fields'];
          final Map<String, dynamic> normalMapValues = docFields.map(
            (String k, v) =>
                MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
          );
          return BannerModel.fromJson(normalMapValues);
        }).toList();

        final List<BannersWithRealOfferValues?> finalBanners =
            await Future.wait(
              initialBanners.map((banner) async {
                final CancelToken ct = CancelToken();
                final offerWithReal = await firebaseSharedService.fetchOffer(
                  partition: banner.bannerOffer.offerPartition,
                  brand: banner.bannerOffer.offerBrand,
                  offerId: banner.bannerOffer.offerId,
                  cancelToken: ct,
                );

                if (offerWithReal == null) return null;

                return BannersWithRealOfferValues(
                  bannerImage: banner.bannerImage,
                  bannerOffer: offerWithReal,
                );
              }),
            );

        return finalBanners.whereType<BannersWithRealOfferValues>().toList();
      },
    );
  }

  @override
  Future<List<PartitionModel>> getPartitions({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (Response response) {
        List partitions = response.data["documents"] ?? [];

        List<PartitionModel> finalPartitions = partitions.map((banner) {
          final Map<String, dynamic> docFields = banner['fields'];
          final Map<String, dynamic> normalMapValues = docFields.map(
            (String k, v) =>
                MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
          );
          return PartitionModel.fromJson(normalMapValues);
        }).toList();

        return finalPartitions;
      },
    );
  }

  @override
  Future<List<RealValuesAbstractClass>> getTopRated({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.topRatedCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (Response response) async {
        final List topRated = response.data["documents"] ?? [];

        final List<dynamic> headersList = topRated.map((banner) {
          final Map<String, dynamic> docFields = banner['fields'];
          final Map<String, dynamic> normalMapValues = docFields.map(
            (String k, v) =>
                MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
          );
          if (normalMapValues[AppConstants
                  .isOfferCheckToHelpLikesAndCartAndSearchAndTopRated] ==
              true) {
            return OfferAddressHeadersModel.fromJson(normalMapValues);
          } else {
            return ProductAddressHeadersModel.fromJson(normalMapValues);
          }
        }).toList();

        final List<RealValuesAbstractClass?> realTopRatedItems =
            await Future.wait(
              headersList.map((header) async {
                final CancelToken ct = CancelToken();

                if (header is ProductAddressHeadersEntity) {
                  final productModel = await firebaseSharedService.fetchProduct(
                    partition: header.productPartition,
                    brand: header.productBrand,
                    category: header.productCategory,
                    productId: header.productId,
                    cancelToken: ct,
                  );

                  if (productModel == null) return null;

                  return ProductWithRealValues(productEntity: productModel);
                } else if (header is OfferAddressHeadersEntity) {
                  return await firebaseSharedService.fetchOffer(
                    partition: header.offerPartition,
                    brand: header.offerBrand,
                    offerId: header.offerId,
                    cancelToken: ct,
                  );
                }
                return null;
              }),
            );

        return realTopRatedItems.whereType<RealValuesAbstractClass>().toList();
      },
    );
  }
}
