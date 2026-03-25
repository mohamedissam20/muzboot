import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/utils/color_manager.dart';
import 'package:shopping/shared/components/custom_country_picker/cubit/countries.dart';
import 'package:shopping/shared/components/custom_country_picker/cubit/custom_country_picker_cubit.dart';
import 'package:shopping/shared/components/custom_country_picker/cubit/custom_country_picker_states.dart';
import 'custom_country_picker_dialog.dart';

class CustomCountryPickerButton extends StatelessWidget {
  final ValueChanged<Country>? onCountryChanged;
  final String languageCode;
  final String? initialCountryCode;

  const CustomCountryPickerButton({
    super.key,
    this.onCountryChanged,
    this.languageCode = 'en',
    this.initialCountryCode,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = CustomCountryPickerCubit();
        if (initialCountryCode != null) {
          final initialCountry = countries.firstWhere(
            (c) => c.code == initialCountryCode,
            orElse: () => countries.firstWhere((c) => c.code == 'EG'),
          );
          cubit.selectCountry(initialCountry);
        }
        return cubit;
      },
      child: BlocConsumer<CustomCountryPickerCubit, CustomCountryPickerStates>(
        listener: (context, state) {
          if (onCountryChanged != null) {
            onCountryChanged!(state.selectedCountry);
          }
        },
        builder: (context, state) {
          return InkWell(
            onTap: () async {
              final selected = await showDialog<Country>(
                context: context,
                builder: (dialogContext) => BlocProvider.value(
                  value: context.read<CustomCountryPickerCubit>(),
                  child: CustomCountryPickerDialog(languageCode: languageCode),
                ),
              );
              if (selected != null && onCountryChanged != null) {
                // The selectCountry call is already handled inside the dialog if we pass the same cubit
              }
            },
            child: Container(
              padding: EdgeInsets.only(left: 5.w),
              decoration: BoxDecoration(
                color: ColorManager.appMainColor(
                  context: context,
                ).withOpacity(0.06),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: ColorManager.appMainColor(
                    context: context,
                  ).withOpacity(0.12),
                  width: 1.2,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Circular Flag with subtle glow/shadow
                  Container(
                    width: 24.r,
                    height: 24.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/flags/${state.selectedCountry.code.toLowerCase()}.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.flag, size: 14),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    "+${state.selectedCountry.dialCode}",
                    style: TextStyle(
                      fontWeight: FontWeight.w900, // Ultra-premium bold
                      fontSize: 15.sp,
                      letterSpacing: 0.5,
                      color: ColorManager.themeReverseColor(context: context),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: ColorManager.appMainColor(context: context),
                    size: 20.r,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
