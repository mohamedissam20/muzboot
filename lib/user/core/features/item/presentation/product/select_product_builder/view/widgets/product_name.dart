import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/if_text_big_then_slide.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ProductName extends StatelessWidget {
  final String productName;
  const ProductName({super.key, required this.productName});

  @override
  Widget build(BuildContext context) {
    return IfTextBigThenSlide(
      text: productName,
      textStyle: TextStyles.font25Bold(context: context),
      ifTextIsNotBig: TextPositionIfNotSliding.notCenter,
    );
  }
}
