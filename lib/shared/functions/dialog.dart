import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/shared/utils/color_manager.dart';
import 'package:shopping/shared/utils/text_styles.dart';

Future<void> dialog({
  required BuildContext context,
  required String title,
  required String content,
  required String cancelText,
  required String yesText,
  required VoidCallback onYes,
}) async {
  return showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext dialogBuilderContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      backgroundColor: ColorManager.themeSameColor(
        context: dialogBuilderContext,
      ),
      title: Text(
        title,
        style: TextStyles.font24Bold(context: dialogBuilderContext),
      ),
      content: Text(
        content,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: TextStyles.font20Regular(context: dialogBuilderContext),
      ),
      actions: [
        GestureDetector(
          onTap: () {
            Navigator.pop(dialogBuilderContext); // Close the dialog
          },
          child: Text(
            cancelText,
            style: TextStyles.font20Bold(
              context: dialogBuilderContext,
            ).copyWith(color: Colors.green),
          ),
        ),
        SizedBox(width: 5),
        GestureDetector(
          onTap: () {
            Navigator.pop(dialogBuilderContext);
            onYes();
          },
          child: Text(
            yesText,
            style: TextStyles.font20Bold(
              context: dialogBuilderContext,
            ).copyWith(color: Colors.green),
          ),
        ),
      ],
    ),
  );
}
