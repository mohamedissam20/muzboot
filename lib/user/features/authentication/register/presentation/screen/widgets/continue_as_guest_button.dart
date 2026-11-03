import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';
import 'package:go_router/go_router.dart';
import '../../../../../../core/router/routes.dart';
import '../../../../../../core/utils/app_constants.dart';
import '../../../../../../core/utils/color_manager.dart';
import '../../../../../../core/utils/text_styles.dart';

class ContinueAsGuestButton extends StatelessWidget {
  const ContinueAsGuestButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<RegisterCubit, RegisterStates, bool>(
      selector: (RegisterStates state) => state.startLoading,
      builder: (_, bool startLoading) {
        return Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: startLoading
                    ? null
                    : () async {
                        AppConstants.appCubit.clearAppData();
                        await AppConstants.cacheHelper.removeData(
                          key: AppConstants.cacheHelper.isLoggedIn,
                        );
                        await AppConstants.secureStorageHelper.removeData(
                          key: AppConstants
                              .secureStorageHelper
                              .refreshTokenEndPoint,
                        );
                        Routes.isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations = true;
                        if (!context.mounted) return;
                        context.go(Routes.homeScreen);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.themeSameColor(
                    context: context,
                  ),
                  disabledBackgroundColor: ColorManager.grey(context: context),
                  minimumSize: Size.fromHeight(
                    AppConstants.formFieldsAndButtonsHeight,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    side: BorderSide(
                      color: ColorManager.themeReverseColor(context: context),
                      width: 1,
                    ),
                  ),
                  elevation: 3,
                ),
                child: Text(
                  "Continue as guest",
                  style: TextStyles.font14Bold(context: context).copyWith(
                    color: startLoading
                        ? Colors.black
                        : ColorManager.themeReverseColor(context: context),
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
