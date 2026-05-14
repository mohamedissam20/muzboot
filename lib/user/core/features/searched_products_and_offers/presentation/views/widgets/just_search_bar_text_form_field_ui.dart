import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class JustSearchBarTextFormFieldUI extends StatelessWidget {
  final void Function() setSearchState;
  const JustSearchBarTextFormFieldUI({super.key, required this.setSearchState});

  @override
  Widget build(BuildContext context) {
    final InputBorder fixedBorder = SharedFieldComponents.enableBorder(
      context: context,
      isValidField: true,
    );
    return TextFormField(
      textAlignVertical: TextAlignVertical.center,
      enabled: true,
      style: TextStyles.font14Regular(context: context),
      cursorColor: ColorManager.appMainColor(context: context),
      keyboardType: TextInputType.text,
      onTap: setSearchState,
      autofocus: false,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        isCollapsed: true,
        fillColor: SharedFieldComponents.formFieldFillColor(
          isEnabled: true,
          context: context,
        ),
        enabledBorder: fixedBorder,
        focusedBorder: fixedBorder,
        border: fixedBorder,
        disabledBorder: fixedBorder,
        prefixIcon: Icon(
          Icons.search,
          color: ColorManager.grey(context: context),
          size: 25.r,
        ),
        labelText: 'Search items...',
        labelStyle: TextStyles.font14Regular(context: context),
      ),
    );
  }
}
