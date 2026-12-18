import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../text_form_fields/shared_field_components.dart';

class DropDownMenuHelper extends StatelessWidget {
  final bool enable;
  final List<String> dropdownList;
  final ValueChanged<String> onSelectedFunction;
  final String? initialSelection;
  final String label;
  final bool isFullWidth;
  final bool hasOtherString;
  final bool successColor;
  final String? Function(String?)? validator;
  final IconData? leadingIcon;
  final FocusNode? focusNode;

  const DropDownMenuHelper({
    super.key,
    required this.enable,
    required this.dropdownList,
    required this.onSelectedFunction,
    required this.initialSelection,
    required this.label,
    required this.isFullWidth,
    required this.hasOtherString,
    required this.successColor,
    this.validator,
    this.leadingIcon,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final List<String> optionValues = dropdownList.toSet().toList();

    final List<DropdownMenuEntry<String>> dropdownMenuEntries = [
      for (final String item in optionValues)
        DropdownMenuEntry<String>(
          value: item,
          label: item,
          labelWidget: Text(
            item,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.onSurface),
          ),
        ),
      if (hasOtherString && !optionValues.contains(''))
        DropdownMenuEntry<String>(
          value: '',
          label: 'Other',
          labelWidget: Text(
            'Other',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.onSurface),
          ),
        ),
    ];
    final String? safeInitialSelection =
        initialSelection != null &&
            dropdownMenuEntries.any(
              (DropdownMenuEntry<String> entry) =>
                  entry.value == initialSelection,
            )
        ? initialSelection
        : null;

    return FormField<String>(
      initialValue: safeInitialSelection,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (FormFieldState<String> field) {
        final bool isValidField = successColor && field.errorText == null;
        final Color fieldIconColor = SharedFieldComponents.iconColor(
          context: context,
          isValidField: isValidField,
        );

        return InputDecorator(
          decoration: InputDecoration(
            isDense: true,
            filled: false,
            contentPadding: EdgeInsets.zero,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            error: field.errorText == null
                ? null
                : Padding(
                    padding: EdgeInsetsDirectional.only(start: 14.w),
                    child: Text(field.errorText!),
                  ),
            errorMaxLines: 2,
          ),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double screenWidth = MediaQuery.sizeOf(context).width;
              final double availableWidth = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : screenWidth;
              final double menuWidth = isFullWidth
                  ? availableWidth
                  : math.max(0.0, (availableWidth - 3.w) / 2);
              final double screenHeight = MediaQuery.sizeOf(context).height;
              final double availableMenuHeight = math.max(
                0.0,
                screenHeight - MediaQuery.paddingOf(context).vertical,
              );
              final double maximumMenuHeight = math.min(
                420.h,
                availableMenuHeight,
              );
              final double minimumMenuHeight = math.min(
                220.h,
                maximumMenuHeight,
              );
              final double desiredMenuHeight = screenHeight * 0.42;
              final double menuHeight = desiredMenuHeight
                  .clamp(minimumMenuHeight, maximumMenuHeight)
                  .toDouble();

              return DropdownMenu<String>(
                enabled: enable,
                focusNode: focusNode,
                initialSelection: field.value ?? safeInitialSelection,
                width: menuWidth,
                inputDecorationTheme:
                    SharedFieldComponents.dropdownInputDecorationTheme(
                      context: context,
                      isValidField: isValidField,
                      isEnabled: enable,
                    ),
                leadingIcon: leadingIcon == null
                    ? null
                    : Icon(leadingIcon, size: 18.r, color: fieldIconColor),
                label: Text(label),
                trailingIcon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: fieldIconColor,
                  size: 21.r,
                ),
                menuHeight: menuHeight,
                menuStyle: MenuStyle(
                  backgroundColor: WidgetStatePropertyAll(
                    colors.surfaceContainerLow,
                  ),
                  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                  visualDensity: VisualDensity.compact,
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                  ),
                  elevation: const WidgetStatePropertyAll(8),
                ),
                textStyle: SharedFieldComponents.fieldStyle(
                  context: context,
                  isValidField: isValidField,
                ),
                enableSearch: false,
                dropdownMenuEntries: dropdownMenuEntries,
                onSelected: (String? value) {
                  if (value == null) return;
                  field.didChange(value);
                  onSelectedFunction(value);
                },
              );
            },
          ),
        );
      },
    );
  }
}
