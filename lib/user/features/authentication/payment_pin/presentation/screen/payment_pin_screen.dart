import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/authentication_design.dart';

import '../controller/payment_pin_cubit.dart';
import '../controller/payment_pin_states.dart';

class PaymentPinScreen extends StatelessWidget {
  final UserDataEntity userDataEntity;

  const PaymentPinScreen({super.key, required this.userDataEntity});

  @override
  Widget build(BuildContext navigationContext) {
    final PaymentPinCubit cubit = navigationContext.read<PaymentPinCubit>();

    return BlocListener<PaymentPinCubit, PaymentPinStates>(
      listener: (context, state) {
        if (state is PaymentPinSuccessfulState) {
          context.go(Routes.homeScreen, extra: state.userDataEntity);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Payment PIN')),
        body: BlocSelector<PaymentPinCubit, PaymentPinStates, bool>(
          selector: (state) => state.startLoading,
          builder: (context, startLoading) {
            final ColorScheme colors = Theme.of(context).colorScheme;
            return AuthenticationPageContent(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (startLoading) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99.r),
                      child: const LinearProgressIndicator(minHeight: 3),
                    ),
                    SizedBox(height: 14.h),
                  ],
                  const Center(
                    child: AuthenticationMotionBadge(lottieName: 'pinLottie'),
                  ),
                  SizedBox(height: 22.h),
                  const AuthenticationIntro(
                    title: 'Secure your payments',
                    subtitle:
                        'Create a six-digit PIN to confirm payments later. You can also skip this for now.',
                  ),
                  SizedBox(height: 20.h),
                  AuthenticationPanel(
                    padding: EdgeInsets.all(20.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final double fieldMargin = 2.w;
                            final double fieldWidth =
                                ((constraints.maxWidth - 12 * fieldMargin) / 6)
                                    .clamp(34.r, 50.r)
                                    .toDouble();

                            return Semantics(
                              label: 'Six-digit payment PIN',
                              hint: 'Enter six digits. The input is obscured.',
                              child: OtpTextField(
                                obscureText: true,
                                clearText: false,
                                enabled: !startLoading,
                                numberOfFields: 6,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                borderColor: colors.outlineVariant,
                                disabledBorderColor: colors.outlineVariant,
                                enabledBorderColor: colors.outlineVariant,
                                focusedBorderColor: colors.primary,
                                cursorColor: colors.primary,
                                fillColor: colors.surfaceContainerLow,
                                filled: true,
                                borderWidth: 1.2,
                                margin: EdgeInsets.symmetric(
                                  horizontal: fieldMargin,
                                ),
                                fieldWidth: fieldWidth,
                                fieldHeight: 52.h,
                                borderRadius: BorderRadius.circular(14.r),
                                contentPadding: EdgeInsets.zero,
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: colors.onSurface,
                                      fontWeight: FontWeight.w700,
                                    ),
                                showFieldAsBox: true,
                                onCodeChanged: cubit.onPinCodeChanged,
                                onSubmit: cubit.onPinCodeChanged,
                              ),
                            );
                          },
                        ),
                        BlocSelector<
                          PaymentPinCubit,
                          PaymentPinStates,
                          String?
                        >(
                          selector: (PaymentPinStates state) =>
                              state.failure?.message,
                          builder:
                              (BuildContext context, String? errorMessage) {
                                if (errorMessage == null) {
                                  return const SizedBox.shrink();
                                }

                                return Padding(
                                  padding: EdgeInsets.only(bottom: 16.h),
                                  child: Semantics(
                                    liveRegion: true,
                                    child: Container(
                                      padding: EdgeInsets.all(12.r),
                                      decoration: BoxDecoration(
                                        color: colors.errorContainer,
                                        borderRadius: BorderRadius.circular(
                                          14.r,
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.error_outline_rounded,
                                            color: colors.onErrorContainer,
                                            size: 20.r,
                                          ),
                                          SizedBox(width: 9.w),
                                          Expanded(
                                            child: Text(
                                              errorMessage,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color:
                                                        colors.onErrorContainer,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                        ),
                        SizedBox(height: 20.h),
                        BlocSelector<PaymentPinCubit, PaymentPinStates, bool>(
                          selector: (state) => state.activeContinueButton,
                          builder: (context, activeContinueButton) => Row(
                            children: [
                              Expanded(
                                child: SharedButton(
                                  text: 'Continue',
                                  icon: Icons.arrow_forward_rounded,
                                  func: startLoading || !activeContinueButton
                                      ? null
                                      : () => cubit.createUserPinCaller(
                                          pin: cubit.pinCode,
                                          userData: userDataEntity,
                                        ),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: startLoading
                                      ? null
                                      : () => cubit.createUserPinCaller(
                                          pin: null,
                                          userData: userDataEntity,
                                        ),
                                  icon: const Icon(Icons.skip_next_rounded),
                                  label: const Text('Skip'),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: Size.fromHeight(54.h),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
