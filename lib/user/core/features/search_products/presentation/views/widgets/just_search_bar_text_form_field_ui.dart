import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class JustSearchBarTextFormFieldUI extends StatelessWidget {
  final void Function() setSearchState;
  final String hintText;

  const JustSearchBarTextFormFieldUI({
    super.key,
    required this.setSearchState,
    this.hintText = 'Search products...',
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: setSearchState,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: SharedFieldComponents.formFieldFillColor(
            isEnabled: true,
            context: context,
          ),
          border: Border.all(
            color: ColorManager.grey(context: context),
            width: 1,
          ),
          borderRadius: SharedFieldComponents.borderRadius,
        ),
        child: Row(
          children: [
            Icon(
              Icons.search,
              color: ColorManager.grey(context: context),
              size: 25.r,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                hintText,
                style: TextStyles.font14Regular(context: context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
