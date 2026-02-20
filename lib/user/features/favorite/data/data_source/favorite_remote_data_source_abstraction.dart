import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_model.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_model.dart';

abstract class FavoriteRemoteDataSourceAbstraction{
  Future<Unit> deleteFakeLike({required String accessToken,required String userId,required AddressHeadersAbstractClass addressHeaders,required CancelToken cancelToken});
}