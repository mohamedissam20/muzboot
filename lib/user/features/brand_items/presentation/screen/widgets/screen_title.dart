import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/if_text_big_then_slide.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';

class ScreenTitle extends StatelessWidget {
  final ItemsScreenParametersEntity itemsScreenParametersEntity;
  const ScreenTitle({super.key, required this.itemsScreenParametersEntity});

  @override
  Widget build(BuildContext context) {
    return IfTextBigThenSlide(
      text: itemsScreenParametersEntity.brandEntity.brandName,
      textStyle: TextStyles.font24SemiBold(
        context: context,
      ).copyWith(color: ColorManager.appMainColor(context: context)),
      ifTextIsNotBig: TextPositionIfNotSliding.center,
    );
  }
}
