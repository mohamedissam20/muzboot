import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../cubit/countries.dart';
import '../../cubit/custom_country_picker_cubit.dart';
import '../../cubit/custom_country_picker_states.dart';
import '../../cubit/helpers.dart';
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
          final initialCountry = countriesWithPhoneMetadata.firstWhere(
            (country) => country.code == initialCountryCode,
            orElse: () => countriesWithPhoneMetadata.firstWhere(
              (country) => country.code == 'EG',
            ),
          );
          cubit.selectCountry(initialCountry);
        }
        return cubit;
      },
      child: BlocConsumer<CustomCountryPickerCubit, CustomCountryPickerStates>(
        listenWhen: (previous, current) =>
            previous.selectedCountry.code != current.selectedCountry.code,
        listener: (context, state) =>
            onCountryChanged?.call(state.selectedCountry),
        builder: (context, state) {
          final colors = Theme.of(context).colorScheme;
          final country = state.selectedCountry;
          final borderRadius = BorderRadius.circular(12.r);

          return Semantics(
            button: true,
            label:
                'Country calling code ${country.localizedName(languageCode)}, +${country.phoneCallingCode}',
            child: Material(
              color: Colors.transparent,
              borderRadius: borderRadius,
              child: InkWell(
                borderRadius: borderRadius,
                onTap: () async {
                  context.read<CustomCountryPickerCubit>().resetSearch();
                  await showDialog<Country>(
                    context: context,
                    builder: (dialogContext) => BlocProvider.value(
                      value: context.read<CustomCountryPickerCubit>(),
                      child: CustomCountryPickerDialog(
                        languageCode: languageCode,
                      ),
                    ),
                  );
                },
                child: Container(
                  constraints: BoxConstraints(minHeight: 52.h),
                  padding: EdgeInsetsDirectional.fromSTEB(7.w, 4.h, 8.w, 4.h),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: borderRadius,
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 27.r,
                        height: 27.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colors.outlineVariant,
                            width: 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/flags/${country.code.toLowerCase()}.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.flag_rounded,
                            size: 15.r,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      SizedBox(width: 7.w),
                      Text(
                        '+${country.phoneCallingCode}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: colors.onSurfaceVariant,
                        size: 20.r,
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
