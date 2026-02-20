import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_entity.dart';
import '../../../../../shared/shared_entities_and_models/banner/banner_entity.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_entity.dart';

abstract class HomeRepositoryAbstraction{
  Future<Either<Failure,List<BannerEntity>>> getBanners({required String? accessToken,required CancelToken cancelToken});
  Future<Either<Failure,List<AddressHeadersAbstractClass>>> getTopRated({required String? accessToken,required CancelToken cancelToken});
  Future<Either<Failure,List<PartitionEntity>>> getPartitions({required String? accessToken,required CancelToken cancelToken});
}