import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/drop_down_menu.dart';
import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_states.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/create_account_widget_builder.dart';

class CityDropDown extends StatelessWidget {
  const CityDropDown({super.key});

  @override
  Widget build(BuildContext context) {
    final CreateAccountCubit cubit = context.read<CreateAccountCubit>();
    return CreateAccountWidgetBuilder(
      widgetIndexInAllAnimatedComponents: 7,
      slideVertically: false,
      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
          true,
      child: (startLoading) => BlocSelector<CreateAccountCubit, CreateAccountStates, bool>(
            selector: (CreateAccountStates state) => state.isValidCity,
            builder: (BuildContext cityBuilderContext, bool isValidCity) {
              return ShakeWidget(
                shake: cubit.cityShake,
                child: DropDownMenuHelper(
                  enable: !startLoading,
                  context: cityBuilderContext,
                  dropdownList: cubit.cities,
                  onSelectedFunction: (String selectedOption) {
                    cubit.selectCity(city: selectedOption);
                  },
                  initialSelection: null,
                  label: "Cities",
                  isFullWidth: true,
                  hasOtherString: false,
                  successColor: isValidCity,
                ),
              );
            },
          ),
    );
  }
}
