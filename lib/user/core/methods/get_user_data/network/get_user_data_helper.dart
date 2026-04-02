import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';

class GetUserDataHelper with FromFirestoreValueMixin {
  final Dio dio;
  GetUserDataHelper({required this.dio});

  Future<Either<Failure, (UserModel, List<AddressHeadersAbstractClass>)>>
  getUserData({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      // Parallel fetch user document and likes subcollection
      final results = await Future.wait([
        dio.get(
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId",
          options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
          cancelToken: cancelToken,
        ),
        dio
            .get(
              "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}",
              options: Options(
                headers: {"Authorization": 'Bearer $accessToken'},
              ),
              cancelToken: cancelToken,
            )
            .catchError(
              (_) => Response(
                requestOptions: RequestOptions(),
                data: {"documents": []},
              ),
            ), // Graceful fallback
      ]);

      final Response userResult = results[0];
      final Response likesResult = results[1];

      // Parse User
      final Map<String, dynamic> userFields = userResult.data["fields"];
      final UserModel userModel = UserModel.fromJson(
        userFields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        ),
      );

      // Parse Likes
      final List documents = likesResult.data["documents"] ?? [];
      final List<AddressHeadersAbstractClass> finalLikes = documents.map((
        banner,
      ) {
        final Map<String, dynamic> docFields = banner['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        );
        if (normalMapValues[AppConstants
                .isOfferCheckToHelpLikesAndCartAndSearchAndTopRated] ==
            true) {
          return OfferAddressHeadersModel.fromJson(normalMapValues);
        } else {
          return ProductAddressHeadersModel.fromJson(normalMapValues);
        }
      }).toList();

      return Right((userModel, finalLikes));
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
