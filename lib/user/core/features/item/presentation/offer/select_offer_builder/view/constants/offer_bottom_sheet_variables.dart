import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_states.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class OfferBottomSheetVariables {
  static final ShapeBorder bottomSheetShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(10.r),
      topRight: Radius.circular(10.r),
    ),
  );

  static double getOfferOldPrice({required OfferWithRealProductsValues offer}) {
    double theOldPrice = 0;
    for (OfferProductWithRealProductsValues offerProduct
        in offer.offerProducts) {
      theOldPrice +=
          (offerProduct.offerProduct.productPrice +
          offerProduct.offerProductOfferPieces);
    }
    return theOldPrice;
  }

  static double getBottomPadding(BuildContext context) =>
      MediaQuery.of(context).viewInsets.bottom;

  static void listener(
    BuildContext listenerContext,
    SelectOfferStates listenerState,
    BuildContext pageContext,
    BuildContext bottomSheetBuilderContext,
  ) {
    if (listenerState is FinishSubmittingOffer) {
      Navigator.pop(bottomSheetBuilderContext);
      if (listenerState.anyCartChanges == true) {
        ScaffoldMessenger.of(pageContext).showSnackBar(
          SnackBar(
            backgroundColor: ColorManager.appMainColor(
              context: listenerContext,
            ),
            content: Row(
              children: [
                Icon(
                  Icons.add_shopping_cart,
                  color: ColorManager.themeReverseColor(
                    context: listenerContext,
                  ),
                  size: 20.r,
                ),
                SizedBox(width: 6),
                Text(
                  'Successfully Added',
                  style: TextStyles.font20Regular(context: listenerContext)
                      .copyWith(
                        color: ColorManager.themeReverseColor(
                          context: listenerContext,
                        ),
                      ),
                ),
                Spacer(),
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(pageContext).clearSnackBars();
                  },
                  child: Row(
                    children: [
                      Text(
                        'Cart',
                        style:
                            TextStyles.font20Regular(
                              context: listenerContext,
                            ).copyWith(
                              color: ColorManager.themeReverseColor(
                                context: listenerContext,
                              ),
                            ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: ColorManager.themeReverseColor(
                          context: listenerContext,
                        ),
                        size: 20.r,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
  }
}
