import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/favorite/domain/repository_abstraction/favorite_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/features/get_item/data/get_item_remote_data_source_abstraction.dart';
import '../../../../../shared/features/get_item/domain/repository_abstraction/get_item_repository_abstraction.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_model.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_model.dart';

class FavoriteRepositoryImplementation implements FavoriteRepositoryAbstraction,GetItemRepositoryAbstraction{

  final FavoriteRemoteDataSourceAbstraction favoriteRemoteDataSourceAbstraction;
  final GetItemRemoteDataSourceAbstraction getItemRemoteDataSourceAbstraction;
  const FavoriteRepositoryImplementation({required this.favoriteRemoteDataSourceAbstraction,required this.getItemRemoteDataSourceAbstraction});

  @override
  Future<Either<Failure, Unit>> deleteFakeLike({required String accessToken,required String userId,required AddressHeadersAbstractClass addressHeaders, required CancelToken cancelToken})async {
    try{
      final Unit result = await favoriteRemoteDataSourceAbstraction.deleteFakeLike(accessToken: accessToken,userId: userId, addressHeaders: addressHeaders, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, OfferEntity>> getOffer({required String? accessToken,required OfferAddressHeadersEntity offerAddressHeadersEntity,required CancelToken cancelToken}) async {
    try{
      final OfferModel result = await getItemRemoteDataSourceAbstraction.getOffer(accessToken: accessToken,offerAddressHeadersModel: OfferAddressHeadersModel(offerPartition: offerAddressHeadersEntity.offerPartition, offerBrand: offerAddressHeadersEntity.offerBrand, offerId: offerAddressHeadersEntity.offerId,),cancelToken: cancelToken);
      return Right(
        OfferEntity(
          offerId: result.offerId,
          offerProducts: result.offerProducts,
          offerName: result.offerName,
          offerDescription: result.offerDescription,
          offerNewPrice: result.offerNewPrice,
          offerExpirationDate: result.offerExpirationDate,
          offerMaxPieces: result.offerMaxPieces,
          offerPartition: result.offerPartition,
          offerBrand: result.offerBrand,
          offerFullStars: result.offerFullStars,
          offerHalfStars: result.offerHalfStars,
          offerEmptyStars: result.offerEmptyStars,
        ),
      );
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

}