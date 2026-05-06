import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/pick_image.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_states.dart';
import 'package:shopping/user/features/authentication/widgets.dart';

class LogoAndTitleAndBody extends StatelessWidget {
  const LogoAndTitleAndBody({super.key});

  Widget _widgetBuilder({
    required bool performTheAnimation,
    required Widget child,
  }) {
    return StartSlideFadeAnimationComponent(
      widgetIndexInAllAnimatedComponents: 1,
      slideVertically: true,
      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
          false,
      performTheAnimation: performTheAnimation,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final CreateAccountCubit cubit = context.read<CreateAccountCubit>();
    return Column(
      children: [
        _widgetBuilder(
          performTheAnimation: cubit.performAnimation,
          child: AuthenticationWidgets.logo(lottieName: 'createUserLottie'),
        ),
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  _widgetBuilder(
                    performTheAnimation: cubit.performAnimation,
                    child: AuthenticationWidgets.title(
                      context: context,
                      text: "Registeration Form",
                    ),
                  ),
                  _widgetBuilder(
                    performTheAnimation: cubit.performAnimation,
                    child: AuthenticationWidgets.body(
                      context: context,
                      text: "Please fill in this form",
                    ),
                  ),
                ],
              ),
            ),
            _widgetBuilder(
              performTheAnimation: cubit.performAnimation,
              child: const CameraPickerWidget(),
            ),
          ],
        ),
      ],
    );
  }
}

class CameraPickerWidget extends StatelessWidget {
  const CameraPickerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CreateAccountCubit cubit = context.read<CreateAccountCubit>();
    return BlocSelector<
      CreateAccountCubit,
      CreateAccountStates,
      (File? croppedImage, bool startLoading)
    >(
      selector: (CreateAccountStates state) =>
          (state.croppedImage, state.startLoading),
      builder:
          (
            BuildContext imageContext,
            (File? croppedImage, bool startLoading) tuple,
          ) {
            final File? croppedImage = tuple.$1;
            final bool startLoading = tuple.$2;
            return Column(
              children: [
                GestureDetector(
                  onTap: startLoading
                      ? null
                      : () {
                          if (croppedImage == null) {
                            showImagePickerOptions(
                              context1: imageContext,
                              onGetImage: (file) {
                                cubit.setImage(file: file);
                              },
                            );
                          }
                        },
                  child: Container(
                    width: 75.r,
                    height: 75.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: startLoading
                          ? ColorManager.grey(context: imageContext)
                          : ColorManager.appMainColor(context: imageContext),
                    ),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: croppedImage == null
                        ? Icon(
                            Icons.add_a_photo,
                            color: Colors.white,
                            size: 26.r,
                          )
                        : Image(image: FileImage(croppedImage)),
                  ),
                ),
                if (croppedImage != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: 8),
                    child: GestureDetector(
                      onTap: startLoading
                          ? null
                          : () {
                              showImagePickerOptions(
                                context1: imageContext,
                                showDeleteOption: true,
                                onDelete: () => cubit.setImage(file: null),
                                onGetImage: (file) {
                                  cubit.setImage(file: file);
                                },
                              );
                            },
                      child: Text(
                        'Edit',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.font17Regular(context: imageContext)
                            .copyWith(
                              color: startLoading
                                  ? ColorManager.grey(context: imageContext)
                                  : ColorManager.appMainColor(
                                      context: imageContext,
                                    ),
                            ),
                      ),
                    ),
                  ),
              ],
            );
          },
    );
  }
}
