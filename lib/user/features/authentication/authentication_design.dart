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
                  gradient: RadialGradient(
                    colors: [
                      colors.primary.withValues(alpha: 0.13),
                      colors.primary.withValues(alpha: 0),
                    ],
                  ),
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

/// Shared responsive content frame for authentication screens.
///
/// Keeping scrolling, safe-area handling, and form width in one place makes
/// registration, verification, and recovery screens behave consistently.
class AuthenticationPageContent extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;

  const AuthenticationPageContent({
    super.key,
    required this.child,
    this.padding,
    this.physics,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.onDrag,
  });

  @override
  Widget build(BuildContext context) {
    return AuthenticationBackdrop(
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: physics ?? const BouncingScrollPhysics(),
            keyboardDismissBehavior: keyboardDismissBehavior,
            padding:
                padding ??
                EdgeInsetsDirectional.fromSTEB(20.w, 14.h, 20.w, 28.h),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth > 540
                      ? 500
                      : constraints.maxWidth,
                ),
                child: child,
              ),
            ),
          ),
        ),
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
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 520),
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
          repeat: !reduceMotion,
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
