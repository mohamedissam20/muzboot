import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../Themes/color_manager.dart';

class SharedFieldComponents{

  static TextAlignVertical textAlignVertical = TextAlignVertical.center;

  static double cursorHeight = 15.r;

  static InputBorder enableBorder({required BuildContext context,required bool isValidField}){
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(color: isValidField ? ColorManager.themeReverseColor(context: context) : ColorManager.error(context: context),),
    );
  }

  static InputBorder focusedBorder({required BuildContext context,required bool isValidField}){
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(color: isValidField ? ColorManager.appMainColor(context: context) : ColorManager.error(context: context),),
    );
  }

  static InputBorder border(){
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
    );
  }

  static InputBorder disabledBorder({required BuildContext context}){
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(
        color: ColorManager.themeReverseColor(context: context),
      ),
    );
  }

  static Color formFieldFillColor({required bool isEnabled,required BuildContext context}){
    return isEnabled ? ColorManager.appMainColorReverse(context: context) : ColorManager.grey(context: context);
  }
}