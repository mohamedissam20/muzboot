import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class SearchBarTextFormField extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;

  const SearchBarTextFormField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hintText,
  });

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
    return TextFormField(
      textAlignVertical: TextAlignVertical.center,
      enabled: true,
      style: TextStyles.font14Regular(context: context),
      cursorColor: ColorManager.appMainColor(context: context),
      keyboardType: TextInputType.text,
      onChanged: widget.onChanged,
      controller: widget.controller,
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
        labelText: widget.hintText,
        labelStyle: TextStyles.font14Regular(context: context),
      ),
    );
  }
}
