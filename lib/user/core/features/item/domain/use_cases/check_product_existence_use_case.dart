import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/repository_abstraction/add_to_cart_repository_abstraction.dart';

class CheckProductExistenceUseCase{
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const CheckProductExistenceUseCase({required this.repositoryAbstraction,});

  Future<Either<Failure,bool>> call({required String accessToken,required ProductAddressHeadersEntity productAddressHeaders,required CancelToken cancelToken,})=> repositoryAbstraction.checkProductExistence(accessToken: accessToken,productAddressHeaders: productAddressHeaders, cancelToken: cancelToken);
}