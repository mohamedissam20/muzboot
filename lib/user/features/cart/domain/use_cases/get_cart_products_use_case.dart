import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

class GetCartProductsUseCase {
  final CartRepositoryAbstraction repositoryAbstraction;
  const GetCartProductsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, List>> call({
    required String userId,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.getCartProducts(
    userId: userId,
    cancelToken: cancelToken,
  );
}
