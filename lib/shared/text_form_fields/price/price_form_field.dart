import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/shared/utils/english_price.dart';

import '../../Themes/color_manager.dart';
import '../../Themes/text_styles.dart';
import '../../app_constants.dart';
import '../../utils/is_valid_price.dart';
import '../shake.dart';
import '../shared_field_components.dart';
import 'cubit/price_form_field_cubit.dart';
import 'cubit/price_form_field_states.dart';

class PriceFormField extends StatelessWidget {
  final PriceFormFieldCubit cubit;
  final bool isEnabled;

  const PriceFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child: BlocSelector<PriceFormFieldCubit, PriceFormFieldStates, bool>(
        selector: (PriceFormFieldStates state) => state.isValidField,
        builder: (BuildContext priceFormBuilderContext, bool isValidField) {
          return ShakeWidget(
            shake: cubit.shake,
            child: Form(
              key: cubit.formKey,
              child: TextFormField(
                controller: cubit.controller,
                focusNode: cubit.focusNode,
                textAlignVertical: SharedFieldComponents.textAlignVertical,
                style:
                    TextStyles.font14Regular(
                      context: priceFormBuilderContext,
                    ).copyWith(
                      color: isValidField
                          ? ColorManager.themeReverseColor(
                              context: priceFormBuilderContext,
                            )
                          : ColorManager.error(
                              context: priceFormBuilderContext,
                            ),
                    ),
                cursorColor: ColorManager.appMainColor(
                  context: priceFormBuilderContext,
                ),
                cursorHeight: SharedFieldComponents.cursorHeight,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: (String? value) {
                  if (value == null || value.isEmpty || value.trim().isEmpty) {
                    return "Price name can't be empty";
                  }
                  if (!isValidPrice(price: value)) {
                    return "Wrong price format";
                  }
                  return null;
                },
                onFieldSubmitted: (_) {
                  FocusScope.of(priceFormBuilderContext).unfocus();
                },
                onChanged: (String value) {
                  cubit.onFieldChange();
                },
                enabled: isEnabled,
                inputFormatters: [EnglishPrices()],
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  isCollapsed: true,
                  fillColor: SharedFieldComponents.formFieldFillColor(
                    isEnabled: isEnabled,
                    context: priceFormBuilderContext,
                  ),
                  enabledBorder: SharedFieldComponents.enableBorder(
                    context: priceFormBuilderContext,
                    isValidField: isValidField,
                  ),
                  focusedBorder: SharedFieldComponents.focusedBorder(
                    context: priceFormBuilderContext,
                    isValidField: isValidField,
                  ),
                  border: SharedFieldComponents.border(),
                  disabledBorder: SharedFieldComponents.disabledBorder(
                    context: priceFormBuilderContext,
                  ),
                  prefixIconConstraints: BoxConstraints(
                    minHeight: AppConstants.formFieldsAndButtonsHeight,
                    minWidth: 33.r,
                    maxHeight: AppConstants.formFieldsAndButtonsHeight,
                    maxWidth: 33.r,
                  ),
                  prefixIcon: Icon(
                    Icons.price_change,
                    color: isValidField
                        ? ColorManager.themeReverseColor(
                            context: priceFormBuilderContext,
                          )
                        : ColorManager.error(context: priceFormBuilderContext),
                  ),
                  suffix: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "EGP",
                        style:
                            TextStyles.font20Regular(
                              context: priceFormBuilderContext,
                            ).copyWith(
                              color: isValidField
                                  ? ColorManager.themeReverseColor(
                                      context: priceFormBuilderContext,
                                    )
                                  : Colors.red,
                              fontSize:
                                  (AppConstants.formFieldsAndButtonsHeight.r /
                                      2) +
                                  2.r,
                            ),
                      ),
                    ],
                  ),
                  labelText: "product price",
                  labelStyle:
                      TextStyles.font14Regular(
                        context: priceFormBuilderContext,
                      ).copyWith(
                        color: isValidField
                            ? ColorManager.themeReverseColor(
                                context: priceFormBuilderContext,
                              )
                            : ColorManager.error(
                                context: priceFormBuilderContext,
                              ),
                      ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
