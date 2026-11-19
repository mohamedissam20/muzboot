import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class DropDownMenuHelper extends StatelessWidget {
  final bool enable;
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
    final colors = Theme.of(context).colorScheme;
    final borderRadius = BorderRadius.circular(16.r);
    final fieldHeight = AppConstants.formFieldsAndButtonsHeight;
    final borderColor = successColor ? colors.outlineVariant : colors.error;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final menuWidth = isFullWidth
            ? availableWidth
            : ((availableWidth - 3.w) / 2)
                  .clamp(0.0, availableWidth)
                  .toDouble();

        return DropdownMenu<String>(
          enabled: enable,
          initialSelection: initialSelection,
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
            constraints: BoxConstraints(
              minHeight: fieldHeight,
              maxHeight: fieldHeight,
            ),
          ),
          label: Text(label),
          trailingIcon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: enable ? colors.onSurfaceVariant : colors.outline,
            size: 21.r,
          ),
          menuHeight: (MediaQuery.sizeOf(context).height * 0.42)
              .clamp(220.h, 420.h)
              .toDouble(),
          menuStyle: MenuStyle(
            backgroundColor: WidgetStatePropertyAll(colors.surfaceContainerLow),
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            visualDensity: VisualDensity.compact,
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
            ),
            elevation: const WidgetStatePropertyAll(8),
          ),
          textStyle: TextStyles.font14Regular(
            context: context,
          ).copyWith(color: colors.onSurface),
          enableSearch: false,
          dropdownMenuEntries: [
            ...dropdownList.map(
              (item) => DropdownMenuEntry<String>(
                value: item.toString(),
                label: item.toString(),
                labelWidget: Text(
                  item.toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.font14Regular(
                    context: context,
                  ).copyWith(color: colors.onSurface),
                ),
              ),
            ),
            if (hasOtherString)
              DropdownMenuEntry<String>(
                value: '',
                label: 'Other',
                labelWidget: Text(
                  'Other',
                  style: TextStyles.font14Regular(
                    context: context,
                  ).copyWith(color: colors.onSurface),
                ),
              ),
          ],
          onSelected: (value) {
            if (value != null) onSelectedFunction(value);
          },
        );
      },
    );
  }
}
