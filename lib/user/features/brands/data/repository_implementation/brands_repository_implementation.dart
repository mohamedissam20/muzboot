import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/brands/domain/repository_abstraction/brands_repository_abstraction.dart';

import '../../../home/domain/entities/partition_entity.dart';
import '../data_source/brands_remote_data_source_abstraction.dart';

class BrandsRepositoryImplementation implements BrandsRepositoryAbstraction {
  final BrandsRemoteDataSourceAbstraction brandsRemoteDataSourceAbstraction;
  const BrandsRepositoryImplementation({
    required this.brandsRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, List<BrandEntity>>> getBrands({
    required String partitionId,
    required CancelToken cancelToken,
  }) async {
    final result = await brandsRemoteDataSourceAbstraction.getBrands(
      partitionId: partitionId,
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => Left(failure),
      (brands) => Right(
        brands
            .map(
              (brand) => BrandEntity(
                brandName: brand.brandName,
                brandImage: brand.brandImage,
                brandCoverImage: brand.brandCoverImage,
                brandId: brand.brandId,
                brandDescription: brand.brandDescription,
                brandPhone: brand.brandPhone,
                brandCountryKey: brand.brandCountryKey,
                brandCountryCode: brand.brandCountryCode,
                brandEmail: brand.brandEmail,
                brandLatLng: brand.brandLatLng,
                brandWrittenLocation: brand.brandWrittenLocation,
                brandDelivery: BrandDeliveryEntity(
                  deliveryTimeFrom: brand.brandDelivery.deliveryTimeFrom,
                  deliveryTimeTo: brand.brandDelivery.deliveryTimeTo,
                  deliveryFee: brand.brandDelivery.deliveryFee,
                  deliveryZones: brand.brandDelivery.deliveryZones,
                ),
                isBrandVerified: brand.isBrandVerified,
                brandOrdersRate: brand.brandOrdersRate,
                brandRank: brand.brandRank,
                isBrandOpen: true,
                brandPartition: PartitionEntity(
                  partitionId: brand.brandPartition.partitionId,
                  partitionName: brand.brandPartition.partitionName,
                  partitionImage: brand.brandPartition.partitionImage,
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
