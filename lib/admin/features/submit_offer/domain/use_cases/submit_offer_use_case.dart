import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/submit_offer/domain/repository_abstraction/submit_offer_repository_abstraction.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_entity.dart';

class SubmitOfferUseCase {
  final SubmitOfferRepositoryAbstraction repositoryAbstraction;
  const SubmitOfferUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, Unit>> call({
    required String? accessToken,
    required OfferEntity offerEntity,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.submitOffer(
    accessToken: accessToken,
    offerEntity: offerEntity,
    cancelToken: cancelToken,
  );
}
