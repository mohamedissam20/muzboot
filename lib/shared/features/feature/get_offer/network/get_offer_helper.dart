import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';

class GetOfferHelper with FromFirestoreValueMixin {
  final Dio dio;
  GetOfferHelper({required this.dio});

  Future<Either<Failure, OfferModel>> getOffer({
    required String? accessToken,
    required OfferAddressHeadersModel offerAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${offerAddressHeadersModel.offerPartition}/${ServerEndPoints.brandsCollection}/${offerAddressHeadersModel.offerBrand}/${ServerEndPoints.offersCollection}/${offerAddressHeadersModel.offerId}",
        options: accessToken == null
            ? null
            : Options(
                headers: {
                  "Authorization": 'Bearer $accessToken',
                },
              ),
        cancelToken: cancelToken,
      );

      final Map<String, dynamic> fields = result.data['fields'];

      return Right(
        OfferModel.fromJson(
          fields.map(
            (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
          ),
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}

