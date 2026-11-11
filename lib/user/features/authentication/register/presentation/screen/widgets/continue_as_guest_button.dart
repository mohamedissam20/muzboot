import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

class ContinueAsGuestButton extends StatelessWidget {
  const ContinueAsGuestButton({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();

    return BlocSelector<RegisterCubit, RegisterStates, bool>(
      selector: (RegisterStates state) => state.startLoading,
      builder: (buildContext, bool startLoading) {
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: startLoading
                    ? null
                    : () async {
                        final bool isReady = await cubit.continueAsGuest();
                        if (!context.mounted || !isReady) return;
                        Routes.isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations =
                            true;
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
