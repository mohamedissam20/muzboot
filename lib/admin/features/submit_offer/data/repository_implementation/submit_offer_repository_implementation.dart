import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/submit_offer/data/data_source/submit_offer_remote_data_source_abstraction.dart';
import 'package:shopping/admin/features/submit_offer/domain/repository_abstraction/submit_offer_repository_abstraction.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_entity.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';

import '../../../../../user/core/failures/failure_mapper.dart';

class SubmitOfferRepositoryImplementation
    implements SubmitOfferRepositoryAbstraction {
  final SubmitOfferRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  const SubmitOfferRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, Unit>> submitOffer({
    required String? accessToken,
    required OfferEntity offerEntity,
    required CancelToken cancelToken,
  }) async {
    final OfferModel offerModel = OfferModel(
      offerId: offerEntity.offerId,
      offerProducts: offerEntity.offerProducts,
      offerName: offerEntity.offerName,
      offerDescription: offerEntity.offerDescription,
      offerNewPrice: offerEntity.offerNewPrice,
      offerExpirationDate: offerEntity.offerExpirationDate,
      offerMaxPieces: offerEntity.offerMaxPieces,
      offerPartition: offerEntity.offerPartition,
      offerBrand: offerEntity.offerBrand,
      offerFullStars: offerEntity.offerFullStars,
      offerHalfStars: offerEntity.offerHalfStars,
      offerEmptyStars: offerEntity.offerEmptyStars,
    );
    try {
      final Unit result = await remoteDataSourceAbstraction.submitOffer(
        accessToken: accessToken,
        offerModel: offerModel,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
