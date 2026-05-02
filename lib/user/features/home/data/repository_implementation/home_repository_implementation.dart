import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/failures/custom_failures/custom_failures.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/home/data/models/banner_model.dart';
import 'package:shopping/user/features/home/data/models/partition_model.dart';

import '../../domain/entities/partition_entity.dart';
import '../../domain/repository_abstraction/home_repository_abstraction.dart';
import '../data_source/home_remote_data_source_abstraction.dart';

class HomeRepositoryImplementation implements HomeRepositoryAbstraction {
  final HomeRemoteDataSourceAbstraction homeRemoteDataSourceAbstraction;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  const HomeRepositoryImplementation({
    required this.homeRemoteDataSourceAbstraction,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<AppError, List>> getBanners({
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result =
        await homeRemoteDataSourceAbstraction.getBanners(
          cancelToken: cancelToken,
        );

    return result.fold((error) async => Left(error), (response) async {
      final List<dynamic> banners = response.data['documents'] ?? <dynamic>[];

      final List<BannerModel> initialBanners = banners.map((banner) {
        final Map<String, dynamic> docFields = banner['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) =>
              MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
        );
        return BannerModel.fromJson(normalMapValues);
      }).toList();

      final List<Either<AppError, OfferWithRealProductsValues>> offersResult =
          await Future.wait(
            initialBanners.map((doc) async {
              return await sharedRepositoryImplementationMethods.fetchOffer(
                partition: doc.bannerOffer.offerPartition,
                brand: doc.bannerOffer.offerBrand,
                offerId: doc.bannerOffer.offerId,
                cancelToken: cancelToken,
              );
            }).toList(),
          );

      final List<OfferWithRealProductsValues> offerItems = [];
      final List<FetchOfferFailure> offerFailures = [];

      for (final element in offersResult) {
        if (element.isRight()) {
          final OfferWithRealProductsValues offerItem = element.getOrElse(
            () => throw Exception(),
          );
          offerItems.add(offerItem);
        } else if (element.isLeft()) {
          final AppError failure = element.swap().getOrElse(
            () => throw Exception(),
          );
          if (failure is FetchOfferFailure) {
            offerFailures.add(failure);
          } else {
            return Left(failure);
          }
        }
      }

      final List all = [...offerItems, ...offerFailures];

      return Right(all);
    });
  }

  @override
  Future<Either<AppError, List<PartitionEntity>>> getPartitions({
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result =
        await homeRemoteDataSourceAbstraction.getPartitions(
          cancelToken: cancelToken,
        );

    return result.fold((error) async => Left(error), (response) async {
      final List<dynamic> partitions =
          response.data['documents'] ?? <dynamic>[];

      final List<PartitionModel> finalPartitions = partitions.map((banner) {
        final Map<String, dynamic> docFields = banner['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) =>
              MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
        );
        return PartitionModel.fromJson(normalMapValues);
      }).toList();

      final finalResult = finalPartitions
          .map((partition) => partition.toEntity())
          .toList();

      return Right(finalResult);
    });
  }

  @override
  Future<Either<AppError, List>> getTopRated({
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result =
        await homeRemoteDataSourceAbstraction.getTopRated(
          cancelToken: cancelToken,
        );

    return result.fold((error) async => Left(error), (response) async {
      final List<dynamic> topRated = response.data['documents'] ?? <dynamic>[];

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
        }
        return ProductAddressHeadersModel.fromJson(normalMapValues);
      }).toList();

      final List<Either<AppError, RealValuesAbstractClass>> realTopRatedItems =
          await Future.wait(
            headersList.map((header) async {
              if (header is ProductAddressHeadersEntity) {
                final product = await sharedRepositoryImplementationMethods
                    .fetchProduct(
                      partition: header.productPartition,
                      brand: header.productBrand,
                      category: header.productCategory,
                      productId: header.productId,
                      cancelToken: cancelToken,
                    );

                return product.fold(
                  (failure) =>
                      Left(FetchProductFailure(productId: header.productId)),
                  (product) =>
                      Right(ProductWithRealValues(productEntity: product)),
                );
              }
              if (header is OfferAddressHeadersEntity) {
                final offerResult = await sharedRepositoryImplementationMethods
                    .fetchOffer(
                      partition: header.offerPartition,
                      brand: header.offerBrand,
                      offerId: header.offerId,
                      cancelToken: cancelToken,
                    );

                return offerResult.fold(
                  (failure) => Left(failure),
                  (offer) => Right(offer),
                );
              } else {
                return Left(
                  AppError(
                    message: "Invalid header type",
                    type: "INVALID_HEADER_TYPE",
                    errorCategory: ErrorCategory.system,
                  ),
                );
              }
            }),
          );

      final List<ProductWithRealValues> finalProducts = [];
      final List<FetchProductFailure> finalProductFailures = [];
      final List<OfferWithRealProductsValues> finalOffers = [];
      final List<FetchOfferFailure> finalOfferFailures = [];

      for (final element in realTopRatedItems) {
        if (element.isRight()) {
          final res = element.getOrElse(() => throw Exception());
          if (res is ProductWithRealValues) {
            finalProducts.add(res);
          } else if (res is OfferWithRealProductsValues) {
            finalOffers.add(res);
          }
        } else {
          final failure = element.swap().getOrElse(() => throw Exception());
          if (failure is FetchProductFailure) {
            finalProductFailures.add(failure);
          } else if (failure is FetchOfferFailure) {
            finalOfferFailures.add(failure);
          } else {
            return Left(failure);
          }
        }
      }

      final List all = [
        ...finalProducts,
        ...finalOffers,
        ...finalProductFailures,
        ...finalOfferFailures,
      ];

      return Right(all);
    });
  }
}
