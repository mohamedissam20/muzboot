import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/app_cubit/data/data_source/like_and_dislike_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/app_cubit/domain/repository_abstraction/like_and_dislike_repository_abstraction.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../../failures/failure.dart';

class LikeAndDislikeRepositoryImplementation
    implements LikeAndDislikeRepositoryAbstraction {
  final LikeAndDislikeRemoteDataSourceAbstraction
  likeAndDislikeRemoteDataSourceAbstraction;

  const LikeAndDislikeRepositoryImplementation({
    required this.likeAndDislikeRemoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> like({
    required String userId,
    required ProductAddressHeadersEntity item,
    required CancelToken cancelToken,
  }) async {
    Map<String, dynamic> data = {};
    data = {
      "fields": {
        ProductModel.productPartitionEndPoint: FirestoreMapper.firestoreValue(
          item.productPartition,
        ),
        ProductModel.productBrandEndPoint: FirestoreMapper.firestoreValue(
          item.productBrand,
        ),
        ProductModel.productIdEndPoint: FirestoreMapper.firestoreValue(
          item.productId,
        ),
        ProductModel.productCategoryEndPoint: FirestoreMapper.firestoreValue(
          item.productCategory,
        ),
      },
    };

    final result = await likeAndDislikeRemoteDataSourceAbstraction.like(
      userId: userId,
      data: data,
      itemId: item.productId,
      cancelToken: cancelToken,
    );

    return result.fold((failure) => Left(failure), (_) => Right(unit));
  }

  @override
  Future<Either<Failure, Unit>> unlike({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {

    final result = await likeAndDislikeRemoteDataSourceAbstraction.unlike(
      userId: userId,
      itemId: itemId,
      cancelToken: cancelToken,
    );

    return result.fold((failure) => Left(failure), (_) => Right(unit));
  }
}
