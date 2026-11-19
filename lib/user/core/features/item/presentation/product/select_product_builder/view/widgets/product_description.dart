import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/contains_arabic.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class ProductDescription extends StatelessWidget {
  final String? productDescription;
  const ProductDescription({super.key, required this.productDescription});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            productDescription ?? "No Description",
            maxLines: 200,
            overflow: TextOverflow.ellipsis,
            textDirection:
                containsArabic(productDescription ?? "No Description")
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: TextStyles.font19Regular(
              context: context,
            ).copyWith(color: ColorManager.grey(context: context)),
          ),
        ),
      ],
    );
  }
}
