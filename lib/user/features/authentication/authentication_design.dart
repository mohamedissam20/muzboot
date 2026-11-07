import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';

class AuthenticationBackdrop extends StatelessWidget {
  final Widget child;

  const AuthenticationBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -132.r,
            right: -112.r,
            child: IgnorePointer(
              child: Container(
                width: 300.r,
                height: 300.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // gradient: RadialGradient(
                  //   colors: [
                  //     colors.primary.withValues(alpha: 0.16),
                  //     colors.primary.withValues(alpha: 0),
                  //   ],
                  // ),
                ),
              ),
            ),
          ),
          Positioned(
            left: -146.r,
            bottom: -166.r,
            child: IgnorePointer(
              child: Container(
                width: 320.r,
                height: 320.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      colors.secondary.withValues(alpha: 0.10),
                      colors.secondary.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class AuthenticationMotionBadge extends StatelessWidget {
  final String lottieName;

  const AuthenticationMotionBadge({super.key, required this.lottieName});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        width: 126.r,
        height: 126.r,
        padding: EdgeInsets.all(13.r),
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(38.r),
          border: Border.all(color: colors.primary.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.13),
              blurRadius: 28.r,
              offset: Offset(0, 12.r),
            ),
          ],
        ),
        child: Lottie.asset(
          'assets/lotties/$lottieName.json',
          fit: BoxFit.contain,
          repeat: true,
        ),
      ),
    );
  }
}

class AuthenticationPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AuthenticationPanel({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(22.r),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(26.r),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(
              alpha: Theme.of(context).brightness == Brightness.light
                  ? 0.07
                  : 0.22,
            ),
            blurRadius: 28.r,
            offset: Offset(0, 12.r),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AuthenticationIntro extends StatelessWidget {
  final String title;
  final String subtitle;
  final TextAlign textAlign;

  const AuthenticationIntro({
    super.key,
    required this.title,
    required this.subtitle,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          title,
          textAlign: textAlign,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(color: colors.onSurface),
        ),
        SizedBox(height: 7.h),
        Text(
          subtitle,
          textAlign: textAlign,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}
