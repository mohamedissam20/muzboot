import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.asset(
                      'assets/flags/${state.selectedCountry.code.toLowerCase()}.png',
                      width: 24,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.flag, size: 24),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "+${state.selectedCountry.dialCode}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 18),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
