import 'dart:ui' as ui;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class GlassButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;
  final Color? buttonColor;

  const GlassButton({
    super.key,
    required this.onTap,
    required this.child,
    this.buttonColor,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final BorderRadius borderRadius = BorderRadius.circular(14.r);
    final Color backgroundColor = buttonColor == null
        ? colors.surfaceContainerLow.withValues(alpha: 0.78)
        : buttonColor!.withValues(alpha: 0.22);

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: borderRadius,
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.7),
                width: 1,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: borderRadius,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                child: DefaultTextStyle.merge(
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: colors.onSurface),
                  child: IconTheme.merge(
                    data: IconThemeData(color: colors.onSurface),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
