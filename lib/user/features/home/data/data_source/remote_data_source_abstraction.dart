import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';

import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_model.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_model.dart';
import '../../../../../shared/shared_entities_and_models/banner/banner_model.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_model.dart';

abstract class HomeRemoteDataSourceAbstraction{
  Future<List<BannerModel>> getBanners({required String? accessToken,required CancelToken cancelToken});
  Future<List<AddressHeadersAbstractClass>> getTopRated({required String? accessToken,required CancelToken cancelToken});
  Future<List<PartitionModel>> getPartitions({required String? accessToken,required CancelToken cancelToken});
}