import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/app_constants.dart';

class SharedButton extends StatelessWidget {
  final String text;
  final void Function()? func;
  final IconData? icon;
  final bool isLoading;
  final bool isSuccess;

  const SharedButton({
    super.key,
    required this.text,
    required this.func,
    this.icon,
    this.isLoading = false,
    this.isSuccess = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final minimumHeight = AppConstants.formFieldsAndButtonsHeight < 54.h
        ? 54.h
        : AppConstants.formFieldsAndButtonsHeight;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: func,
        style: ElevatedButton.styleFrom(
          backgroundColor: isSuccess
              ? colors.secondaryContainer
              : colors.primary,
          foregroundColor: isSuccess
              ? colors.onSecondaryContainer
              : colors.onPrimary,
          disabledBackgroundColor: isSuccess
              ? colors.secondaryContainer
              : isLoading
              ? colors.primary
              : colors.surfaceContainerHigh,
          disabledForegroundColor: isSuccess
              ? colors.onSecondaryContainer
              : isLoading
              ? colors.onPrimary
              : colors.onSurfaceVariant,
          minimumSize: Size.fromHeight(minimumHeight),
          padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 14.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading) ...[
              SizedBox.square(
                dimension: 19.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: colors.onPrimary,
                ),
              ),
              SizedBox(width: 8.w),
            ] else if (icon != null) ...[
              Icon(icon, size: 20.r),
              SizedBox(width: 8.w),
            ],
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isSuccess
                      ? colors.onSecondaryContainer
                      : func == null && !isLoading
                      ? colors.onSurfaceVariant
                      : colors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
