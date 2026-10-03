import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import '../app_cubit.dart';

class CleanFavoritesScreenHandler {
  final AppCubit _cubit;

  CleanFavoritesScreenHandler(this._cubit);

  bool _likesContainProduct({required ProductEntity product}) {
    bool isLiked = false;
    for (final like in _cubit.state.likes) {
      if (like.productId == product.productId) {
        isLiked = true;
        break;
      }
    }
    return isLiked;
  }

  void cleanFavoritesScreen() {
    final List<int> removedIndexes = [];
    for (int i = 0; i < _cubit.state.likedItems.length; i++) {
      final ProductEntity item = _cubit.state.likedItems[i];
      if (!_likesContainProduct(product: item)) {
        removedIndexes.add(i);
      }
    }
    final List<ProductEntity> likedItems = List<ProductEntity>.from(
      _cubit.state.likedItems,
    );
    for (final index in removedIndexes.reversed) {
      likedItems.removeAt(index);
    }
    _cubit.emit(_cubit.state.copyWith(likedItems: likedItems));
  }
}
