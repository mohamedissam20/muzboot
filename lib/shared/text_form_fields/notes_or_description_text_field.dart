import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/shared/Themes/color_manager.dart';
import 'package:shopping/shared/Themes/text_styles.dart';
import 'package:shopping/shared/text_form_fields/shared_field_components.dart';

class NotesOrDescriptionTextField extends StatelessWidget {

  final TextEditingController controller;
  final bool enable;
  final String label;

  const NotesOrDescriptionTextField({super.key,required this.controller,required this.enable,required this.label});

  @override
  Widget build(BuildContext navigationContext) {



    return TextField(
        textAlignVertical: TextAlignVertical.center,
        maxLines: 3,
        style: Theme.of(navigationContext).textTheme.bodyMedium!.copyWith(fontSize: 13.r),
        enabled: enable,
        cursorColor: Colors.green,
        keyboardType: TextInputType.text,
        onSubmitted: (value){
          FocusScope.of(navigationContext).unfocus();
        },
        onTapOutside:(_){
          FocusScope.of(navigationContext).unfocus();
        },
        onEditingComplete: (){
          FocusScope.of(navigationContext).unfocus();
        },
        controller: controller,
        autofocus: false,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          enabled: enable,
          fillColor: SharedFieldComponents.formFieldFillColor(isEnabled: enable, context: navigationContext),
          enabledBorder: OutlineInputBorder(
            borderRadius:BorderRadius.circular(10.r) ,
            borderSide: BorderSide(
                color: ColorManager.grey(context: navigationContext)
            ),
          ),
          focusedBorder: OutlineInputBorder(
              borderRadius:BorderRadius.circular(10.r) ,
              borderSide: BorderSide(
                  color: ColorManager.appMainColor(context: navigationContext),
              )
          ),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r)
          ),
          hintText: label,
          hintStyle: TextStyles.font14Regular(context: navigationContext).copyWith(color: ColorManager.themeReverseColor(context: navigationContext)),
          hintMaxLines: 3,
        )
    );
  }
}
