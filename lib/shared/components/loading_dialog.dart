import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';

class LoadingDialog extends StatelessWidget {
  const LoadingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Lottie.asset(
          'assets/lotties/loading.json',
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
          width: 280.r,
          height: 280.r,
        ),
      ),
    );
  }
}
