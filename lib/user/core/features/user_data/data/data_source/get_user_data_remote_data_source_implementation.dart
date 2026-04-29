import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import 'get_user_data_remote_data_source_abstraction.dart';

class GetUserDataRemoteDataSourceImplementation
    extends GetUserDataRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  GetUserDataRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<AppError, List<AddressHeadersAbstractClass>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}",
      accessToken: SpecialAccessToken(accessToken),
      cancelToken: cancelToken,
    );

    return result.fold(
      (failure) => Left(FailureMapper.fromObject(failure)),
      (response) {
        List likes = response.data["documents"] ?? [];

        List<AddressHeadersAbstractClass> finalLikes = likes.map((banner) {
          final Map<String, dynamic> docFields = banner['fields'];
          final Map<String, dynamic> normalMapValues = docFields.map(
            (String k, v) =>
                MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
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
      },
    );
  }

  @override
  Future<Either<AppError, UserModel>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId",
      accessToken: SpecialAccessToken(accessToken),
      cancelToken: cancelToken,
    );

    return result.fold(
      (failure) => Left(FailureMapper.fromObject(failure)),
      (response) {
        final Map<String, dynamic> fields = response.data["fields"];
        return Right(UserModel.fromJson(
          fields.map(
            (String k, v) =>
                MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
          ),
        ));
      },
    );
  }
}
