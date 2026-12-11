import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/english_price.dart';

import '../../utils/text_styles.dart';
import '../../utils/is_valid_price.dart';
import '../shake.dart';
import '../shared_field_components.dart';
import 'cubit/price_form_field_cubit.dart';
import 'cubit/price_form_field_states.dart';

class PriceFormField extends StatelessWidget {
  final PriceFormFieldCubit cubit;
  final bool isEnabled;
  final String? labelText;
  final String? hintText;

  const PriceFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    this.labelText,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child:
          BlocSelector<
            PriceFormFieldCubit,
            PriceFormFieldStates,
            PriceFormFieldStates
          >(
            selector: (PriceFormFieldStates state) => state,
            builder:
                (
                  BuildContext priceFormBuilderContext,
                  PriceFormFieldStates state,
                ) {
                  final bool isValidField = state.isValidField;
                  return ShakeWidget(
                    shakeRevision: state.shakeRevision,
                    child: Form(
                      key: cubit.formKey,
                      child: TextFormField(
                        controller: cubit.controller,
                        focusNode: cubit.focusNode,
                        textAlignVertical:
                            SharedFieldComponents.textAlignVertical,
                        style: SharedFieldComponents.fieldStyle(
                          context: priceFormBuilderContext,
                          isValidField: isValidField,
                        ),
                        cursorColor: SharedFieldComponents.cursorColor(
                          context: priceFormBuilderContext,
                        ),
                        cursorHeight: SharedFieldComponents.cursorHeight,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        validator: (String? value) {
                          if (value == null ||
                              value.isEmpty ||
                              value.trim().isEmpty) {
                            return "Price can't be empty";
                          }
                          if (!isValidPrice(price: value)) {
                            return "Wrong price format";
                          }
                          return null;
                        },
                        onChanged: (String value) {
                          cubit.onFieldChange();
                        },
                        enabled: isEnabled,
                        inputFormatters: [EnglishPrices()],
                        decoration: SharedFieldComponents.decoration(
                          context: priceFormBuilderContext,
                          isValidField: isValidField,
                          isEnabled: isEnabled,
                          labelText: labelText,
                          hintText: hintText,
                          prefixIcon: Icon(
                            Icons.price_change,
                            size: 18.r,
                            color: SharedFieldComponents.iconColor(
                              context: priceFormBuilderContext,
                              isValidField: isValidField,
                            ),
                          ),
                          suffix: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "EGP",
                                style:
                                    TextStyles.font13SemiBold(
                                      context: priceFormBuilderContext,
                                    ).copyWith(
                                      color: SharedFieldComponents.iconColor(
                                        context: priceFormBuilderContext,
                                        isValidField: isValidField,
                                      ),
                                    ),
                              ),
                            ],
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
