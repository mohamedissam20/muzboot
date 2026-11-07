import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';
import 'package:go_router/go_router.dart';
import '../../../../../../core/router/routes.dart';
import '../../../../../../core/utils/app_constants.dart';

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
              child: OutlinedButton.icon(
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
                        Routes.isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations =
                            true;
                        if (!context.mounted) return;
                        context.go(Routes.homeScreen);
                      },
                icon: const Icon(Icons.explore_outlined),
                label: const Text('Continue as guest'),
              ),
            ),
          ],
        );
      },
    );
  }
}
