import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../widgets.dart';
import '../controller/payment_pin_cubit.dart';
import '../controller/payment_pin_states.dart';

class PaymentPinScreen extends StatelessWidget {
  final UserDataEntity userDataEntity;
  const PaymentPinScreen({super.key,required this.userDataEntity});

  @override
  Widget build(BuildContext navigationContext) {
    final PaymentPinCubit cubit = navigationContext.read<PaymentPinCubit>();

    return BlocListener<PaymentPinCubit, PaymentPinStates>(
      listener: (BuildContext listenerContext, PaymentPinStates state) {
        if (state is SuccessfulState) {
          listenerContext.go(
            Routes.homeScreen,
            extra: state.userDataEntity,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text("Payment pin")),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(8.0.r),
            child: Column(
              children: [
                BlocSelector<PaymentPinCubit, PaymentPinStates, bool>(
                  selector: (PaymentPinStates state) => state.startLoading,
                  builder: (BuildContext selectorContext, bool startLoading) {
                    return Column(
                      children: [
                        ConditionalBuilder(
                          condition: startLoading,
                          builder: (_) => const LinearProgressIndicator(),
                          fallback: (_) => const SizedBox.shrink(),
                        ),
                        AuthenticationWidgets.logo(lottieName: 'pinLottie'),
                        AuthenticationWidgets.title(
                          context: selectorContext,
                          text: "Payments Pin",
                        ),
                        AuthenticationWidgets.body(
                          context: selectorContext,
                          text: "Set secure pin to perform your payments later",
                        ),
                        OtpTextField(
                          obscureText: true,
                          clearText: false,
                          enabled: !startLoading,
                          numberOfFields: 6,
                          borderColor: Colors.grey,
                          disabledBorderColor: Colors.grey,
                          enabledBorderColor: Colors.grey,
                          focusedBorderColor: Colors.green,
                          borderWidth: 1,
                          fieldWidth: 46.r,
                          fieldHeight: 50.r,
                          borderRadius: BorderRadius.circular(10.r),
                          textStyle: TextStyles.font14Regular(
                            context: selectorContext,
                          ),
                          showFieldAsBox: true,
                          inputFormatters: [
                            // FilteringTextInputFormatter.digitsOnly,
                          ],
                          onCodeChanged: (value) {
                            if (value.isEmpty) {
                              cubit.myCode = null;
                              cubit.enableOrDisableContinueButton(false);
                            }
                          },
                          onSubmit: (code) {
                            cubit.myCode = code;
                            cubit.enableOrDisableContinueButton(true);
                          },
                        ),
                        SizedBox(height: 16.h),
                        Row(
                          children: [
                            Expanded(
                              child:
                                  BlocSelector<
                                    PaymentPinCubit,
                                    PaymentPinStates,
                                    bool
                                  >(
                                    selector: (state) =>
                                        state.activeContinueButton,
                                    builder:
                                        (
                                          BuildContext continueButtonContext,
                                          bool activeContinueButton,
                                        ) {
                                          return SharedButton(
                                            text: "Continue",
                                            func:
                                                startLoading ||
                                                    !activeContinueButton
                                                ? null
                                                : () {
                                                    cubit.createUserPinCaller(
                                                      pin: cubit.myCode,
                                                      userData: userDataEntity,
                                                    );
                                                  },
                                          );
                                        },
                                  ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: SharedButton(
                                text: "Skip",
                                func: startLoading
                                    ? null
                                    : () {
                                        cubit.createUserPinCaller(pin: null,userData: userDataEntity);
                                      },
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
