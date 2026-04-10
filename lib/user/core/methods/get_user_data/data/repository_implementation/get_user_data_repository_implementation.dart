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
import 'package:shopping/user/core/methods/get_user_data/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user_model.dart';

class GetUserDataRepositoryImplementation
    extends GetUserDataRepositoryAbstraction {
  final GetUserDataRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  GetUserDataRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, UserEntity>> getUser({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final UserModel result = await remoteDataSourceAbstraction.getUser(
        userId: userId,
        accessToken: accessToken,
        cancelToken: cancelToken,
      );
      return Right(
        UserEntity(
          firstname: result.firstname,
          lastname: result.lastname,
          phone: result.phone,
          email: result.email,
          lat: result.lat,
          lng: result.lng,
          id: result.id,
          writtenLocation: result.writtenLocation,
          image: result.image,
          pin: result.pin,
          countryKey: result.countryKey,
          countryCode: result.countryCode,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, List<AddressHeadersAbstractClass>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      final List<AddressHeadersAbstractClass> result =
          await remoteDataSourceAbstraction.getLikes(
            accessToken: accessToken,
            userId: userId,
            cancelToken: cancelToken,
          );

      final List<AddressHeadersAbstractClass> finalResult = result.map((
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
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
