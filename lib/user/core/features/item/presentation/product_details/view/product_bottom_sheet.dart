import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/presentation/product_details/view/widgets/product_bottom_sheet_builder.dart';
import 'package:shopping/user/core/features/item/presentation/product_details/view/widgets/constants.dart';

mixin ProductBottomSheetMixin {
  void selectProduct({
    required BuildContext pageContext,
    required ProductEntity product,
  }) {
    showModalBottomSheet(
      enableDrag: false,
      useRootNavigator: true,
      shape: ItemConstants.bottomSheetShape,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      context: pageContext,
      isScrollControlled: true,
      builder: productBottomSheetBuilder(
        pageContext: pageContext,
        product: product,
      ),
    );
  }
}
