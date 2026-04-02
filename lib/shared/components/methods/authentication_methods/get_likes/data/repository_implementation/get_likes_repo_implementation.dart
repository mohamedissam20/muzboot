import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/get_likes/data/data_source/get_likes_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/get_likes/domain/repository_abstraction/get_likes_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';

class GetLikesRepoImplementation implements GetLikesRepoAbstraction {
  final GetLikesRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  GetLikesRepoImplementation({required this.remoteDataSourceAbstraction});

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
