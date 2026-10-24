import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/custom_failures/custom_failures.dart';
import 'package:shopping/user/core/failures/custom_failures/custom_failure_mapper.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/home/data/models/banner_model.dart';
import 'package:shopping/user/features/home/data/models/partition_model.dart';

import '../../domain/entities/partition_entity.dart';
import '../../domain/repository_abstraction/home_repository_abstraction.dart';
import '../data_source/home_remote_data_source_abstraction.dart';

class HomeRepositoryImplementation implements HomeRepositoryAbstraction {
  final HomeRemoteDataSourceAbstraction homeRemoteDataSourceAbstraction;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  const HomeRepositoryImplementation({
    required this.homeRemoteDataSourceAbstraction,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<Failure, List>> getBanners({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result =
        await homeRemoteDataSourceAbstraction.getBanners(
          cancelToken: cancelToken,
        );

    return result.fold((error) async => Left(error), (response) async {
      final List<dynamic> banners = response.data['documents'] ?? <dynamic>[];

      final List<BannerModel> initialBanners = banners.map((banner) {
        final Map<String, dynamic> docFields = banner['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) =>
              MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
        );
        return BannerModel.fromJson(normalMapValues);
      }).toList();

      final List<Either<Failure, ProductEntity>> productsResult =
          await Future.wait(
            initialBanners.map((doc) async {
              return await sharedRepositoryImplementationMethods.fetchProduct(
                partition: doc.bannerProduct.productPartition,
                brand: doc.bannerProduct.productBrand,
                productId: doc.bannerProduct.productId,
                category: doc.bannerProduct.productCategory,
                cancelToken: cancelToken,
              );
            }).toList(),
          );

      final List<ProductEntity> finalProducts = [];
      final List<FetchProductFailure> finalProductFailures = [];

      for (final element in productsResult) {
        if (element.isRight()) {
          final res = element.getOrElse(() => throw Exception());
          finalProducts.add(res);
        } else {
          final failure = element.swap().getOrElse(() => throw Exception());
          if (failure is FetchProductFailure) {
            finalProductFailures.add(failure);
          }
        }
      }

      final List all = [...finalProducts, ...finalProductFailures];

      return Right(all);
    });
  }

  @override
  Future<Either<Failure, List<PartitionEntity>>> getPartitions({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result =
        await homeRemoteDataSourceAbstraction.getPartitions(
          cancelToken: cancelToken,
        );

    return result.fold((error) async => Left(error), (response) async {
      final List<dynamic> partitions =
          response.data['documents'] ?? <dynamic>[];

      final List<PartitionModel> finalPartitions = partitions.map((banner) {
        final Map<String, dynamic> docFields = banner['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) =>
              MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
        );
        return PartitionModel.fromJson(normalMapValues);
      }).toList();

      final finalResult = finalPartitions
          .map((partition) => partition.toEntity())
          .toList();

      return Right(finalResult);
    });
  }

  @override
  Future<Either<Failure, List>> getTopRated({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result =
        await homeRemoteDataSourceAbstraction.getTopRated(
          cancelToken: cancelToken,
        );

    return result.fold((error) async => Left(error), (response) async {
      final List<dynamic> topRated = response.data['documents'] ?? <dynamic>[];

      final List<dynamic> headersList = topRated.map((banner) {
        final Map<String, dynamic> docFields = banner['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) =>
              MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
        );
        return ProductAddressHeadersModel.fromJson(normalMapValues);
      }).toList();

      final List<Either<Failure, ProductEntity>> realTopRatedItems =
          await Future.wait(
            headersList.map((header) async {
              final product = await sharedRepositoryImplementationMethods
                  .fetchProduct(
                    partition: header.productPartition,
                    brand: header.productBrand,
                    category: header.productCategory,
                    productId: header.productId,
                    cancelToken: cancelToken,
                  );

              return product.fold(
                (failure) => Left(
                  CustomFailureMapper.fromProductFetchFailure(
                    productId: header.productId,
                    rawError: failure,
                  ),
                ),
                (product) => Right(product),
              );
            }),
          );

      final List<ProductEntity> finalProducts = [];
      final List<FetchProductFailure> finalProductFailures = [];

      for (final element in realTopRatedItems) {
        if (element.isRight()) {
          final res = element.getOrElse(() => throw Exception());
          finalProducts.add(res);
        } else {
          final failure = element.swap().getOrElse(() => throw Exception());
          if (failure is FetchProductFailure) {
            finalProductFailures.add(failure);
          } else {
            return Left(failure);
          }
        }
      }

      final List all = [...finalProducts, ...finalProductFailures];

      return Right(all);
    });
  }
}
