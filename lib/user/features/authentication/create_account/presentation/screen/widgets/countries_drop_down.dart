import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/drop_down_menu.dart';
import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_states.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/create_account_widget_builder.dart';

class CountriesDropDown extends StatelessWidget {
  const CountriesDropDown({super.key});

  @override
  Widget build(BuildContext context) {
    final CreateAccountCubit cubit = context.read<CreateAccountCubit>();
    return CreateAccountWidgetBuilder(
      widgetIndexInAllAnimatedComponents: 7,
      slideVertically: false,
      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
          true,
      child: (startLoading) =>
          BlocSelector<CreateAccountCubit, CreateAccountStates, bool>(
            selector: (CreateAccountStates state) => state.isValidCountry,
            builder: (BuildContext countryBuilderContext, bool isValidCountry) {
              return ShakeWidget(
                shake: cubit.countryShake,
                child: DropDownMenuHelper(
                  enable: !startLoading,
                  context: countryBuilderContext,
                  dropdownList: cubit.countries,
                  onSelectedFunction: (String selectedOption) {
                    cubit.selectCountry(country: selectedOption);
                  },
                  initialSelection: null,
                  label: "Countries",
                  isFullWidth: true,
                  hasOtherString: false,
                  successColor: isValidCountry,
                ),
              );
            },
          ),
    );
  }
}
