import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/features/get_item/domain/repository_abstraction/get_item_repository_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_entity.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';

class GetOfferUseCase{
  final GetItemRepositoryAbstraction repositoryAbstraction;
  const GetOfferUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,OfferEntity>> call({required String? accessToken,required OfferAddressHeadersEntity offerAddressHeadersEntity,required CancelToken cancelToken})=> repositoryAbstraction.getOffer(accessToken: accessToken,offerAddressHeadersEntity: offerAddressHeadersEntity, cancelToken: cancelToken);
}