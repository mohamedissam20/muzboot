import 'package:flutter/material.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/constants/offer_bottom_sheet_variables.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/view/widgets/offer_bottom_sheet.dart';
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
      shape: OfferBottomSheetVariables.bottomSheetShape,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      context: pageContext,
      isScrollControlled: true,
      builder: offerBottomSheet(pageContext: pageContext, offer: offer),
    );
  }
}
