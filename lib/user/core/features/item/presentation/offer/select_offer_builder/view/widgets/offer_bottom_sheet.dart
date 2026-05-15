import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/constants/offer_bottom_sheet_variables.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/add_offer_to_cart_button.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_back_and_like_row.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_counter_builder.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_description.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_expiration_date.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_images.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_name.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_notes.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_price.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_products.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_reviews.dart';

import 'package:shopping/user/injection_container.dart' as di;
import '../../../../../../../utils/color_manager.dart';
import '../../controller/select_offer_cubit.dart';
import '../../controller/select_offer_states.dart';

WidgetBuilder offerBottomSheet({
  required BuildContext pageContext,
  required OfferWithRealProductsValues offer,
}) {
  return (BuildContext bottomSheetBuilderContext) {
    final double bottomPaddingForKeyboard =
        OfferBottomSheetVariables.getBottomPadding(bottomSheetBuilderContext);

    return BlocProvider(
      create: (_) => di.sl<SelectOfferCubit>()..start(offer: offer),
      child: BlocListener<SelectOfferCubit, SelectOfferStates>(
        listener: (listenerContext, listenerState) =>
            OfferBottomSheetVariables.listener(
              listenerContext,
              listenerState,
              pageContext,
              bottomSheetBuilderContext,
            ),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomPaddingForKeyboard),
          child: FractionallySizedBox(
            heightFactor: 0.8,
            child: Container(
              color: ColorManager.backgroundColor(
                context: bottomSheetBuilderContext,
              ),
              child: Stack(
                children: [
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        const OfferImagesBuilder(),
                        Padding(
                          padding: EdgeInsets.all(10.0.r),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              OfferName(offerName: offer.offerName),
                              SizedBox(height: 8.h),
                              OfferDescription(offerDescription: offer.offerDescription),
                              OfferProducts(offer: offer),
                              SizedBox(height: 8.r),
                              OfferCounterBuilder(offer: offer),
                              SizedBox(height: 8.h),
                              OfferPrice(offer: offer),
                              SizedBox(height: 8.h),
                              OfferExpirationDate(offer: offer),
                              SizedBox(height: 8.h),
                              const OfferNotes(),
                              SizedBox(height: 8.h),
                              OfferReviews(offer: offer),
                              SizedBox(height: 6.h),
                              AddOfferToCartButton(offer: offer),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  OfferBackAndLikeRow(
                    offer: offer,
                    bottomSheetBuilderContext: bottomSheetBuilderContext,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  };
}
