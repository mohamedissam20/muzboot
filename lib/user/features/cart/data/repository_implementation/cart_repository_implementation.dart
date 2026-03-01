import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/offer/cart_offer_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/offer/cart_offer_model.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/product/cart_product_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/product/cart_product_model.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

import '../../../../../shared/failures/failure_mapper.dart';

class CartRepositoryImplementation implements CartRepositoryAbstraction{
  final CartRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  const CartRepositoryImplementation({required this.remoteDataSourceAbstraction,});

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

}