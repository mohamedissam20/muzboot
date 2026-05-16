import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_states.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_states.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ItemConstants {
  static void listener(
    BuildContext listenerContext,
    dynamic listenerState,
    BuildContext pageContext,
    BuildContext bottomSheetBuilderContext,
  ) {
    final bool anyCartChanges;
    if (listenerState is FinishSubmittingProduct) {
      anyCartChanges = listenerState.anyCartChanges;
    } else if (listenerState is FinishSubmittingOffer) {
      anyCartChanges = listenerState.anyCartChanges;
    } else {
      return;
    }

    Navigator.pop(bottomSheetBuilderContext);

    if (anyCartChanges == true) {
      ScaffoldMessenger.of(pageContext).showSnackBar(
        SnackBar(
          backgroundColor: ColorManager.appMainColor(context: listenerContext),
          content: Row(
            children: [
              Icon(
                Icons.add_shopping_cart,
                color: ColorManager.themeReverseColor(context: listenerContext),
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
                      style: TextStyles.font20Regular(context: listenerContext)
                          .copyWith(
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

  static EdgeInsets getBottomPadding(BuildContext context) => EdgeInsets.only(
    bottom: MediaQuery.of(context).viewInsets.bottom,
  );

  static final ShapeBorder bottomSheetShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(10.r),
      topRight: Radius.circular(10.r),
    ),
  );
}
