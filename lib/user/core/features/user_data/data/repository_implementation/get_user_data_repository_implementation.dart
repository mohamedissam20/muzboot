import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/features/user_data/domain/emtities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import '../data_source/get_user_data_remote_data_source_abstraction.dart';

class GetUserDataRepositoryImplementation
    extends GetUserDataRepositoryAbstraction {
  final GetUserDataRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  GetUserDataRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, UserEntity>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSourceAbstraction.getUser(
      accessToken: accessToken,
      userId: userId,
      cancelToken: cancelToken,
    );
    return result.fold((error) => Left(error), (Response response) {
      final Map<String, dynamic> fields = response.data["fields"];
      final UserModel userModel = UserModel.fromJson(
        fields.map(
          (String k, v) =>
              MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
        ),
      );
      final UserEntity userEntity = userModel.toEntity();
      return Right(userEntity);
    });
  }

  @override
  Future<Either<AppError, List<AddressHeadersAbstractClass>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSourceAbstraction.getLikes(
      accessToken: accessToken,
      userId: userId,
      cancelToken: cancelToken,
    );

    return result.fold((error) => Left(error), (Response response) {
      List likes = response.data["documents"] ?? [];

      List<AddressHeadersAbstractClass> finalLikes = likes.map((like) {
        final Map<String, dynamic> docFields = like['fields'];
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

      final List<AddressHeadersAbstractClass> finalResult = finalLikes.map((
        element,
      ) {
        if (element is ProductAddressHeadersModel) {
          return ProductAddressHeadersEntity(
            productPartition: element.productPartition,
            productBrand: element.productBrand,
            productCategory: element.productCategory,
            productId: element.productId,
          );
        } else if (element is OfferAddressHeadersModel) {
          return OfferAddressHeadersEntity(
            offerPartition: element.offerPartition,
            offerBrand: element.offerBrand,
            offerId: element.offerId,
          );
        } else {
          throw ArgumentError('Unknown element type: ${element.runtimeType}');
        }
      }).toList();

      return Right(finalResult);
    });
  }
}
