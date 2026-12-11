import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';

import '../../cubit/custom_country_picker_cubit.dart';
import '../../cubit/custom_country_picker_states.dart';
import '../../cubit/helpers.dart';

class CustomCountryPickerDialog extends StatelessWidget {
  final String languageCode;

  const CustomCountryPickerDialog({super.key, this.languageCode = 'en'});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = (MediaQuery.sizeOf(context).width - 40.w)
        .clamp(280.w, 480.w)
        .toDouble();
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;

    return Dialog(
      backgroundColor: colors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 480.w, maxHeight: maxHeight),
        child: SizedBox(
          width: width,
          child: Padding(
            padding: EdgeInsets.all(18.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42.r,
                      height: 42.r,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Icon(
                        Icons.public_rounded,
                        color: colors.primary,
                        size: 22.r,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Select country',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Choose a country calling code',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close country picker',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                TextField(
                  textInputAction: TextInputAction.search,
                  decoration: SharedFieldComponents.decoration(
                    context: context,
                    isValidField: true,
                    isEnabled: true,
                    hintText: 'Search country or calling code',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 18.r,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  onChanged: (value) {
                    context.read<CustomCountryPickerCubit>().searchCountry(
                      value,
                      languageCode: languageCode,
                    );
                  },
                ),
                SizedBox(height: 10.h),
                Flexible(
                  fit: FlexFit.loose,
                  child:
                      BlocBuilder<
                        CustomCountryPickerCubit,
                        CustomCountryPickerStates
                      >(
                        builder: (context, state) {
                          if (state.filteredCountries.isEmpty) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 28.h),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.search_off_rounded,
                                    size: 30.r,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'No countries found',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return ListView.separated(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: state.filteredCountries.length,
                            separatorBuilder:
                                (BuildContext context, int index) => Divider(
                                  height: 1,
                                  indent: 52.w,
                                  color: colors.outlineVariant.withValues(
                                    alpha: 0.65,
                                  ),
                                ),
                            itemBuilder: (context, index) {
                              final country = state.filteredCountries[index];
                              final selected =
                                  country.code == state.selectedCountry.code;

                              return ListTile(
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 6.w,
                                  vertical: 1.h,
                                ),
                                minLeadingWidth: 40.w,
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(7.r),
                                  child: Image.asset(
                                    'assets/flags/${country.code.toLowerCase()}.png',
                                    width: 32.r,
                                    height: 24.r,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) => Icon(
                                          Icons.flag_rounded,
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                ),
                                title: Text(
                                  country.localizedName(languageCode),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: colors.onSurface,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '+${country.phoneCallingCode}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    if (selected) ...[
                                      SizedBox(width: 6.w),
                                      Icon(
                                        Icons.check_circle_rounded,
                                        size: 18.r,
                                        color: colors.secondary,
                                      ),
                                    ],
                                  ],
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                onTap: () {
                                  context
                                      .read<CustomCountryPickerCubit>()
                                      .selectCountry(country);
                                  Navigator.of(context).pop(country);
                                },
                              );
                            },
                          );
                        },
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
