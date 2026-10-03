import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/like_use_case.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/unlike_use_case.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import '../app_cubit.dart';

class LikeAndUnlikeHandler {
  final AppCubit _cubit;
  final LikeUseCase likeUseCase;
  final UnlikeUseCase unlikeUseCase;

  CancelToken? likeCancelToken;
  CancelToken? unlikeCancelToken;

  LikeAndUnlikeHandler(
    this._cubit, {
    required this.likeUseCase,
    required this.unlikeUseCase,
  });

  Future<void> like({required ProductEntity item}) async {
    likeCancelToken = CancelToken();

    _cubit.emit(
      _cubit.state.copyWith(
        likes: List<ProductAddressHeadersEntity>.from(_cubit.state.likes)
          ..add(
            ProductAddressHeadersEntity(
              productPartition: item.productPartition.partitionId,
              productBrand: item.productBrand.brandId!,
              productCategory: item.productCategory.categoryId,
              productId: item.productId!,
            ),
          ),
        likedItems: List<ProductEntity>.from(_cubit.state.likedItems)
          ..add(item),
      ),
    );

    final Either<Failure, Unit> likeResult = await likeUseCase.call(
      userId: AppConstants.user!.id!,
      item: ProductAddressHeadersEntity(
        productPartition: item.productPartition.partitionId,
        productBrand: item.productBrand.brandId!,
        productCategory: item.productCategory.categoryId,
        productId: item.productId!,
      ),
      cancelToken: likeCancelToken!,
    );

    return likeResult.fold((Failure failure) {
      if (failure is! ConflictFailure) {
        _cubit.emit(
          _cubit.state.copyWith(
            likes: List<ProductAddressHeadersEntity>.from(_cubit.state.likes)
              ..removeWhere(
                (element) => (element.productId == item.productId),
              ),
            likedItems: List<ProductEntity>.from(_cubit.state.likedItems)
              ..removeWhere(
                (element) => (element.productId == item.productId),
              ),
          ),
        );
        return showToast(text: failure.message, state: ToastStates.error);
      }
    }, (_) => unit);
  }

  Future<void> unlike({required ProductEntity item}) async {
    final int index = _cubit.state.likedItems.indexWhere(
      (element) => element.productId == item.productId,
    );

    unlikeCancelToken = CancelToken();

    _cubit.emit(
      _cubit.state.copyWith(
        likes: List<ProductAddressHeadersEntity>.from(_cubit.state.likes)
          ..removeWhere((element) => (element.productId == item.productId)),
        likedItems: List<ProductEntity>.from(_cubit.state.likedItems)
          ..removeWhere((element) => (element.productId == item.productId)),
      ),
    );

    final Either<Failure, Unit> unlikeResult = await unlikeUseCase.call(
      userId: AppConstants.user!.id!,
      itemId: item.productId!,
      cancelToken: unlikeCancelToken!,
    );

    return unlikeResult.fold((Failure failure) {
      _cubit.emit(
        _cubit.state.copyWith(
          likes: List<ProductAddressHeadersEntity>.from(_cubit.state.likes)
            ..insert(
              index,
              ProductAddressHeadersEntity(
                productPartition: item.productPartition.partitionId,
                productBrand: item.productBrand.brandId!,
                productCategory: item.productCategory.categoryId,
                productId: item.productId!,
              ),
            ),
          likedItems: List<ProductEntity>.from(_cubit.state.likedItems)
            ..insert(index, item),
        ),
      );
      return showToast(text: failure.message, state: ToastStates.error);
    }, (_) => unit);
  }

  void dispose() {
    likeCancelToken?.cancel();
    unlikeCancelToken?.cancel();
  }
}
