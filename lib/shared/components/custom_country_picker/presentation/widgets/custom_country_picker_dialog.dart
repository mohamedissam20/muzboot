import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/components/custom_country_picker/cubit/countries.dart';
import 'package:shopping/shared/components/custom_country_picker/cubit/custom_country_picker_cubit.dart';
import 'package:shopping/shared/components/custom_country_picker/cubit/custom_country_picker_states.dart';

class CustomCountryPickerDialog extends StatelessWidget {
  final String languageCode;

  const CustomCountryPickerDialog({super.key, this.languageCode = 'en'});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(16),
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Text(
              "Select Country",
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                hintText: "Search country...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (value) {
                context.read<CustomCountryPickerCubit>().searchCountry(
                  value,
                  languageCode: languageCode,
                );
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child:
                  BlocBuilder<
                    CustomCountryPickerCubit,
                    CustomCountryPickerStates
                  >(
                    builder: (context, state) {
                      return ListView.builder(
                        itemCount: state.filteredCountries.length,
                        itemBuilder: (context, index) {
                          final country = state.filteredCountries[index];
                          return ListTile(
                            leading: Image.asset(
                              'assets/flags/${country.code.toLowerCase()}.png',
                              width: 32,
                            ),
                            title: Text(country.localizedName(languageCode)),
                            trailing: Text(
                              "+${country.dialCode}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                            onTap: () {
                              context
                                  .read<CustomCountryPickerCubit>()
                                  .selectCountry(country);
                              Navigator.pop(context, country);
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
    );
  }
}
