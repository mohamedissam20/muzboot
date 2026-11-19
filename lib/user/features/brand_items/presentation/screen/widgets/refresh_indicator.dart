import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

MaterialIndicatorBuilder? refreshIndicatorBuilder() {
  return (BuildContext context, IndicatorController controller) {
    final value = controller.value.clamp(0.0, 1.0);

    return Transform.translate(
      offset: Offset(0, 10 * (1 - value)), // يدخل من تحت لفوق
      child: Transform.scale(
        scale: 0.6 + (value * 0.6), // zoom smooth
        child: Container(
          width: 52.w,
          height: 52.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFF3D71),
                Color(0xFFFF8A50),
                Color(0xFFFFD54F),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            // boxShadow: [
            //   BoxShadow(
            //     color: const Color(0xFFFF3D71).withValues(alpha: 0.35),
            //     blurRadius: 25,
            //     spreadRadius: 2,
            //   ),
            // ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Glow ring
              Transform.scale(
                scale: 1.2,
                child: CircularProgressIndicator(
                  value: controller.state.isLoading ? null : value,
                  strokeWidth: 2.5,
                  color: Colors.white.withValues(alpha: 0.7),
                  backgroundColor: Colors.transparent,
                ),
              ),

              // Inner loader
              AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: controller.state.isLoading ? 1 : 0.9,
                child: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  };
}