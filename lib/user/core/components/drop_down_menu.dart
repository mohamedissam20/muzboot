import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class DropDownMenuHelper extends StatelessWidget {
  final bool enable;
  final List<String> dropdownList;
  final ValueChanged<String> onSelectedFunction;
  final String? initialSelection;
  final String label;
  final bool isFullWidth;
  final bool hasOtherString;
  final bool successColor;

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
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final BorderRadius borderRadius = BorderRadius.circular(16.r);
    final Color borderColor = successColor
        ? colors.outlineVariant
        : colors.error;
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

    return LayoutBuilder(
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
        final double maximumMenuHeight = math.min(420.h, availableMenuHeight);
        final double minimumMenuHeight = math.min(220.h, maximumMenuHeight);
        final double desiredMenuHeight = screenHeight * 0.42;
        final double menuHeight = desiredMenuHeight
            .clamp(minimumMenuHeight, maximumMenuHeight)
            .toDouble();

        return DropdownMenu<String>(
          enabled: enable,
          initialSelection: safeInitialSelection,
          width: menuWidth,
          inputDecorationTheme: InputDecorationTheme(
            isDense: false,
            filled: true,
            fillColor: enable
                ? colors.surfaceContainerLow
                : colors.surfaceContainerHigh,
            contentPadding: EdgeInsetsDirectional.fromSTEB(
              17.w,
              15.h,
              12.w,
              15.h,
            ),
            border: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(
                color: enable ? borderColor : colors.outlineVariant,
                width: !successColor && enable ? 1.4 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(
                color: !successColor && enable ? colors.error : colors.primary,
                width: 1.8,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
            constraints: BoxConstraints(minHeight: 54.h, maxHeight: 54.h),
            labelStyle: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          label: Text(label),
          trailingIcon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: enable ? colors.onSurfaceVariant : colors.outline,
            size: 21.r,
          ),
          menuHeight: menuHeight,
          menuStyle: MenuStyle(
            backgroundColor: WidgetStatePropertyAll(colors.surfaceContainerLow),
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            visualDensity: VisualDensity.compact,
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
            ),
            elevation: const WidgetStatePropertyAll(8),
          ),
          textStyle: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.onSurface),
          enableSearch: false,
          dropdownMenuEntries: dropdownMenuEntries,
          onSelected: (String? value) {
            if (value != null) onSelectedFunction(value);
          },
        );
      },
    );
  }
}
