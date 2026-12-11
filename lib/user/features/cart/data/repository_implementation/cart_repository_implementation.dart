import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/failures/product_failures.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/cart/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/data/models/cart_product_model.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_product_entity.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

class CartRepositoryImplementation implements CartRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  const CartRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
    required this.sharedRepositoryImplementationMethods,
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
      CartProductModel.cartProductIdEndPoint: FirestoreMapper.firestoreValue(
        cartProductId,
      ),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .addProductToCart(
          userId: userId,
          data: data,
          cartProductId: cartProductId,
          cancelToken: cancelToken,
        );

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      return Left(failure);
    }

    return Right(unit);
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

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .checkProductExistence(
          productAddressHeaders: productAddressHeadersModel,
          cancelToken: cancelToken,
        );

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      if (failure is NotFoundFailure) return const Right(false);
      return Left(failure);
    }

    return const Right(true);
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
        CartProductModel.productQuantityEndPoint:
            FirestoreMapper.firestoreValue(totalQuantity),
      },
    };

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .increaseCartProductQuantity(
          cartId: cartId,
          data: data,
          userId: userId,
          cancelToken: cancelToken,
        );

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      return Left(failure);
    }

    return Right(unit);
  }

  @override
  Future<Either<Failure, CartProductEntity?>> checkCartProductExistence({
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final String productFieldPath =
        "${CartProductModel.productAddressHeadersEndPoint}.${ProductModel.productIdEndPoint}";

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .checkCartProductExistence(
          userId: userId,
          productId: productId,
          cancelToken: cancelToken,
          productFieldPath: productFieldPath,
        );

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      return Left(failure);
    }

    final Response response = result.getOrElse(() => throw Exception());
    final List data = response.data as List;

    if (data.isEmpty) return const Right(null);

    final doc = data.first['document'];
    if (doc == null) return const Right(null);

    final Map<String, dynamic> fields = doc['fields'];
    final Map<String, dynamic> normalMapValues = fields.map(
      (key, value) => MapEntry(key, FirestoreMapper.fromFirestoreValue(value)),
    );
    final CartProductModel cartProductModel = CartProductModel.fromJson(
      normalMapValues,
    );

    return Right(cartProductModel.toEntity());
  }

  @override
  Future<Either<Failure, List>> getCartProducts({
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .getCartProducts(userId: userId, cancelToken: cancelToken);

    return result.fold(
      (failure) {
        return Left(failure);
      },
      (response) async {
        List cartItems = response.data["documents"] ?? [];

        List<CartProductEntity> rawCartItems = cartItems.map((cartItem) {
          final Map<String, dynamic> docFields = cartItem['fields'];
          final Map<String, dynamic> normalMapValues = docFields.map(
            (String k, v) =>
                MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
          );
          return CartProductModel.fromJson(normalMapValues).toEntity();
        }).toList();

        final List<Either<Failure, CartProductWithRealValues>>
        cartProductWithRealValuesOrFailureList = await Future.wait(
          rawCartItems.map((cartItem) async {
            final product = await sharedRepositoryImplementationMethods
                .fetchProduct(
                  partition: cartItem.productAddressHeaders.productPartition,
                  brand: cartItem.productAddressHeaders.productBrand,
                  category: cartItem.productAddressHeaders.productCategory,
                  productId: cartItem.productAddressHeaders.productId,
                  cancelToken: cancelToken,
                );

            return product.fold(
              (failure) => Left(
                FetchProductFailure(
                  productId: cartItem.productAddressHeaders.productId,
                  rawError: failure,
                  stackTrace: failure.stackTrace,
                ),
              ),
              (product) => Right(
                CartProductWithRealValues(
                  cartProductEntity: CartProductEntity(
                    productAddressHeaders: cartItem.productAddressHeaders,
                    productSpecifies: cartItem.productSpecifies,
                    productAdditions: cartItem.productAdditions,
                    productQuantity: cartItem.productQuantity,
                    productNotes: cartItem.productNotes,
                    cartProductId: cartItem.cartProductId,
                  ),
                  productEntity: product,
                ),
              ),
            );
          }),
        );

        final List<CartProductWithRealValues> finalProducts = [];
        final List<FetchProductFailure> finalProductFailures = [];

        for (final element in cartProductWithRealValuesOrFailureList) {
          if (element.isRight()) {
            final res = element.getOrElse(() => throw Exception());
            finalProducts.add(res);
          } else {
            final failure = element.swap().getOrElse(() => throw Exception());
            if (failure is FetchProductFailure) {
              finalProductFailures.add(failure);
            }
          }
        }

        final List all = [...finalProducts, ...finalProductFailures];

        return Right(all);
      },
    );
  }

  @override
  Future<Either<Failure, Unit>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .removeItemFromCart(
          userId: userId,
          itemId: itemId,
          cancelToken: cancelToken,
        );

    return result.fold((failure) => Left(failure), (response) => Right(unit));
  }
}
