import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/features/feature/get_offer/data/data_source/get_offer_remote_data_source_abstraction.dart';
import 'package:shopping/shared/features/feature/get_offer/domain/repository_abstraction/get_offer_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';

class GetOfferRepoImplementation implements GetOfferRepoAbstraction {
  final GetOfferRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  const GetOfferRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, OfferEntity>> getOffer({
    required String? accessToken,
    required OfferAddressHeadersEntity offerAddressHeadersEntity,
    required CancelToken cancelToken,
  }) async {
    try {
      final OfferModel result = await remoteDataSourceAbstraction.getOffer(
        accessToken: accessToken,
        offerAddressHeadersModel: OfferAddressHeadersModel(
          offerPartition: offerAddressHeadersEntity.offerPartition,
          offerBrand: offerAddressHeadersEntity.offerBrand,
          offerId: offerAddressHeadersEntity.offerId,
        ),
        cancelToken: cancelToken,
      );

      return Right(
        OfferEntity(
          offerId: result.offerId,
          offerProducts: result.offerProducts,
          offerName: result.offerName,
          offerDescription: result.offerDescription,
          offerNewPrice: result.offerNewPrice,
          offerExpirationDate: result.offerExpirationDate,
          offerMaxPieces: result.offerMaxPieces,
          offerPartition: result.offerPartition,
          offerBrand: result.offerBrand,
          offerFullStars: result.offerFullStars,
          offerHalfStars: result.offerHalfStars,
          offerEmptyStars: result.offerEmptyStars,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

