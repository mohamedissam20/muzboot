import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

class ContinueAsGuestButton extends StatelessWidget {
  const ContinueAsGuestButton({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();

    return BlocSelector<RegisterCubit, RegisterStates, bool>(
      selector: (RegisterStates state) => state.startLoading,
      builder: (_, bool startLoading) {
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: startLoading ? null : cubit.continueAsGuest,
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
