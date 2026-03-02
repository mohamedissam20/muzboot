import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/offer/cart_offer_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/offer/cart_offer_model.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/product/cart_product_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/product/cart_product_model.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/features/get_item/data/get_item_remote_data_source_abstraction.dart';
import '../../../../../shared/features/get_item/domain/repository_abstraction/get_item_repository_abstraction.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_model.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_model.dart';

class CartRepositoryImplementation implements CartRepositoryAbstraction,GetItemRepositoryAbstraction{
  final CartRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final GetItemRemoteDataSourceAbstraction getItemsRemoteDataSourceAbstraction;
  const CartRepositoryImplementation({required this.remoteDataSourceAbstraction,required this.getItemsRemoteDataSourceAbstraction});

  @override
  Future<Either<Failure, List<CartItem>>> getCartItems({required String accessToken, required String userId, required CancelToken cancelToken}) async {
    try{
      final List<CartItem> result = await remoteDataSourceAbstraction.getCartItems(accessToken: accessToken, userId: userId, cancelToken: cancelToken);

      final List<CartItem> finalResult = result.map((element){
        if(element is CartProductModel) {
          return CartProductEntity(
            productAddressHeaders: ProductAddressHeadersEntity(
              productPartition: element.productAddressHeaders.productPartition,
              productBrand: element.productAddressHeaders.productBrand,
              productCategory: element.productAddressHeaders.productCategory,
              productId: element.productAddressHeaders.productId,
            ),
            productSpecifies: element.productSpecifies,
            productAdditions: element.productAdditions,
            itemQuantity: element.itemQuantity,
            itemNotes: element.itemNotes,
            cartItemId: element.cartItemId,
          );
        }
        else if(element is CartOfferModel){
          return CartOfferEntity(
            offerAddressHeaders: OfferAddressHeadersEntity(
              offerPartition: element.offerAddressHeaders.offerPartition,
              offerBrand: element.offerAddressHeaders.offerBrand,
              offerId: element.offerAddressHeaders.offerId,
            ),
            offerProducts: element.offerProducts,
            itemQuantity: element.itemQuantity,
            itemNotes: element.itemNotes,
            cartItemId: element.cartItemId,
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
  Future<Either<Failure, OfferEntity>> getOffer({required String? accessToken,required OfferAddressHeadersEntity offerAddressHeadersEntity,required CancelToken cancelToken}) async {
    try{
      final OfferModel result = await getItemsRemoteDataSourceAbstraction.getOffer(accessToken: accessToken,offerAddressHeadersModel: OfferAddressHeadersModel(offerPartition: offerAddressHeadersEntity.offerPartition, offerBrand: offerAddressHeadersEntity.offerBrand, offerId: offerAddressHeadersEntity.offerId,),cancelToken: cancelToken);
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
      final ProductModel result = await getItemsRemoteDataSourceAbstraction.getProduct(accessToken: accessToken,productAddressHeadersModel: ProductAddressHeadersModel(productPartition: productAddressHeadersEntity.productPartition, productBrand: productAddressHeadersEntity.productBrand, productCategory: productAddressHeadersEntity.productCategory, productId: productAddressHeadersEntity.productId,),cancelToken: cancelToken);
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
  Future<Either<Failure, Unit>> removeItemFromCart({required String accessToken, required String userId, required String itemId, required CancelToken cancelToken}) async {
    try{
      await remoteDataSourceAbstraction.removeItemFromCart(accessToken: accessToken, userId: userId, itemId: itemId, cancelToken: cancelToken);
      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }


}