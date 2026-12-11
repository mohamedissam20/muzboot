import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SharedButton extends StatelessWidget {
  final String text;
  final VoidCallback? func;
  final IconData? icon;
  final bool isLoading;
  final bool isSuccess;
  final String loadingLabel;

  const SharedButton({
    super.key,
    required this.text,
    required this.func,
    this.icon,
    this.isLoading = false,
    this.isSuccess = false,
    this.loadingLabel = 'Loading',
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool showSuccess = isSuccess && !isLoading;
    final IconData? displayedIcon = showSuccess
        ? Icons.check_circle_rounded
        : icon;
    final double minimumHeight = 54.h;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : func,
        style: ElevatedButton.styleFrom(
          backgroundColor: showSuccess
              ? colors.secondaryContainer
              : colors.primary,
          foregroundColor: showSuccess
              ? colors.onSecondaryContainer
              : colors.onPrimary,
          disabledBackgroundColor: showSuccess
              ? colors.secondaryContainer
              : isLoading
              ? colors.primary
              : colors.surfaceContainerHigh,
          disabledForegroundColor: showSuccess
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
                  semanticsLabel: loadingLabel,
                ),
              ),
              SizedBox(width: 8.w),
            ] else if (displayedIcon != null) ...[
              Icon(displayedIcon, size: 20.r),
              SizedBox(width: 8.w),
            ],
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: showSuccess
                      ? colors.onSecondaryContainer
                      : isLoading || func != null
                      ? colors.onPrimary
                      : colors.onSurfaceVariant,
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
