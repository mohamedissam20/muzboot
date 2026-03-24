import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/components/custom_country_picker/cubit/countries.dart';
import 'package:shopping/shared/components/custom_country_picker/cubit/custom_country_picker_cubit.dart';
import 'package:shopping/shared/components/custom_country_picker/cubit/custom_country_picker_states.dart';
import 'custom_country_picker_dialog.dart';

class CustomCountryPickerButton extends StatelessWidget {
  final ValueChanged<Country>? onCountryChanged;
  final String languageCode;

  const CustomCountryPickerButton({
    super.key,
    this.onCountryChanged,
    this.languageCode = 'en',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CustomCountryPickerCubit(),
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
                // The listener will also fire, but we handle it explicitly if needed.
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/flags/${state.selectedCountry.code.toLowerCase()}.png',
                    width: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "+${state.selectedCountry.dialCode}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.grey),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
