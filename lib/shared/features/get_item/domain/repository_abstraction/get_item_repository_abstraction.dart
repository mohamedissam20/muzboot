import 'package:dartz/dartz.dart';
import '../../../../failures/failure_abstract_class.dart';
import '../../../../shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import '../../../../shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import '../../../../shared_entities_and_models/item/offer/offer_entity.dart';
import '../../../../shared_entities_and_models/item/product/product_entity.dart';
import 'package:dio/dio.dart';

abstract class GetItemRepositoryAbstraction{
  Future<Either<Failure,ProductEntity>> getProduct({required String? accessToken,required ProductAddressHeadersEntity productAddressHeadersEntity,required CancelToken cancelToken,});
  Future<Either<Failure,OfferEntity>> getOffer({required String? accessToken,required OfferAddressHeadersEntity offerAddressHeadersEntity,required CancelToken cancelToken,});
}