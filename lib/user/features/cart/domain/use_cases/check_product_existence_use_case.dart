import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

class CheckProductExistenceUseCase {
  final CartRepositoryAbstraction repositoryAbstraction;
  const CheckProductExistenceUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, bool>> call({
    required ProductAddressHeadersEntity productAddressHeaders,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.checkProductExistence(
    productAddressHeaders: productAddressHeaders,
    cancelToken: cancelToken,
  );
}
