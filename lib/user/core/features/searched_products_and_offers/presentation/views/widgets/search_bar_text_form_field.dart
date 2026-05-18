import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/presentation/controller/search_products_and_offers_cubit.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class SearchBarTextFormField extends StatefulWidget {
  const SearchBarTextFormField({super.key});

  @override
  State<SearchBarTextFormField> createState() => _SearchBarTextFormFieldState();
}

class _SearchBarTextFormFieldState extends State<SearchBarTextFormField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (mounted) _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchProductsAndOffersCubit>();
    return TextFormField(
      textAlignVertical: TextAlignVertical.center,
      enabled: true,
      style: TextStyles.font14Regular(context: context),
      cursorColor: ColorManager.appMainColor(context: context),
      keyboardType: TextInputType.text,
      onChanged: (value) {
        cubit.searchHandle(text: value.trim());
      },
      controller: cubit.controller,
      focusNode: _focusNode,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        isCollapsed: true,
        fillColor: SharedFieldComponents.formFieldFillColor(
          isEnabled: true,
          context: context,
        ),
        enabledBorder: SharedFieldComponents.enableBorder(
          context: context,
          isValidField: true,
        ),
        focusedBorder: SharedFieldComponents.focusedBorder(
          context: context,
          isValidField: true,
        ),
        border: SharedFieldComponents.border(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        disabledBorder: SharedFieldComponents.disabledBorder(context: context),
        prefixIconConstraints: BoxConstraints(
          minHeight: AppConstants.formFieldsAndButtonsHeight,
          minWidth: AppConstants.formFieldsAndButtonsHeight,
        ),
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
