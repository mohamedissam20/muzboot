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
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';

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
  Future<Either<Failure, OfferWithRealProductsValues>> getOffer({required String? accessToken,required OfferAddressHeadersEntity offerAddressHeadersEntity,required CancelToken cancelToken}) async {
    try{
      final OfferWithRealProductsValues result = await getItemRemoteDataSourceAbstraction.getOffer(accessToken: accessToken,offerAddressHeadersModel: OfferAddressHeadersModel(offerPartition: offerAddressHeadersEntity.offerPartition, offerBrand: offerAddressHeadersEntity.offerBrand, offerId: offerAddressHeadersEntity.offerId,),cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, ProductWithRealValues>> getProduct({required String? accessToken,required ProductAddressHeadersEntity productAddressHeadersEntity, required CancelToken cancelToken}) async {
    try{
      final ProductWithRealValues result = await getItemRemoteDataSourceAbstraction.getProduct(accessToken: accessToken,productAddressHeadersModel: ProductAddressHeadersModel(productPartition: productAddressHeadersEntity.productPartition, productBrand: productAddressHeadersEntity.productBrand, productCategory: productAddressHeadersEntity.productCategory, productId: productAddressHeadersEntity.productId,),cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

}