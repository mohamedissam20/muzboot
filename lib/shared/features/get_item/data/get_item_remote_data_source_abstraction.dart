import 'package:dio/dio.dart';
import '../../../shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import '../../../shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../shared_entities_and_models/item/offer/offer_model.dart';
import '../../../shared_entities_and_models/item/product/product_model.dart';

abstract class GetItemRemoteDataSourceAbstraction{
  Future<ProductModel> getProduct({required String? accessToken,required ProductAddressHeadersModel productAddressHeadersModel,required CancelToken cancelToken});
  Future<OfferModel> getOffer({required String? accessToken,required OfferAddressHeadersModel offerAddressHeadersModel,required CancelToken cancelToken});
}