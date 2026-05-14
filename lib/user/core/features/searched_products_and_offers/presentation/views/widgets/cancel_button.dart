import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class CancelButton extends StatelessWidget {
  final void Function() onCancelPressed;
  const CancelButton({super.key, required this.onCancelPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8.0.r),
      child: GestureDetector(
        onTap: onCancelPressed,
        child: Text(
          'Cancel',
          style: TextStyles.font15Regular(context: context),
        ),
      ),
    );
  }
}
