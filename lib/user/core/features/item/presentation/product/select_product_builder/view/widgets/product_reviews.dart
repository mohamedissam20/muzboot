import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/review/reviews_entity.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_states.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/item_reviews_builder.dart';

class ProductReviews extends StatelessWidget {
  final ProductWithRealValues product;
  const ProductReviews({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final SelectProductCubit cubit = SelectProductCubit.get(context);
    return BlocSelector<
      SelectProductCubit,
      SelectProductStates,
      ({
        bool isReviewsLoading,
        bool isReviewsOpened,
        List<ReviewsEntity>? reviews,
        bool startLoading,
      })
    >(
      selector: (SelectProductStates state) => (
        isReviewsOpened: state.isReviewsOpened,
        isReviewsLoading: state.isReviewsLoading,
        reviews: state.reviews,
        startLoading: state.startLoading,
      ),
      builder: (reviewsBuilderContext, reviewsModel) {
        return ItemReviewsBuilder(
          isReviewsOpened: reviewsModel.isReviewsOpened,
          isReviewsLoading: reviewsModel.isReviewsLoading,
          startLoading: reviewsModel.startLoading,
          reviews: reviewsModel.reviews,
          fullStars: product.productEntity.productFullStars,
          halfStars: product.productEntity.productHalfStars,
          emptyStars: product.productEntity.productEmptyStars,
          onToggleReviews: () {
            if (reviewsModel.isReviewsOpened) {
              cubit.closeReviews();
            } else if (reviewsModel.reviews == null) {
              cubit.getReviews(product);
            } else {
              cubit.openReviews();
            }
          },
        );
      },
    );
  }
}
