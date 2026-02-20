import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';
import 'package:shopping/user/features/brand_items/data/data_source/brand_items_remote_data_source_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';
import 'package:shopping/user/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';

import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/features/get_item/data/get_item_remote_data_source_abstraction.dart';
import '../../../../../shared/features/get_item/domain/repository_abstraction/get_item_repository_abstraction.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_entity.dart';

class BrandItemsRepositoryImplementation implements BrandItemsRepositoryAbstraction,GetItemRepositoryAbstraction{

  final BrandItemsRemoteDataSourceAbstraction brandItemsRemoteDataSourceAbstraction;
  final GetItemRemoteDataSourceAbstraction getItemRemoteDataSourceAbstraction;

  const BrandItemsRepositoryImplementation({
    required this.brandItemsRemoteDataSourceAbstraction,
    required this.getItemRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, OfferListAndLoadMoreEntity>> getBrandOffers({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken}) async {
    try{
      final OfferListAndLoadMoreEntity result = await brandItemsRemoteDataSourceAbstraction.getBrandOffers(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken,);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getCategories({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken}) async {
    try{
      final List<String> result = await brandItemsRemoteDataSourceAbstraction.getCategories(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken,);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, ProductListAndLoadMoreEntity>> getCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required CancelToken cancelToken}) async {
    try{
      final ProductListAndLoadMoreEntity result = await brandItemsRemoteDataSourceAbstraction.getCategoryProducts(accessToken: accessToken, partitionId: partitionId, brandId: brandId, categoryId: categoryId, cancelToken: cancelToken,);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<OfferOrProductAbstractClass>>> getSearchedProductsAndOffers({required String? accessToken,required String searchText, required CancelToken cancelToken}) async {
    try{
      final List<OfferOrProductAbstractClass> result = await brandItemsRemoteDataSourceAbstraction.getSearchedProductsAndOffers(accessToken: accessToken,searchText: searchText, cancelToken: cancelToken,);

      final List<OfferOrProductAbstractClass> finalResult = result.map((element){
        if(element is ProductModel) {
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
        }
        else if(element is OfferModel){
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
        }
        else{
          throw ArgumentError("Unknown element type: ${element.runtimeType}");
        }
      }).toList();

      return Right(finalResult);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({required String? accessToken, required String partitionId, required String brandId, required int brandOffersListLength, required CancelToken cancelToken}) async {
    try{
      final OfferListAndLoadMoreEntity result = await brandItemsRemoteDataSourceAbstraction.loadMoreBrandOffers(accessToken: accessToken, partitionId: partitionId, brandId: brandId, brandOffersListLength: brandOffersListLength, cancelToken: cancelToken,);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, ProductListAndLoadMoreEntity>> loadMoreCategoryProducts({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required int categoryProductsListLength, required CancelToken cancelToken})async {
    try{
      final ProductListAndLoadMoreEntity result = await brandItemsRemoteDataSourceAbstraction.loadMoreCategoryProducts(accessToken: accessToken, partitionId: partitionId, brandId: brandId, categoryId: categoryId, categoryProductsListLength: categoryProductsListLength, cancelToken: cancelToken,);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, ProductEntity>> getProduct({required String? accessToken,required ProductAddressHeadersEntity productAddressHeadersEntity, required CancelToken cancelToken}) async {
    try{
      final ProductModel result = await getItemRemoteDataSourceAbstraction.getProduct(accessToken: accessToken,productAddressHeadersModel: ProductAddressHeadersModel(productPartition: productAddressHeadersEntity.productPartition, productBrand: productAddressHeadersEntity.productBrand, productCategory: productAddressHeadersEntity.productCategory, productId: productAddressHeadersEntity.productId,),cancelToken: cancelToken);
      return Right(
        ProductEntity(
          productId: result.productId,
          productFullStars: result.productFullStars,
          productHalfStars: result.productHalfStars,
          productEmptyStars: result.productEmptyStars,
          productDescription: result.productDescription,
          productImages: result.productImages,
          productName: result.productName,
          productPrice: result.productPrice,
          productPartition: result.productPartition,
          productBrand: result.productBrand,
          productCategory: result.productCategory,
          productSpecifies: result.productSpecifies,
          productAdditions: result.productAdditions,
          productMaxPieces: result.productMaxPieces,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, OfferEntity>> getOffer({required String? accessToken, required OfferAddressHeadersEntity offerAddressHeadersEntity, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

}