import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class OnBoardingPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const OnBoardingPage({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (BuildContext pageContext, BoxConstraints constraints) {
        final double illustrationSize = constraints.maxHeight < 420.h
            ? 164.r
            : 218.r;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: illustrationSize,
                  height: illustrationSize,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors.primaryContainer,
                        colors.secondaryContainer,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(
                      illustrationSize * 0.28,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.12),
                        blurRadius: 34.r,
                        offset: Offset(0, 14.r),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: illustrationSize * 0.52,
                      height: illustrationSize * 0.52,
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(illustrationSize),
                      ),
                      child: Icon(
                        icon,
                        size: illustrationSize * 0.28,
                        color: colors.primary,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 34.h),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(pageContext).textTheme.headlineSmall
                      ?.copyWith(color: colors.onSurface),
                ),
                SizedBox(height: 12.h),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 420.w),
                  child: Text(
                    description,
                    textAlign: TextAlign.center,
                    style: Theme.of(pageContext).textTheme.bodyLarge
                        ?.copyWith(color: colors.onSurfaceVariant, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
