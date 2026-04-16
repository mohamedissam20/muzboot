import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/get_user_data/data/models/user_model.dart';

class GetUserDataHelper with FromFirestoreValueMixin {
  final Dio dio;
  GetUserDataHelper({required this.dio});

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

      List<AddressHeadersAbstractClass> finalLikes = likes.map((banner) {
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

      return Right(finalLikes);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, UserModel>> getUser({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId",
        options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      final Map<String, dynamic> fields = result.data["fields"];
      return Right(
        UserModel.fromJson(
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
