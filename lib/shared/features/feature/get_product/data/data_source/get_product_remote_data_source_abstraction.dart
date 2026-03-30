import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';

abstract class GetProductRemoteDataSourceAbstraction {
  Future<ProductModel> getProduct({
    required String? accessToken,
    required ProductAddressHeadersModel productAddressHeadersModel,
    required CancelToken cancelToken,
  });
}

