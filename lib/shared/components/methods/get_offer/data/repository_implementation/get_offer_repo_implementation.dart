import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/get_offer/data/data_source/get_offer_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/get_offer/domain/repository_abstraction/get_offer_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';

class GetOfferRepoImplementation implements GetOfferRepoAbstraction {
  final GetOfferRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  const GetOfferRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, OfferWithRealProductsValues>> getOffer({
    required String? accessToken,
    required OfferAddressHeadersEntity offerAddressHeadersEntity,
    required CancelToken cancelToken,
  }) async {
    try {
      final OfferWithRealProductsValues result =
          await remoteDataSourceAbstraction.getOffer(
            accessToken: accessToken,
            offerAddressHeadersModel: OfferAddressHeadersModel(
              offerPartition: offerAddressHeadersEntity.offerPartition,
              offerBrand: offerAddressHeadersEntity.offerBrand,
              offerId: offerAddressHeadersEntity.offerId,
            ),
            cancelToken: cancelToken,
          );

      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
