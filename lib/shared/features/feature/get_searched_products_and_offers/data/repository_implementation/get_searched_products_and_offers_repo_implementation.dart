import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/features/feature/get_searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/feature/get_searched_products_and_offers/domain/repository_abstraction/get_searched_products_and_offers_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';

class GetSearchedProductsAndOffersRepoImplementation
    implements GetSearchedProductsAndOffersRepoAbstraction {
  final GetSearchedProductsAndOffersRemoteDataSourceAbstraction
      remoteDataSourceAbstraction;

  const GetSearchedProductsAndOffersRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, List<OfferOrProductAbstractClass>>>
      getSearchedProductsAndOffers({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<OfferOrProductAbstractClass> result =
          await remoteDataSourceAbstraction.getSearchedProductsAndOffers(
        accessToken: accessToken,
        searchText: searchText,
        cancelToken: cancelToken,
      );

      final List<OfferOrProductAbstractClass> finalResult = result.map((element) {
        if (element is ProductModel) {
          return ProductEntity(
            productId: element.productId,
            productFullStars: element.productFullStars,
            productHalfStars: element.productHalfStars,
            productEmptyStars: element.productEmptyStars,
            productDescription: element.productDescription,
            productImages: element.productImages,
            productName: element.productName,
            productPrice: element.productPrice,
            productPartition: element.productPartition,
            productBrand: element.productBrand,
            productCategory: element.productCategory,
            productSpecifies: element.productSpecifies,
            productAdditions: element.productAdditions,
            productMaxPieces: element.productMaxPieces,
          );
        } else if (element is OfferModel) {
          return OfferEntity(
            offerId: element.offerId,
            offerProducts: element.offerProducts,
            offerName: element.offerName,
            offerDescription: element.offerDescription,
            offerNewPrice: element.offerNewPrice,
            offerExpirationDate: element.offerExpirationDate,
            offerMaxPieces: element.offerMaxPieces,
            offerPartition: element.offerPartition,
            offerBrand: element.offerBrand,
            offerFullStars: element.offerFullStars,
            offerHalfStars: element.offerHalfStars,
            offerEmptyStars: element.offerEmptyStars,
          );
        } else {
          throw ArgumentError('Unknown element type: ${element.runtimeType}');
        }
      }).toList();

      return Right(finalResult);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

