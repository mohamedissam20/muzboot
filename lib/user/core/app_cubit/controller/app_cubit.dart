import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/like_use_case.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/unlike_use_case.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import '../../failures/failure.dart';
import '../../features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import '../../router/routes.dart';
import 'app_states.dart';
part 'controller_methods/brightness_toggle.dart';

class AppCubit extends Cubit<AppStates>{
  final LikeUseCase likeUseCase;
  final UnlikeUseCase unlikeUseCase;

  final bool initialIsDarkTheme;
  final bool initialIsPhoneWidth;

  AppCubit({
    required this.likeUseCase,
    required this.unlikeUseCase,
    required this.initialIsDarkTheme,
    required this.initialIsPhoneWidth,
  }) : super(
         AppStates.initial(
           isDarkTheme: initialIsDarkTheme,
           isPhoneWidth: initialIsPhoneWidth,
         ),
       );

  @override
  void emit(AppStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  CancelToken? likeCancelToken;
  CancelToken? unlikeCancelToken;

  Future<void> like({required ProductEntity item}) async {
    likeCancelToken = CancelToken();

    emit(
      state.copyWith(
        likes: List<ProductAddressHeadersEntity>.from(state.likes)
          ..add(
            ProductAddressHeadersEntity(
              productPartition: item.productPartition.partitionId,
              productBrand: item.productBrand.brandId!,
              productCategory: item.productCategory.categoryId,
              productId: item.productId!,
            ),
          ),
        likedItems: List<ProductEntity>.from(state.likedItems)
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
        emit(
          state.copyWith(
            likes: List<ProductAddressHeadersEntity>.from(state.likes)
              ..removeWhere(
                    (element) =>
                (element.productId == item.productId),
              ),
            likedItems: List<ProductEntity>.from(state.likedItems)
              ..removeWhere(
                    (element) =>
                (element.productId == item.productId),
              ),
          ),
        );
        return showToast(text: failure.message, state: ToastStates.error);
      }
    }, (_) => unit);
  }

  Future<void> unlike({required ProductEntity item}) async {

    int index = state.likedItems.indexWhere((element) => element.productId == item.productId);

    unlikeCancelToken = CancelToken();

    emit(
      state.copyWith(
        likes: List<ProductAddressHeadersEntity>.from(state.likes)
          ..removeWhere((element) => (element.productId == item.productId)),
        likedItems: List<ProductEntity>.from(state.likedItems)
          ..removeWhere((element) => (element.productId == item.productId)),
      ),
    );

    final Either<Failure, Unit> unlikeResult = await unlikeUseCase.call(
      userId: AppConstants.user!.id!,
      itemId: item.productId!,
      cancelToken: unlikeCancelToken!,
    );

    return unlikeResult.fold((Failure failure) {
      emit(
        state.copyWith(
          likes: List<ProductAddressHeadersEntity>.from(state.likes)
            ..insert(
              index,
              ProductAddressHeadersEntity(
                productPartition: item.productPartition.partitionId,
                productBrand: item.productBrand.brandId!,
                productCategory: item.productCategory.categoryId,
                productId: item.productId!,
              ),
            ),
          likedItems: List<ProductEntity>.from(state.likedItems)..insert(index, item),
        ),
      );
      return showToast(text: failure.message, state: ToastStates.error);
    }, (_) => unit);
  }

  bool likesContainProduct({required ProductEntity product}) {
    bool isLiked = false;
    state.likes.map((like) {
      if (like.productId == product.productId) {
        isLiked = true;
      }
    });
    return isLiked;
  }

  void cleanFavoritesScreen() {
    final List<int> removedIndexes = [];
    for (int i = 0; i < state.likedItems.length; i++) {
      final ProductEntity item = state.likedItems[i];
      if (!likesContainProduct(product: item)) {
        removedIndexes.add(i);
      }
    }
    final List<ProductEntity> likedItems = List<ProductEntity>.from(state.likedItems);
    removedIndexes.map((index) {
      likedItems.removeAt(index);
    });
    emit(state.copyWith(likedItems: likedItems));
  }

  void setUserLocation({
    required String writtenLocation,
    required LatLng latLng,
  }) {
    AppConstants.user = AppConstants.user!.copyWith(
      writtenLocation: writtenLocation,
      lat: latLng.latitude,
      lng: latLng.longitude,
    );
    emit(state.copyWith(writtenLocation: writtenLocation));
  }

  void setNameAndImage({
    required String firstname,
    required String lastname,
    required String? image,
  }) => emit(
    state.copyWith(firstName: firstname, lastName: lastname, image: image),
  );

  void clearAppData(){
    AppConstants.user = null;
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    emit(
      state.copyWith(
        likes: [],
        likedItems: [],
        image: null,
        firstName: null,
        lastName: null,
        writtenLocation: null,
      ),
    );
  }

  Future<void> logout() async {

    clearAppData();

    await AppConstants.cacheHelper.removeData(
      key: AppConstants.cacheHelper.isLoggedIn,
    );

    final remindMeKey = AppConstants.cacheHelper.getData(
      key: AppConstants.cacheHelper.remindMe,
    );

    if (remindMeKey.isLeft()) {
      await AppConstants.secureStorageHelper.removeData(
        key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
      );
      Routes.resetTo(Routes.registerScreen);
    } else {
      final data = remindMeKey.getOrElse(() => throw Exception());
      if (data != null) {
        Routes.resetTo(Routes.remindMeScreen);
      } else {
        await AppConstants.secureStorageHelper.removeData(
          key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
        );
        Routes.resetTo(Routes.registerScreen);
      }
    }
  }
}
