import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/utils/color_manager.dart';
import '../../../shared/utils/text_styles.dart';
import '../../../shared/app_constants.dart';

class SharedButton extends StatelessWidget {
  final String text;
  final void Function()? func;

  const SharedButton({super.key, required this.text, required this.func});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: func,
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.appMainColor(context: context),
              disabledBackgroundColor: ColorManager.grey(context: context),
              minimumSize: Size.fromHeight(
                AppConstants.formFieldsAndButtonsHeight,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              elevation: 3,
            ),
            child: Text(
              text,
              style: TextStyles.font14Bold(context: context).copyWith(
                color: func == null
                    ? Colors.black
                    : ColorManager.themeSameColor(context: context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
