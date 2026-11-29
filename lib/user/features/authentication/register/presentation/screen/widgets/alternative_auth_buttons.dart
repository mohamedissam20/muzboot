import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class AlternativeAuthButtons extends StatelessWidget {
  final String actionLabel;
  final VoidCallback? onPhonePressed;
  final VoidCallback? onApplePressed;
  final VoidCallback? onGooglePressed;

  const AlternativeAuthButtons({
    super.key,
    required this.actionLabel,
    this.onPhonePressed,
    this.onApplePressed,
    this.onGooglePressed,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: colors.outlineVariant)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Text(
                'OR $actionLabel WITH',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                ),
              ),
            ),
            Expanded(child: Divider(color: colors.outlineVariant)),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: AlternativeAuthButton(
                actionLabel: actionLabel,
                label: 'Phone',
                mark: Icon(Icons.phone_iphone_rounded, size: 23.r),
                brandColor: colors.primary,
                onPressed: onPhonePressed,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: AlternativeAuthButton(
                actionLabel: actionLabel,
                label: 'Apple',
                mark: Icon(Icons.apple, size: 23.r),
                brandColor: colors.onSurface,
                onPressed: onApplePressed,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: AlternativeAuthButton(
                actionLabel: actionLabel,
                label: 'Google',
                mark: const GoogleBrandMark(),
                brandColor: const Color(0xFF4285F4),
                onPressed: onGooglePressed,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class AlternativeAuthButton extends StatelessWidget {
  final String actionLabel;
  final String label;
  final Widget mark;
  final Color brandColor;
  final VoidCallback? onPressed;

  const AlternativeAuthButton({
    super.key,
    required this.actionLabel,
    required this.label,
    required this.mark,
    required this.brandColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Tooltip(
      message: '$actionLabel with $label',
      child: SizedBox(
        height: 68.h,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: brandColor,
            disabledForegroundColor: brandColor,
            side: BorderSide(color: colors.outlineVariant),
            padding: EdgeInsets.symmetric(vertical: 7.h, horizontal: 2.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.r),
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              mark,
              SizedBox(height: 4.h),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GoogleBrandMark extends StatelessWidget {
  const GoogleBrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (Rect bounds) => const SweepGradient(
        colors: [
          Color(0xFF4285F4),
          Color(0xFF34A853),
          Color(0xFFFBBC05),
          Color(0xFFEA4335),
          Color(0xFF4285F4),
        ],
      ).createShader(bounds),
      child: Text(
        'G',
        style: TextStyle(
          color: Colors.white,
          fontSize: 24.r,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
