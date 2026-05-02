import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/favorite/domain/repository_abstraction/favorite_repository_abstraction.dart';

abstract class FavoriteRepositoryImplementation
    implements FavoriteRepositoryAbstraction {
  final FavoriteRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  const FavoriteRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, Unit>> deleteFakeLike({
    required String userId,
    required AddressHeadersAbstractClass addressHeaders,
    required CancelToken cancelToken,
  }) async {
    String itemId = "";
    if (addressHeaders is ProductAddressHeadersEntity) {
      itemId = addressHeaders.productId;
    } else if (addressHeaders is OfferAddressHeadersEntity) {
      itemId = addressHeaders.offerId;
    }

    final eitherResult = await remoteDataSourceAbstraction.deleteFakeLike(
      userId: userId,
      itemId: itemId,
      cancelToken: cancelToken,
    );

    return eitherResult.fold(
      (failure) => Left(failure),
      (response) => Right(unit),
    );
  }
}
