import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class LabeledContainer extends StatelessWidget {
  final String title;
  final Widget child;

  const LabeledContainer({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final BorderRadius borderRadius = BorderRadius.circular(14.r);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(top: 10.h),
          padding: EdgeInsetsDirectional.fromSTEB(10.w, 14.h, 10.w, 10.h),
          decoration: BoxDecoration(
            border: Border.all(color: colors.outlineVariant),
            borderRadius: borderRadius,
          ),
          child: child,
        ),
        PositionedDirectional(
          start: 12.w,
          top: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(color: colors.surface),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: Text(
                title,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
