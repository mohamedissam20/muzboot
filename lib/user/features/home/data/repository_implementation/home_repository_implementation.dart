import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';

import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/banner/banner_entity.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_entity.dart';
import '../../domain/repository_abstraction/home_repository_abstraction.dart';
import '../data_source/remote_data_source_abstraction.dart';

class HomeRepositoryImplementation implements HomeRepositoryAbstraction {
  final HomeRemoteDataSourceAbstraction homeRemoteDataSourceAbstraction;

  const HomeRepositoryImplementation({
    required this.homeRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, List<BannerEntity>>> getBanners({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<BannerEntity> result = await homeRemoteDataSourceAbstraction
          .getBanners(accessToken: accessToken, cancelToken: cancelToken);
      return Right(
        result
            .map(
              (banner) => BannerEntity(
                bannerImage: banner.bannerImage,
                bannerOffer: banner.bannerOffer,
              ),
            )
            .toList(),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<PartitionEntity>>> getPartitions({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<PartitionEntity> result = await homeRemoteDataSourceAbstraction
          .getPartitions(accessToken: accessToken, cancelToken: cancelToken);
      return Right(
        result
            .map(
              (partition) => PartitionEntity(
                partitionId: partition.partitionId,
                partitionName: partition.partitionName,
                partitionImage: partition.partitionImage,
              ),
            )
            .toList(),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<AddressHeadersAbstractClass>>> getTopRated({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<AddressHeadersAbstractClass> result =
          await homeRemoteDataSourceAbstraction.getTopRated(
            accessToken: accessToken,
            cancelToken: cancelToken,
          );
      return Right(
        result.map((item) {
          if (item is OfferAddressHeadersModel) {
            return OfferAddressHeadersEntity(
              offerPartition: item.offerPartition,
              offerBrand: item.offerBrand,
              offerId: item.offerId,
            );
          } else if (item is ProductAddressHeadersModel) {
            return ProductAddressHeadersEntity(
              productPartition: item.productPartition,
              productBrand: item.productBrand,
              productId: item.productId,
              productCategory: item.productCategory,
            );
          } else {
            throw ArgumentError("Unknown element type: ${item.runtimeType}");
          }
        }).toList(),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
