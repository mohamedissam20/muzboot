import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/review/reviews_entity.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_states.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/item_reviews_builder.dart';

class OfferReviews extends StatelessWidget {
  final OfferWithRealProductsValues offer;
  const OfferReviews({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      SelectOfferCubit,
      SelectOfferStates,
      ({
        bool isReviewsLoading,
        bool isReviewsOpened,
        List<ReviewsEntity>? reviews,
        bool startLoading,
      })
    >(
      selector: (SelectOfferStates state) => (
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
          fullStars: offer.offerFullStars,
          halfStars: offer.offerHalfStars,
          emptyStars: offer.offerEmptyStars,
          onToggleReviews: () {
            if (reviewsModel.isReviewsOpened) {
              SelectOfferCubit.get(reviewsBuilderContext).closeReviews();
            } else if (reviewsModel.reviews == null) {
              SelectOfferCubit.get(reviewsBuilderContext).getReviews(offer);
            } else {
              SelectOfferCubit.get(reviewsBuilderContext).openReviews();
            }
          },
        );
      },
    );
  }
}
