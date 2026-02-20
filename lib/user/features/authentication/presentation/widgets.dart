import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';

import '../../../../shared/Themes/text_styles.dart';

class AuthenticationWidgets{

  static Widget logo({
    required String lottieName,
  }) {
    return Lottie.asset(
      'assets/lotties/$lottieName.json',
      fit: BoxFit.cover,
      alignment: Alignment.bottomCenter,
      width: 280.r,
      height: 280.r,
    );
  }

  static Widget title({
    required BuildContext context,
    required String text,
  }){
    return Row(
      children: [
        Text(
          text,
          style: TextStyles.font24Bold(context: context),
        ),
      ],
    );
  }

  static Widget body({
    required BuildContext context,
    required String text,
  }){
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                textAlign: TextAlign.start,
                text,
                style: TextStyles.font15Regular(context: context),
              )
            ],
          ),
        ),
      ],
    );
  }

}