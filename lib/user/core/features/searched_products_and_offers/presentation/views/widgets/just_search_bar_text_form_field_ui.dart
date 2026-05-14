import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';

class JustSearchBarTextFormFieldUI extends StatelessWidget {
  const JustSearchBarTextFormFieldUI({super.key});

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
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
      onTap: () {
        cubit.searchState();
      },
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
