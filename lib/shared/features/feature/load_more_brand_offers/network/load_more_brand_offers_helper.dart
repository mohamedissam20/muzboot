import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';

class LoadMoreBrandOffersHelper with FromFirestoreValueMixin {
  final Dio dio;
  LoadMoreBrandOffersHelper({required this.dio});

  Future<Either<Failure, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.offersCollection}",
        options: accessToken == null
            ? null
            : Options(
                headers: {"Authorization": 'Bearer $accessToken'},
              ),
        cancelToken: cancelToken,
      );

      List offers = result.data["documents"] ?? [];

      int remainingItems = offers.length - brandOffersListLength;
      int fetchCount = remainingItems >= 10 ? 10 : remainingItems;

      if (fetchCount == 0) {
        return Right(
          OfferListAndLoadMoreEntity(
            offers: [],
            loadMoreButtonStatus: HideButton(),
          ),
        );
      }

      List<OfferModel> finalOffers = [];
      final int startValueIndex = finalOffers.length + brandOffersListLength;
      final int endValueIndex = startValueIndex + fetchCount;
      for (int i = startValueIndex; i < endValueIndex; i++) {
        final offer = offers[i];
        final Map<String, dynamic> docFields = offer['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        );
        finalOffers.add(OfferModel.fromJson(normalMapValues));
      }

      final LoadMoreButtonStatus loadMoreButtonStatus =
          offers.length > (finalOffers.length + brandOffersListLength)
              ? ShowButton()
              : HideButton();

      return Right(
        OfferListAndLoadMoreEntity(
          offers: finalOffers,
          loadMoreButtonStatus: loadMoreButtonStatus,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

