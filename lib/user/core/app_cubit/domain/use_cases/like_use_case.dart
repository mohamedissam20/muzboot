import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/app_cubit/domain/repository_abstraction/like_and_dislike_repository_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';

import '../../../failures/failure.dart';

class LikeUseCase {
  final LikeAndDislikeRepositoryAbstraction repositoryAbstraction;
  const LikeUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String userId,
    required ProductAddressHeadersEntity item,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.like(
    userId: userId,
    item: item,
    cancelToken: cancelToken,
  );
}
