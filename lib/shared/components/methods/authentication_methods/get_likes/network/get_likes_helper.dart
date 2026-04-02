import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';

class GetLikesHelper with FromFirestoreValueMixin {
  final Dio dio;
  GetLikesHelper({required this.dio});

  Future<Either<Failure, List<AddressHeadersAbstractClass>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}",
        options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      List likes = result.data["documents"] ?? [];

      List<AddressHeadersAbstractClass> finalLikes = likes
          .map((banner) {
            final Map<String, dynamic> docFields = banner['fields'];
            final Map<String, dynamic> normalMapValues = docFields.map(
                (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)));
            if (normalMapValues[
                    AppConstants
                        .isOfferCheckToHelpLikesAndCartAndSearchAndTopRated] ==
                true) {
              return OfferAddressHeadersModel.fromJson(normalMapValues);
            } else {
              return ProductAddressHeadersModel.fromJson(normalMapValues);
            }
          })
          .toList();

      return Right(finalLikes);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
