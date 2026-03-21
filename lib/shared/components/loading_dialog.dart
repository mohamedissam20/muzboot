import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/shared/Themes/color_manager.dart';
import 'package:shopping/shared/Themes/text_styles.dart';

class LoadingDialog extends StatelessWidget {
  final String title;
  final String message;

  const LoadingDialog({
    super.key,
    this.title = "Please Wait..",
    this.message = "few seconds left",
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding:  EdgeInsets.all(16.r),
        child: Row(
          children: [
            CircularProgressIndicator(color: ColorManager.appMainColor(context: context),),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyles.font16Bold(context: context),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    message,
                    style: TextStyles.font14Regular(context: context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
