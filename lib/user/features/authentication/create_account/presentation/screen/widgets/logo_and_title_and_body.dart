import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/pick_image.dart';
import 'package:shopping/user/features/authentication/authentication_design.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_states.dart';

class LogoAndTitleAndBody extends StatelessWidget {
  const LogoAndTitleAndBody({super.key});

  @override
  Widget build(BuildContext context) {
    final CreateAccountCubit cubit = context.read<CreateAccountCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;

    return StartSlideFadeAnimationComponent(
      widgetIndexInAllAnimatedComponents: 1,
      slideVertically: true,
      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
          false,
      performTheAnimation: cubit.performAnimation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: AuthenticationMotionBadge(lottieName: 'createUserLottie'),
          ),
          SizedBox(height: 18.h),
          const AuthenticationIntro(
            title: 'Create your account',
            subtitle: 'A few details to finish setting up your profile.',
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profile photo',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'Optional. You can add one later.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const CameraPickerWidget(),
            ],
          ),
        ],
      ),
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
      selector: (state) => (state.croppedImage, state.startLoading),
      builder: (imageContext, state) {
        final File? croppedImage = state.$1;
        final bool startLoading = state.$2;

        return Column(
          children: [
            GestureDetector(
              onTap: startLoading
                  ? null
                  : () {
                      if (croppedImage == null) {
                        showImagePickerOptions(
                          context1: imageContext,
                          onGetImage: (file) => cubit.setImage(file: file),
                        );
                      }
                    },
              child: Container(
                width: 68.r,
                height: 68.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: startLoading
                      ? ColorManager.grey(context: imageContext)
                      : ColorManager.appMainColor(context: imageContext),
                ),
                clipBehavior: Clip.antiAlias,
                child: croppedImage == null
                    ? Icon(
                        Icons.add_a_photo_outlined,
                        color: Theme.of(imageContext).colorScheme.onPrimary,
                        size: 24.r,
                      )
                    : Image(image: FileImage(croppedImage), fit: BoxFit.cover),
              ),
            ),
            if (croppedImage != null)
              TextButton(
                onPressed: startLoading
                    ? null
                    : () => showImagePickerOptions(
                        context1: imageContext,
                        showDeleteOption: true,
                        onDelete: () => cubit.setImage(file: null),
                        onGetImage: (file) => cubit.setImage(file: file),
                      ),
                child: const Text('Edit'),
              ),
          ],
        );
      },
    );
  }
}
