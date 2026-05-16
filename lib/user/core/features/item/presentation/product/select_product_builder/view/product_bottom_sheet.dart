import 'package:flutter/material.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/view/widgets/product_bottom_sheet_builder.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/constants.dart';
import '../../../../domain/entities/product_entities/product_with_real_values.dart';

mixin ProductBottomSheetMixin {
  void selectProduct({
    required BuildContext pageContext,
    required ProductWithRealValues product,
  }) {
    showModalBottomSheet(
      enableDrag: false,
      useRootNavigator: true,
      shape: ItemConstants.bottomSheetShape,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      context: pageContext,
      isScrollControlled: true,
      builder: productBottomSheetBuilder(pageContext: pageContext, product: product),
    );
  }
}
