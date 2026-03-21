import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'fonts_weight_helper.dart';

class TextStyles {
  static Color _getColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light
      ? Colors.black
      : Colors.white;

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    required BuildContext context,
  }) {
    return TextStyle(
      fontSize: size.r,
      fontWeight: weight,
      color: _getColor(context),
    );
  }

  // ---------------- 10 px ----------------
  static TextStyle font10Regular({required BuildContext context}) =>
      _base(size: 10, weight: FontWeightHelper.regular, context: context);

  static TextStyle font10Medium({required BuildContext context}) =>
      _base(size: 10, weight: FontWeightHelper.medium, context: context);

  static TextStyle font10SemiBold({required BuildContext context}) =>
      _base(size: 10, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font10Bold({required BuildContext context}) =>
      _base(size: 10, weight: FontWeightHelper.bold, context: context);

  static TextStyle font10Thin({required BuildContext context}) =>
      _base(size: 10, weight: FontWeightHelper.thin, context: context);

  static TextStyle font10ExtraLight({required BuildContext context}) =>
      _base(size: 10, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font10Lite({required BuildContext context}) =>
      _base(size: 10, weight: FontWeightHelper.light, context: context);

  static TextStyle font10ExtraBold({required BuildContext context}) =>
      _base(size: 10, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font10ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 10,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 11 px ----------------
  static TextStyle font11Regular({required BuildContext context}) =>
      _base(size: 11, weight: FontWeightHelper.regular, context: context);

  static TextStyle font11Medium({required BuildContext context}) =>
      _base(size: 11, weight: FontWeightHelper.medium, context: context);

  static TextStyle font11SemiBold({required BuildContext context}) =>
      _base(size: 11, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font11Bold({required BuildContext context}) =>
      _base(size: 11, weight: FontWeightHelper.bold, context: context);

  static TextStyle font11Thin({required BuildContext context}) =>
      _base(size: 11, weight: FontWeightHelper.thin, context: context);

  static TextStyle font11ExtraLight({required BuildContext context}) =>
      _base(size: 11, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font11Lite({required BuildContext context}) =>
      _base(size: 11, weight: FontWeightHelper.light, context: context);

  static TextStyle font11ExtraBold({required BuildContext context}) =>
      _base(size: 11, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font11ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 11,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 12 px ----------------
  static TextStyle font12Regular({required BuildContext context}) =>
      _base(size: 12, weight: FontWeightHelper.regular, context: context);

  static TextStyle font12Medium({required BuildContext context}) =>
      _base(size: 12, weight: FontWeightHelper.medium, context: context);

  static TextStyle font12SemiBold({required BuildContext context}) =>
      _base(size: 12, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font12Bold({required BuildContext context}) =>
      _base(size: 12, weight: FontWeightHelper.bold, context: context);

  static TextStyle font12Thin({required BuildContext context}) =>
      _base(size: 12, weight: FontWeightHelper.thin, context: context);

  static TextStyle font12ExtraLight({required BuildContext context}) =>
      _base(size: 12, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font12Lite({required BuildContext context}) =>
      _base(size: 12, weight: FontWeightHelper.light, context: context);

  static TextStyle font12ExtraBold({required BuildContext context}) =>
      _base(size: 12, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font12ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 12,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 13 px ----------------
  static TextStyle font13Regular({required BuildContext context}) =>
      _base(size: 13, weight: FontWeightHelper.regular, context: context);

  static TextStyle font13Medium({required BuildContext context}) =>
      _base(size: 13, weight: FontWeightHelper.medium, context: context);

  static TextStyle font13SemiBold({required BuildContext context}) =>
      _base(size: 13, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font13Bold({required BuildContext context}) =>
      _base(size: 13, weight: FontWeightHelper.bold, context: context);

  static TextStyle font13Thin({required BuildContext context}) =>
      _base(size: 13, weight: FontWeightHelper.thin, context: context);

  static TextStyle font13ExtraLight({required BuildContext context}) =>
      _base(size: 13, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font13Lite({required BuildContext context}) =>
      _base(size: 13, weight: FontWeightHelper.light, context: context);

  static TextStyle font13ExtraBold({required BuildContext context}) =>
      _base(size: 13, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font13ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 13,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 14 px ----------------
  static TextStyle font14Regular({required BuildContext context}) =>
      _base(size: 14, weight: FontWeightHelper.regular, context: context);

  static TextStyle font14Medium({required BuildContext context}) =>
      _base(size: 14, weight: FontWeightHelper.medium, context: context);

  static TextStyle font14SemiBold({required BuildContext context}) =>
      _base(size: 14, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font14Bold({required BuildContext context}) =>
      _base(size: 14, weight: FontWeightHelper.bold, context: context);

  static TextStyle font14Thin({required BuildContext context}) =>
      _base(size: 14, weight: FontWeightHelper.thin, context: context);

  static TextStyle font14ExtraLight({required BuildContext context}) =>
      _base(size: 14, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font14Lite({required BuildContext context}) =>
      _base(size: 14, weight: FontWeightHelper.light, context: context);

  static TextStyle font14ExtraBold({required BuildContext context}) =>
      _base(size: 14, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font14ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 14,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 15 px ----------------
  static TextStyle font15Regular({required BuildContext context}) =>
      _base(size: 15, weight: FontWeightHelper.regular, context: context);

  static TextStyle font15Medium({required BuildContext context}) =>
      _base(size: 15, weight: FontWeightHelper.medium, context: context);

  static TextStyle font15SemiBold({required BuildContext context}) =>
      _base(size: 15, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font15Bold({required BuildContext context}) =>
      _base(size: 15, weight: FontWeightHelper.bold, context: context);

  static TextStyle font15Thin({required BuildContext context}) =>
      _base(size: 15, weight: FontWeightHelper.thin, context: context);

  static TextStyle font15ExtraLight({required BuildContext context}) =>
      _base(size: 15, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font15Lite({required BuildContext context}) =>
      _base(size: 15, weight: FontWeightHelper.light, context: context);

  static TextStyle font15ExtraBold({required BuildContext context}) =>
      _base(size: 15, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font15ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 15,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 16 px ----------------
  static TextStyle font16Regular({required BuildContext context}) =>
      _base(size: 16, weight: FontWeightHelper.regular, context: context);

  static TextStyle font16Medium({required BuildContext context}) =>
      _base(size: 16, weight: FontWeightHelper.medium, context: context);

  static TextStyle font16SemiBold({required BuildContext context}) =>
      _base(size: 16, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font16Bold({required BuildContext context}) =>
      _base(size: 16, weight: FontWeightHelper.bold, context: context);

  static TextStyle font16Thin({required BuildContext context}) =>
      _base(size: 16, weight: FontWeightHelper.thin, context: context);

  static TextStyle font16ExtraLight({required BuildContext context}) =>
      _base(size: 16, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font16Lite({required BuildContext context}) =>
      _base(size: 16, weight: FontWeightHelper.light, context: context);

  static TextStyle font16ExtraBold({required BuildContext context}) =>
      _base(size: 16, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font16ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 16,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 17 px ----------------
  static TextStyle font17Regular({required BuildContext context}) =>
      _base(size: 17, weight: FontWeightHelper.regular, context: context);

  static TextStyle font17Medium({required BuildContext context}) =>
      _base(size: 17, weight: FontWeightHelper.medium, context: context);

  static TextStyle font17SemiBold({required BuildContext context}) =>
      _base(size: 17, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font17Bold({required BuildContext context}) =>
      _base(size: 17, weight: FontWeightHelper.bold, context: context);

  static TextStyle font17Thin({required BuildContext context}) =>
      _base(size: 17, weight: FontWeightHelper.thin, context: context);

  static TextStyle font17ExtraLight({required BuildContext context}) =>
      _base(size: 17, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font17Lite({required BuildContext context}) =>
      _base(size: 17, weight: FontWeightHelper.light, context: context);

  static TextStyle font17ExtraBold({required BuildContext context}) =>
      _base(size: 17, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font17ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 17,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 18 px ----------------
  static TextStyle font18Regular({required BuildContext context}) =>
      _base(size: 18, weight: FontWeightHelper.regular, context: context);

  static TextStyle font18Medium({required BuildContext context}) =>
      _base(size: 18, weight: FontWeightHelper.medium, context: context);

  static TextStyle font18SemiBold({required BuildContext context}) =>
      _base(size: 18, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font18Bold({required BuildContext context}) =>
      _base(size: 18, weight: FontWeightHelper.bold, context: context);

  static TextStyle font18Thin({required BuildContext context}) =>
      _base(size: 18, weight: FontWeightHelper.thin, context: context);

  static TextStyle font18ExtraLight({required BuildContext context}) =>
      _base(size: 18, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font18Lite({required BuildContext context}) =>
      _base(size: 18, weight: FontWeightHelper.light, context: context);

  static TextStyle font18ExtraBold({required BuildContext context}) =>
      _base(size: 18, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font18ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 18,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 19 px ----------------
  static TextStyle font19Regular({required BuildContext context}) =>
      _base(size: 19, weight: FontWeightHelper.regular, context: context);

  static TextStyle font19Medium({required BuildContext context}) =>
      _base(size: 19, weight: FontWeightHelper.medium, context: context);

  static TextStyle font19SemiBold({required BuildContext context}) =>
      _base(size: 19, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font19Bold({required BuildContext context}) =>
      _base(size: 19, weight: FontWeightHelper.bold, context: context);

  static TextStyle font19Thin({required BuildContext context}) =>
      _base(size: 19, weight: FontWeightHelper.thin, context: context);

  static TextStyle font19ExtraLight({required BuildContext context}) =>
      _base(size: 19, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font19Lite({required BuildContext context}) =>
      _base(size: 19, weight: FontWeightHelper.light, context: context);

  static TextStyle font19ExtraBold({required BuildContext context}) =>
      _base(size: 19, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font19ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 19,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 20 px ----------------
  static TextStyle font20Regular({required BuildContext context}) =>
      _base(size: 20, weight: FontWeightHelper.regular, context: context);

  static TextStyle font20Medium({required BuildContext context}) =>
      _base(size: 20, weight: FontWeightHelper.medium, context: context);

  static TextStyle font20SemiBold({required BuildContext context}) =>
      _base(size: 20, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font20Bold({required BuildContext context}) =>
      _base(size: 20, weight: FontWeightHelper.bold, context: context);

  static TextStyle font20Thin({required BuildContext context}) =>
      _base(size: 20, weight: FontWeightHelper.thin, context: context);

  static TextStyle font20ExtraLight({required BuildContext context}) =>
      _base(size: 20, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font20Lite({required BuildContext context}) =>
      _base(size: 20, weight: FontWeightHelper.light, context: context);

  static TextStyle font20ExtraBold({required BuildContext context}) =>
      _base(size: 20, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font20ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 20,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 21 px ----------------
  static TextStyle font21Regular({required BuildContext context}) =>
      _base(size: 21, weight: FontWeightHelper.regular, context: context);

  static TextStyle font21Medium({required BuildContext context}) =>
      _base(size: 21, weight: FontWeightHelper.medium, context: context);

  static TextStyle font21SemiBold({required BuildContext context}) =>
      _base(size: 21, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font21Bold({required BuildContext context}) =>
      _base(size: 21, weight: FontWeightHelper.bold, context: context);

  static TextStyle font21Thin({required BuildContext context}) =>
      _base(size: 21, weight: FontWeightHelper.thin, context: context);

  static TextStyle font21ExtraLight({required BuildContext context}) =>
      _base(size: 21, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font21Lite({required BuildContext context}) =>
      _base(size: 21, weight: FontWeightHelper.light, context: context);

  static TextStyle font21ExtraBold({required BuildContext context}) =>
      _base(size: 21, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font21ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 21,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 22 px ----------------
  static TextStyle font22Regular({required BuildContext context}) =>
      _base(size: 22, weight: FontWeightHelper.regular, context: context);

  static TextStyle font22Medium({required BuildContext context}) =>
      _base(size: 22, weight: FontWeightHelper.medium, context: context);

  static TextStyle font22SemiBold({required BuildContext context}) =>
      _base(size: 22, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font22Bold({required BuildContext context}) =>
      _base(size: 22, weight: FontWeightHelper.bold, context: context);

  static TextStyle font22Thin({required BuildContext context}) =>
      _base(size: 22, weight: FontWeightHelper.thin, context: context);

  static TextStyle font22ExtraLight({required BuildContext context}) =>
      _base(size: 22, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font22Lite({required BuildContext context}) =>
      _base(size: 22, weight: FontWeightHelper.light, context: context);

  static TextStyle font22ExtraBold({required BuildContext context}) =>
      _base(size: 22, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font22ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 22,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 23 px ----------------
  static TextStyle font23Regular({required BuildContext context}) =>
      _base(size: 23, weight: FontWeightHelper.regular, context: context);

  static TextStyle font23Medium({required BuildContext context}) =>
      _base(size: 23, weight: FontWeightHelper.medium, context: context);

  static TextStyle font23SemiBold({required BuildContext context}) =>
      _base(size: 23, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font23Bold({required BuildContext context}) =>
      _base(size: 23, weight: FontWeightHelper.bold, context: context);

  static TextStyle font23Thin({required BuildContext context}) =>
      _base(size: 23, weight: FontWeightHelper.thin, context: context);

  static TextStyle font23ExtraLight({required BuildContext context}) =>
      _base(size: 23, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font23Lite({required BuildContext context}) =>
      _base(size: 23, weight: FontWeightHelper.light, context: context);

  static TextStyle font23ExtraBold({required BuildContext context}) =>
      _base(size: 23, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font23ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 23,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 24 px ----------------
  static TextStyle font24Regular({required BuildContext context}) =>
      _base(size: 24, weight: FontWeightHelper.regular, context: context);

  static TextStyle font24Medium({required BuildContext context}) =>
      _base(size: 24, weight: FontWeightHelper.medium, context: context);

  static TextStyle font24SemiBold({required BuildContext context}) =>
      _base(size: 24, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font24Bold({required BuildContext context}) =>
      _base(size: 24, weight: FontWeightHelper.bold, context: context);

  static TextStyle font24Thin({required BuildContext context}) =>
      _base(size: 24, weight: FontWeightHelper.thin, context: context);

  static TextStyle font24ExtraLight({required BuildContext context}) =>
      _base(size: 24, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font24Lite({required BuildContext context}) =>
      _base(size: 24, weight: FontWeightHelper.light, context: context);

  static TextStyle font24ExtraBold({required BuildContext context}) =>
      _base(size: 24, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font24ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 24,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 25 px ----------------
  static TextStyle font25Regular({required BuildContext context}) =>
      _base(size: 25, weight: FontWeightHelper.regular, context: context);

  static TextStyle font25Medium({required BuildContext context}) =>
      _base(size: 25, weight: FontWeightHelper.medium, context: context);

  static TextStyle font25SemiBold({required BuildContext context}) =>
      _base(size: 25, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font25Bold({required BuildContext context}) =>
      _base(size: 25, weight: FontWeightHelper.bold, context: context);

  static TextStyle font25Thin({required BuildContext context}) =>
      _base(size: 25, weight: FontWeightHelper.thin, context: context);

  static TextStyle font25ExtraLight({required BuildContext context}) =>
      _base(size: 25, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font25Lite({required BuildContext context}) =>
      _base(size: 25, weight: FontWeightHelper.light, context: context);

  static TextStyle font25ExtraBold({required BuildContext context}) =>
      _base(size: 25, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font25ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 25,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 26 px ----------------
  static TextStyle font26Regular({required BuildContext context}) =>
      _base(size: 26, weight: FontWeightHelper.regular, context: context);

  static TextStyle font26Medium({required BuildContext context}) =>
      _base(size: 26, weight: FontWeightHelper.medium, context: context);

  static TextStyle font26SemiBold({required BuildContext context}) =>
      _base(size: 26, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font26Bold({required BuildContext context}) =>
      _base(size: 26, weight: FontWeightHelper.bold, context: context);

  static TextStyle font26Thin({required BuildContext context}) =>
      _base(size: 26, weight: FontWeightHelper.thin, context: context);

  static TextStyle font26ExtraLight({required BuildContext context}) =>
      _base(size: 26, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font26Lite({required BuildContext context}) =>
      _base(size: 26, weight: FontWeightHelper.light, context: context);

  static TextStyle font26ExtraBold({required BuildContext context}) =>
      _base(size: 26, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font26ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 26,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 27 px ----------------
  static TextStyle font27Regular({required BuildContext context}) =>
      _base(size: 27, weight: FontWeightHelper.regular, context: context);

  static TextStyle font27Medium({required BuildContext context}) =>
      _base(size: 27, weight: FontWeightHelper.medium, context: context);

  static TextStyle font27SemiBold({required BuildContext context}) =>
      _base(size: 27, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font27Bold({required BuildContext context}) =>
      _base(size: 27, weight: FontWeightHelper.bold, context: context);

  static TextStyle font27Thin({required BuildContext context}) =>
      _base(size: 27, weight: FontWeightHelper.thin, context: context);

  static TextStyle font27ExtraLight({required BuildContext context}) =>
      _base(size: 27, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font27Lite({required BuildContext context}) =>
      _base(size: 27, weight: FontWeightHelper.light, context: context);

  static TextStyle font27ExtraBold({required BuildContext context}) =>
      _base(size: 27, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font27ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 27,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 28 px ----------------
  static TextStyle font28Regular({required BuildContext context}) =>
      _base(size: 28, weight: FontWeightHelper.regular, context: context);

  static TextStyle font28Medium({required BuildContext context}) =>
      _base(size: 28, weight: FontWeightHelper.medium, context: context);

  static TextStyle font28SemiBold({required BuildContext context}) =>
      _base(size: 28, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font28Bold({required BuildContext context}) =>
      _base(size: 28, weight: FontWeightHelper.bold, context: context);

  static TextStyle font28Thin({required BuildContext context}) =>
      _base(size: 28, weight: FontWeightHelper.thin, context: context);

  static TextStyle font28ExtraLight({required BuildContext context}) =>
      _base(size: 28, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font28Lite({required BuildContext context}) =>
      _base(size: 28, weight: FontWeightHelper.light, context: context);

  static TextStyle font28ExtraBold({required BuildContext context}) =>
      _base(size: 28, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font28ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 28,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 29 px ----------------
  static TextStyle font29Regular({required BuildContext context}) =>
      _base(size: 29, weight: FontWeightHelper.regular, context: context);

  static TextStyle font29Medium({required BuildContext context}) =>
      _base(size: 29, weight: FontWeightHelper.medium, context: context);

  static TextStyle font29SemiBold({required BuildContext context}) =>
      _base(size: 29, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font29Bold({required BuildContext context}) =>
      _base(size: 29, weight: FontWeightHelper.bold, context: context);

  static TextStyle font29Thin({required BuildContext context}) =>
      _base(size: 29, weight: FontWeightHelper.thin, context: context);

  static TextStyle font29ExtraLight({required BuildContext context}) =>
      _base(size: 29, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font29Lite({required BuildContext context}) =>
      _base(size: 29, weight: FontWeightHelper.light, context: context);

  static TextStyle font29ExtraBold({required BuildContext context}) =>
      _base(size: 29, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font29ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 29,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 30 px ----------------
  static TextStyle font30Regular({required BuildContext context}) =>
      _base(size: 30, weight: FontWeightHelper.regular, context: context);

  static TextStyle font30Medium({required BuildContext context}) =>
      _base(size: 30, weight: FontWeightHelper.medium, context: context);

  static TextStyle font30SemiBold({required BuildContext context}) =>
      _base(size: 30, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font30Bold({required BuildContext context}) =>
      _base(size: 30, weight: FontWeightHelper.bold, context: context);

  static TextStyle font30Thin({required BuildContext context}) =>
      _base(size: 30, weight: FontWeightHelper.thin, context: context);

  static TextStyle font30ExtraLight({required BuildContext context}) =>
      _base(size: 30, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font30Lite({required BuildContext context}) =>
      _base(size: 30, weight: FontWeightHelper.light, context: context);

  static TextStyle font30ExtraBold({required BuildContext context}) =>
      _base(size: 30, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font30ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 30,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 31 px ----------------
  static TextStyle font31Regular({required BuildContext context}) =>
      _base(size: 31, weight: FontWeightHelper.regular, context: context);

  static TextStyle font31Medium({required BuildContext context}) =>
      _base(size: 31, weight: FontWeightHelper.medium, context: context);

  static TextStyle font31SemiBold({required BuildContext context}) =>
      _base(size: 31, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font31Bold({required BuildContext context}) =>
      _base(size: 31, weight: FontWeightHelper.bold, context: context);

  static TextStyle font31Thin({required BuildContext context}) =>
      _base(size: 31, weight: FontWeightHelper.thin, context: context);

  static TextStyle font31ExtraLight({required BuildContext context}) =>
      _base(size: 31, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font31Lite({required BuildContext context}) =>
      _base(size: 31, weight: FontWeightHelper.light, context: context);

  static TextStyle font31ExtraBold({required BuildContext context}) =>
      _base(size: 31, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font31ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 31,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 32 px ----------------
  static TextStyle font32Regular({required BuildContext context}) =>
      _base(size: 32, weight: FontWeightHelper.regular, context: context);

  static TextStyle font32Medium({required BuildContext context}) =>
      _base(size: 32, weight: FontWeightHelper.medium, context: context);

  static TextStyle font32SemiBold({required BuildContext context}) =>
      _base(size: 32, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font32Bold({required BuildContext context}) =>
      _base(size: 32, weight: FontWeightHelper.bold, context: context);

  static TextStyle font32Thin({required BuildContext context}) =>
      _base(size: 32, weight: FontWeightHelper.thin, context: context);

  static TextStyle font32ExtraLight({required BuildContext context}) =>
      _base(size: 32, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font32Lite({required BuildContext context}) =>
      _base(size: 32, weight: FontWeightHelper.light, context: context);

  static TextStyle font32ExtraBold({required BuildContext context}) =>
      _base(size: 32, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font32ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 32,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 33 px ----------------
  static TextStyle font33Regular({required BuildContext context}) =>
      _base(size: 33, weight: FontWeightHelper.regular, context: context);

  static TextStyle font33Medium({required BuildContext context}) =>
      _base(size: 33, weight: FontWeightHelper.medium, context: context);

  static TextStyle font33SemiBold({required BuildContext context}) =>
      _base(size: 33, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font33Bold({required BuildContext context}) =>
      _base(size: 33, weight: FontWeightHelper.bold, context: context);

  static TextStyle font33Thin({required BuildContext context}) =>
      _base(size: 33, weight: FontWeightHelper.thin, context: context);

  static TextStyle font33ExtraLight({required BuildContext context}) =>
      _base(size: 33, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font33Lite({required BuildContext context}) =>
      _base(size: 33, weight: FontWeightHelper.light, context: context);

  static TextStyle font33ExtraBold({required BuildContext context}) =>
      _base(size: 33, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font33ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 33,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 34 px ----------------
  static TextStyle font34Regular({required BuildContext context}) =>
      _base(size: 34, weight: FontWeightHelper.regular, context: context);

  static TextStyle font34Medium({required BuildContext context}) =>
      _base(size: 34, weight: FontWeightHelper.medium, context: context);

  static TextStyle font34SemiBold({required BuildContext context}) =>
      _base(size: 34, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font34Bold({required BuildContext context}) =>
      _base(size: 34, weight: FontWeightHelper.bold, context: context);

  static TextStyle font34Thin({required BuildContext context}) =>
      _base(size: 34, weight: FontWeightHelper.thin, context: context);

  static TextStyle font34ExtraLight({required BuildContext context}) =>
      _base(size: 34, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font34Lite({required BuildContext context}) =>
      _base(size: 34, weight: FontWeightHelper.light, context: context);

  static TextStyle font34ExtraBold({required BuildContext context}) =>
      _base(size: 34, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font34ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 34,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 35 px ----------------
  static TextStyle font35Regular({required BuildContext context}) =>
      _base(size: 35, weight: FontWeightHelper.regular, context: context);

  static TextStyle font35Medium({required BuildContext context}) =>
      _base(size: 35, weight: FontWeightHelper.medium, context: context);

  static TextStyle font35SemiBold({required BuildContext context}) =>
      _base(size: 35, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font35Bold({required BuildContext context}) =>
      _base(size: 35, weight: FontWeightHelper.bold, context: context);

  static TextStyle font35Thin({required BuildContext context}) =>
      _base(size: 35, weight: FontWeightHelper.thin, context: context);

  static TextStyle font35ExtraLight({required BuildContext context}) =>
      _base(size: 35, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font35Lite({required BuildContext context}) =>
      _base(size: 35, weight: FontWeightHelper.light, context: context);

  static TextStyle font35ExtraBold({required BuildContext context}) =>
      _base(size: 35, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font35ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 35,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 36 px ----------------
  static TextStyle font36Regular({required BuildContext context}) =>
      _base(size: 36, weight: FontWeightHelper.regular, context: context);

  static TextStyle font36Medium({required BuildContext context}) =>
      _base(size: 36, weight: FontWeightHelper.medium, context: context);

  static TextStyle font36SemiBold({required BuildContext context}) =>
      _base(size: 36, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font36Bold({required BuildContext context}) =>
      _base(size: 36, weight: FontWeightHelper.bold, context: context);

  static TextStyle font36Thin({required BuildContext context}) =>
      _base(size: 36, weight: FontWeightHelper.thin, context: context);

  static TextStyle font36ExtraLight({required BuildContext context}) =>
      _base(size: 36, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font36Lite({required BuildContext context}) =>
      _base(size: 36, weight: FontWeightHelper.light, context: context);

  static TextStyle font36ExtraBold({required BuildContext context}) =>
      _base(size: 36, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font36ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 36,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 37 px ----------------
  static TextStyle font37Regular({required BuildContext context}) =>
      _base(size: 37, weight: FontWeightHelper.regular, context: context);

  static TextStyle font37Medium({required BuildContext context}) =>
      _base(size: 37, weight: FontWeightHelper.medium, context: context);

  static TextStyle font37SemiBold({required BuildContext context}) =>
      _base(size: 37, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font37Bold({required BuildContext context}) =>
      _base(size: 37, weight: FontWeightHelper.bold, context: context);

  static TextStyle font37Thin({required BuildContext context}) =>
      _base(size: 37, weight: FontWeightHelper.thin, context: context);

  static TextStyle font37ExtraLight({required BuildContext context}) =>
      _base(size: 37, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font37Lite({required BuildContext context}) =>
      _base(size: 37, weight: FontWeightHelper.light, context: context);

  static TextStyle font37ExtraBold({required BuildContext context}) =>
      _base(size: 37, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font37ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 37,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 38 px ----------------
  static TextStyle font38Regular({required BuildContext context}) =>
      _base(size: 38, weight: FontWeightHelper.regular, context: context);

  static TextStyle font38Medium({required BuildContext context}) =>
      _base(size: 38, weight: FontWeightHelper.medium, context: context);

  static TextStyle font38SemiBold({required BuildContext context}) =>
      _base(size: 38, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font38Bold({required BuildContext context}) =>
      _base(size: 38, weight: FontWeightHelper.bold, context: context);

  static TextStyle font38Thin({required BuildContext context}) =>
      _base(size: 38, weight: FontWeightHelper.thin, context: context);

  static TextStyle font38ExtraLight({required BuildContext context}) =>
      _base(size: 38, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font38Lite({required BuildContext context}) =>
      _base(size: 38, weight: FontWeightHelper.light, context: context);

  static TextStyle font38ExtraBold({required BuildContext context}) =>
      _base(size: 38, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font38ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 38,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 39 px ----------------
  static TextStyle font39Regular({required BuildContext context}) =>
      _base(size: 39, weight: FontWeightHelper.regular, context: context);

  static TextStyle font39Medium({required BuildContext context}) =>
      _base(size: 39, weight: FontWeightHelper.medium, context: context);

  static TextStyle font39SemiBold({required BuildContext context}) =>
      _base(size: 39, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font39Bold({required BuildContext context}) =>
      _base(size: 39, weight: FontWeightHelper.bold, context: context);

  static TextStyle font39Thin({required BuildContext context}) =>
      _base(size: 39, weight: FontWeightHelper.thin, context: context);

  static TextStyle font39ExtraLight({required BuildContext context}) =>
      _base(size: 39, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font39Lite({required BuildContext context}) =>
      _base(size: 39, weight: FontWeightHelper.light, context: context);

  static TextStyle font39ExtraBold({required BuildContext context}) =>
      _base(size: 39, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font39ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 39,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );

  // ---------------- 40 px ----------------
  static TextStyle font40Regular({required BuildContext context}) =>
      _base(size: 40, weight: FontWeightHelper.regular, context: context);

  static TextStyle font40Medium({required BuildContext context}) =>
      _base(size: 40, weight: FontWeightHelper.medium, context: context);

  static TextStyle font40SemiBold({required BuildContext context}) =>
      _base(size: 40, weight: FontWeightHelper.semiBold, context: context);

  static TextStyle font40Bold({required BuildContext context}) =>
      _base(size: 40, weight: FontWeightHelper.bold, context: context);

  static TextStyle font40Thin({required BuildContext context}) =>
      _base(size: 40, weight: FontWeightHelper.thin, context: context);

  static TextStyle font40ExtraLight({required BuildContext context}) =>
      _base(size: 40, weight: FontWeightHelper.extraLight, context: context);

  static TextStyle font40Lite({required BuildContext context}) =>
      _base(size: 40, weight: FontWeightHelper.light, context: context);

  static TextStyle font40ExtraBold({required BuildContext context}) =>
      _base(size: 40, weight: FontWeightHelper.extraBold, context: context);

  static TextStyle font40ExtraExtraBold({required BuildContext context}) =>
      _base(
        size: 40,
        weight: FontWeightHelper.extraExtraBold,
        context: context,
      );
}
