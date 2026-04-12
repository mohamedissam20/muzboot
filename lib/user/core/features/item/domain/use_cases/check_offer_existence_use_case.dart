import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/repository_abstraction/add_to_cart_repository_abstraction.dart';

class CheckOfferExistenceUseCase{
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const CheckOfferExistenceUseCase({required this.repositoryAbstraction,});

  Future<Either<Failure,bool>> call({required String accessToken,required OfferAddressHeadersEntity offerAddressHeaders,required CancelToken cancelToken,})=> repositoryAbstraction.checkOfferExistence(accessToken: accessToken,offerAddressHeaders: offerAddressHeaders, cancelToken: cancelToken);
}