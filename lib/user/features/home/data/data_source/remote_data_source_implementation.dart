import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/network_services/get_partitions_helper.dart';
import 'package:shopping/shared/network_services/get_top_rated_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/user/features/home/data/data_source/remote_data_source_abstraction.dart';

import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/features/get_item/data/get_item_remote_data_source_abstraction.dart';
import '../../../../../shared/network_services/get_banners_helper.dart';
import '../../../../../shared/network_services/get_offer_helper.dart';
import '../../../../../shared/network_services/get_product_helper.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_model.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_model.dart';
import '../../../../../shared/shared_entities_and_models/banner/banner_model.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_model.dart';

class HomeRemoteDataSourceImplementation implements GetItemRemoteDataSourceAbstraction,HomeRemoteDataSourceAbstraction{

  final GetBannersHelper getBannersHelper;
  final GetPartitionsHelper getPartitionsHelper;
  final GetTopRatedHelper getTopRatedHelper;
  final GetProductHelper getProductHelper;
  final GetOfferHelper getOfferHelper;

  HomeRemoteDataSourceImplementation({
    required this.getBannersHelper,
    required this.getPartitionsHelper,
    required this.getTopRatedHelper,
    required this.getProductHelper,
    required this.getOfferHelper,
  });

  @override
  Future<List<BannerModel>> getBanners({required String? accessToken, required CancelToken cancelToken}) async {

    final Either<Failure,List<BannerModel>> result = await getBannersHelper.getBanners(accessToken: accessToken, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<BannerModel> bannersList) => bannersList,
    );
  }

  @override
  Future<List<PartitionModel>> getPartitions({required String? accessToken, required CancelToken cancelToken}) async {

    final Either<Failure,List<PartitionModel>> result = await getPartitionsHelper.getPartitions(accessToken: accessToken, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<PartitionModel> partitionsList) => partitionsList,
    );
  }

  @override
  Future<List<AddressHeadersAbstractClass>> getTopRated({required String? accessToken, required CancelToken cancelToken}) async {

    final Either<Failure,List<AddressHeadersAbstractClass>> result = await getTopRatedHelper.getPartitions(accessToken: accessToken, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<AddressHeadersAbstractClass> topRatedList) => topRatedList,
    );
  }

  @override
  Future<OfferModel> getOffer({required String? accessToken,required OfferAddressHeadersModel offerAddressHeadersModel,required CancelToken cancelToken}) async {
    final Either<Failure,OfferModel> result = await getOfferHelper.getOffer(accessToken: accessToken,offerAddressHeadersModel : offerAddressHeadersModel,cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (OfferModel offerModel) => offerModel,
    );
  }

  @override
  Future<ProductModel> getProduct({required String? accessToken,required ProductAddressHeadersModel productAddressHeadersModel,required CancelToken cancelToken}) async {
    final Either<Failure,ProductModel> result = await getProductHelper.getProduct(accessToken: accessToken,productAddressHeadersModel: productAddressHeadersModel,cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (ProductModel productModel) => productModel,
    );
  }

}