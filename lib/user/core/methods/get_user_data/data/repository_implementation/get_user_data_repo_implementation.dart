import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/user/core/methods/get_user_data/data/data_source/get_user_data_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/methods/get_user_data/domain/repository_abstraction/get_user_data_repo_abstraction.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

class GetUserDataRepoImplementation implements GetUserDataRepoAbstraction {
  final GetUserDataRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  GetUserDataRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, (UserEntity, List<AddressHeadersAbstractClass>)>>
  getUserData({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final (
        UserModel userModel,
        List<AddressHeadersAbstractClass> likesModels,
      ) = await remoteDataSourceAbstraction.getUserData(
        userId: userId,
        accessToken: accessToken,
        cancelToken: cancelToken,
      );

      // Map Likes Models to Entities
      final List<AddressHeadersAbstractClass> likesEntities = likesModels.map((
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
          return element;
        }
      }).toList();

      return Right((
        UserEntity(
          firstname: userModel.firstname,
          lastname: userModel.lastname,
          phone: userModel.phone,
          email: userModel.email,
          lat: userModel.lat,
          lng: userModel.lng,
          id: userModel.id,
          writtenLocation: userModel.writtenLocation,
          image: userModel.image,
          pin: userModel.pin,
          countryKey: userModel.countryKey,
          countryCode: userModel.countryCode,
        ),
        likesEntities,
      ));
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
