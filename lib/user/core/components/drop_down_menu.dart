import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/shared/utils/text_styles.dart';
import '../../../shared/utils/color_manager.dart';
import '../../../shared/app_constants.dart';

class DropDownMenuHelper extends StatelessWidget {
  final bool enable;
  final BuildContext context;
  final List dropdownList;
  final void Function(String) onSelectedFunction;
  final String? initialSelection;
  final String label;
  final bool isFullWidth;
  final bool hasOtherString;
  final bool successColor;

  const DropDownMenuHelper({
    super.key,
    required this.enable,
    required this.context,
    required this.dropdownList,
    required this.onSelectedFunction,
    required this.initialSelection,
    required this.label,
    required this.isFullWidth,
    required this.hasOtherString,
    required this.successColor,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownMenu(
      enabled: enable,
      initialSelection: initialSelection,
      width: isFullWidth
          ? MediaQuery.sizeOf(context).width
          : (MediaQuery.sizeOf(context).width / 2) - (3.w),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: enable
            ? ColorManager.appMainColorReverse(context: context)
            : ColorManager.grey(context: context),
        border: OutlineInputBorder(borderSide: BorderSide(width: 1.5.r)),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            width: 1.5.r,
            color: successColor == false
                ? enable
                      ? ColorManager.error(context: context)
                      : ColorManager.themeReverseColor(context: context)
                : ColorManager.themeReverseColor(context: context),
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            width: 1.5.r,
            color: ColorManager.grey(context: context),
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        suffixIconConstraints: BoxConstraints(
          minHeight: AppConstants.formFieldsAndButtonsHeight,
          minWidth: AppConstants.formFieldsAndButtonsHeight,
          maxHeight: AppConstants.formFieldsAndButtonsHeight,
          maxWidth: AppConstants.formFieldsAndButtonsHeight,
        ),
        constraints: BoxConstraints(
          minHeight: AppConstants.formFieldsAndButtonsHeight,
          maxHeight: AppConstants.formFieldsAndButtonsHeight,
        ),
      ),
      label: Text(
        label,
        style: TextStyles.font13Regular(context: context).copyWith(
          color: successColor == false
              ? enable
                    ? Colors.red
                    : ColorManager.themeReverseColor(context: context)
              : ColorManager.themeReverseColor(context: context),
        ),
      ),
      trailingIcon: Icon(
        Icons.arrow_drop_down,
        color: successColor == false
            ? enable
                  ? ColorManager.error(context: context)
                  : ColorManager.themeReverseColor(context: context)
            : enable
            ? ColorManager.themeReverseColor(context: context)
            : ColorManager.grey(context: context),
        size: 14.r,
      ),
      menuHeight: MediaQuery.sizeOf(context).height / 4,
      menuStyle: MenuStyle(
        backgroundColor: WidgetStateProperty.all(
          ColorManager.appMainColorReverse(context: context),
        ),
        padding: WidgetStateProperty.all(EdgeInsets.zero),
        visualDensity: VisualDensity.compact,
      ),
      textStyle: TextStyles.font13Regular(context: context).copyWith(
        color: successColor == false
            ? enable
                  ? Colors.red
                  : ColorManager.themeReverseColor(context: context)
            : ColorManager.themeReverseColor(context: context),
      ),
      enableSearch: false,
      dropdownMenuEntries: [
        ...dropdownList.map(
          (item) => DropdownMenuEntry<String>(
            value: item,
            label: item.toString(),
            labelWidget: Text(
              item.toString(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.font13Regular(context: context).copyWith(
                color: successColor == false
                    ? enable
                          ? Colors.red
                          : ColorManager.themeReverseColor(context: context)
                    : ColorManager.themeReverseColor(context: context),
              ),
            ),
          ),
        ),
        if (hasOtherString)
          DropdownMenuEntry<String>(
            value: "",
            label: "other",
            labelWidget: Text(
              "other",
              style: TextStyles.font13Regular(context: context).copyWith(
                color: successColor == false
                    ? enable
                          ? Colors.red
                          : ColorManager.themeReverseColor(context: context)
                    : enable
                    ? ColorManager.themeReverseColor(context: context)
                    : ColorManager.grey(context: context),
              ),
            ),
          ),
      ],
      onSelected: (value) {
        onSelectedFunction(value!);
      },
    );
  }
}
