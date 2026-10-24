import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/custom_failures/custom_failures.dart';
import 'package:shopping/user/core/failures/custom_failures/custom_failure_mapper.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/cart_product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/cart_product_entity.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

class CartRepositoryImplementation implements CartRepositoryAbstraction {
  final CartRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  const CartRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
    required this.sharedRepositoryImplementationMethods,
  });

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
                CustomFailureMapper.fromProductFetchFailure(
                  productId: cartItem.productAddressHeaders.productId,
                  rawError: failure,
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
