import 'package:flutter/material.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_bottom_sheet_builder.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/constants.dart';
import '../../../../../../utils/app_constants.dart';
import '../../../../domain/entities/offer_entities/offer_with_real_products_values.dart';

mixin OfferBottomSheetMixin {
  void selectedOffer({
    required BuildContext pageContext,
    required OfferWithRealProductsValues offer,
  }) {
    if (AppConstants.offerDateInlineCondition(theOffer: offer) ==
        AppConstants.expiredText) {
      return;
    }
    showModalBottomSheet(
      enableDrag: false,
      useRootNavigator: true,
      shape: ItemConstants.bottomSheetShape,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      context: pageContext,
      isScrollControlled: true,
      builder: offerBottomSheetBuilder(pageContext: pageContext, offer: offer),
    );
  }
}
