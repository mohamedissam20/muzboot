import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/data_source/add_to_cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/repository_abstraction/add_to_cart_repository_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/cart_product_entity.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/cart_product_model.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../../../failures/network_failures/network_failures.dart';
import '../models/product_models/product_address_headers_model.dart';

class AddToCartRepositoryImplementation
    implements AddToCartRepositoryAbstraction {
  final AddToCartRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  const AddToCartRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> addProductToCart({
    required String userId,
    required CartProductEntity cartProductEntity,
    required CancelToken cancelToken,
  }) async {
    final String cartProductId = FirestoreMapper.firestoreAutoId();

    final Map<String, dynamic> baseFields = {
      CartProductModel
          .productAddressHeadersEndPoint: FirestoreMapper.firestoreValue(
        ProductAddressHeadersModel(
          productPartition:
              cartProductEntity.productAddressHeaders.productPartition,
          productBrand: cartProductEntity.productAddressHeaders.productBrand,
          productCategory:
              cartProductEntity.productAddressHeaders.productCategory,
          productId: cartProductEntity.productAddressHeaders.productId,
        ).toMap(),
      ),
      ProductModel.productSpecifiesEndPoint: FirestoreMapper.firestoreValue(
        cartProductEntity.productSpecifies,
      ),
      ProductModel.productAdditionsEndPoint: FirestoreMapper.firestoreValue(
        cartProductEntity.productAdditions,
      ),
      CartProductModel.productQuantityEndPoint: FirestoreMapper.firestoreValue(
        cartProductEntity.productQuantity,
      ),
      CartProductModel.productNotesEndPoint: FirestoreMapper.firestoreValue(
        cartProductEntity.productNotes,
      ),
      CartProductModel.cartProductIdEndPoint: FirestoreMapper.firestoreValue(cartProductId),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    final result = await remoteDataSourceAbstraction.addProductToCart(
      userId: userId,
      data: data,
      cartProductId: cartProductId,
      cancelToken: cancelToken,
    );

    return result.fold((Failure failure) => Left(failure), (_) => Right(unit));
  }

  @override
  Future<Either<Failure, bool>> checkProductExistence({
    required ProductAddressHeadersEntity productAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    final ProductAddressHeadersModel productAddressHeadersModel =
        ProductAddressHeadersModel(
          productPartition: productAddressHeaders.productPartition,
          productBrand: productAddressHeaders.productBrand,
          productCategory: productAddressHeaders.productCategory,
          productId: productAddressHeaders.productId,
        );
    final result = await remoteDataSourceAbstraction.checkProductExistence(
      productAddressHeaders: productAddressHeadersModel,
      cancelToken: cancelToken,
    );

    return result.fold((Failure failure) {
      if (failure is NotFoundFailure) {
        return Right(false);
      } else {
        return Left(failure);
      }
    }, (_) => Right(true));
  }

  @override
  Future<Either<Failure, Unit>> increaseCartProductQuantity({
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "fields": {
        CartProductModel.productQuantityEndPoint: FirestoreMapper.firestoreValue(
          totalQuantity,
        ),
      },
    };

    final Either<Failure, Response> response = await remoteDataSourceAbstraction
        .increaseCartProductQuantity(
          cartId: cartId,
          data: data,
          userId: userId,
          cancelToken: cancelToken,
        );

    return response.fold(
      (Failure failure) => Left(failure),
      (_) => Right(unit),
    );
  }

  @override
  Future<Either<Failure, CartProductEntity?>> checkCartProductExistence({
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final String productFieldPath = "${CartProductModel.productAddressHeadersEndPoint}.${ProductModel.productIdEndPoint}";

    final result = await remoteDataSourceAbstraction.checkCartProductExistence(
      userId: userId,
      productId: productId,
      cancelToken: cancelToken,
      productFieldPath: productFieldPath,
    );

    return result.fold((Failure failure) => Left(failure), (Response response) {
      final List data = response.data as List;

      if (data.isEmpty) return Right(null);

      final doc = data.first['document'];
      if (doc == null) return Right(null);

      final Map<String, dynamic> fields = doc['fields'];

      final normalMapValues = fields.map(
        (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
      );

      final CartProductModel cartProductModel = CartProductModel.fromJson(normalMapValues);

      return Right(cartProductModel.toEntity());
    });
  }
}
