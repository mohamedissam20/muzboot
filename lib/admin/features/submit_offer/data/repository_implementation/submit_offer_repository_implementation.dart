import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/submit_offer/data/data_source/submit_offer_remote_data_source_abstraction.dart';
import 'package:shopping/admin/features/submit_offer/domain/repository_abstraction/submit_offer_repository_abstraction.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';

import '../../../../../shared/failures/failure_mapper.dart';

class SubmitOfferRepositoryImplementation implements SubmitOfferRepositoryAbstraction{
  final SubmitOfferRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  const SubmitOfferRepositoryImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, List<String>>> getBrandOffersNames({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken})async {
    try{
      final List<String> result = await remoteDataSourceAbstraction.getBrandOffersNames(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> submitOffer({required String? accessToken, required OfferEntity offerEntity, required CancelToken cancelToken})async {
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
    try{
      final Unit result = await remoteDataSourceAbstraction.submitOffer(accessToken: accessToken, offerModel: offerModel, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}