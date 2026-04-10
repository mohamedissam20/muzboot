import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

import '../../../../../shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';
import '../repository_abstraction/like_and_dislike_repository_abstraction.dart';

class UnlikeUseCase {
  final LikeAndDislikeRepositoryAbstraction repositoryAbstraction;
  const UnlikeUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required String userId,
    required OfferOrProductAbstractClass item,
    required CancelToken cancelToken,
  }) => repositoryAbstraction.unlike(
    accessToken: accessToken,
    userId: userId,
    item: item,
    cancelToken: cancelToken,
  );
}
