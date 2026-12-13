import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/onboarding_account_card.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';

import '../controller/at_least_one_location_cubit.dart';
import '../controller/at_least_one_location_states.dart';

class AtLeastOneLocationScreen extends StatelessWidget {
  const AtLeastOneLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AtLeastOneLocationCubit cubit = context
        .read<AtLeastOneLocationCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String? email = cubit.authenticationUserEntity.email;
    final bool hasEmail = email != null && email.trim().isNotEmpty;

    return BlocListener<AtLeastOneLocationCubit, AtLeastOneLocationStates>(
      listener: (BuildContext listenerContext, AtLeastOneLocationStates state) {
        if (state is AtLeastOneLocationCompleted) {
          Routes.resetTo(
            Routes.authenticatedDestination(state.authenticationUserEntity),
            extra: state.authenticationUserEntity,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Add a location')),
        body:
            BlocSelector<
              AtLeastOneLocationCubit,
              AtLeastOneLocationStates,
              ({
                bool isLoading,
                LocationLatLngAndDisplayNameEntity? selectedLocation,
                String? errorMessage,
              })
            >(
              selector: (AtLeastOneLocationStates state) => (
                isLoading: state.isLoading,
                selectedLocation: state.selectedLocation,
                errorMessage: state.errorMessage,
              ),
              builder: (BuildContext screenContext, state) {
                final LocationLatLngAndDisplayNameEntity? location =
                    state.selectedLocation;
                return SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: SingleChildScrollView(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          20.w,
                          12.h,
                          20.w,
                          28.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99.r),
                              child: LinearProgressIndicator(
                                value: 1,
                                minHeight: 5.h,
                                backgroundColor: colors.surfaceContainerHigh,
                              ),
                            ),
                            SizedBox(height: 22.h),
                            Text(
                              'Save a place you use often',
                              style: Theme.of(screenContext)
                                  .textTheme
                                  .headlineSmall,
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Choose a location on the map and give it a name. You can skip this and add it later.',
                              style: Theme.of(screenContext)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                            SizedBox(height: 18.h),
                            OnboardingAccountCard(
                              title: 'Your Shopping profile',
                              description: hasEmail
                                  ? 'This saved place will be linked to the account using the email below.'
                                  : 'This saved place will be linked to your Shopping profile.',
                              email: email,
                            ),
                            SizedBox(height: 22.h),
                            Material(
                              color: colors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(22.r),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(22.r),
                                onTap: state.isLoading
                                    ? null
                                    : () async {
                                        final Object? result =
                                            await screenContext.push(
                                              Routes.mapScreen,
                                              extra: <String, dynamic>{
                                                'initialLocation': null,
                                                'dontUpdateRemotely': true,
                                              },
                                            );
                                        if (!screenContext.mounted ||
                                            result
                                                is! LocationLatLngAndDisplayNameEntity) {
                                          return;
                                        }
                                        cubit.selectLocation(result);
                                      },
                                child: Padding(
                                  padding: EdgeInsets.all(18.r),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 52.r,
                                        height: 52.r,
                                        decoration: BoxDecoration(
                                          color: colors.primaryContainer,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.map_outlined,
                                          color: colors.onPrimaryContainer,
                                        ),
                                      ),
                                      SizedBox(width: 14.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              location == null
                                                  ? 'Choose on map'
                                                  : 'Change location',
                                              style: Theme.of(screenContext)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                            SizedBox(height: 4.h),
                                            Text(
                                              location?.displayName ?? 'Search for an address or move the map pin.',
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(screenContext)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color:
                                                        colors.onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                      Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 16.r,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (location != null) ...[
                              SizedBox(height: 18.h),
                              TextField(
                                controller: cubit.nameController,
                                enabled: !state.isLoading,
                                maxLength: 80,
                                onChanged: cubit.onNameChanged,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(
                                  labelText: 'Location name',
                                  hintText: 'Home, Work, or another name',
                                  prefixIcon: Icon(
                                    Icons.bookmark_outline_rounded,
                                  ),
                                ),
                              ),
                            ],
                            if (state.errorMessage != null) ...[
                              SizedBox(height: 12.h),
                              Container(
                                padding: EdgeInsets.all(13.r),
                                decoration: BoxDecoration(
                                  color: colors.errorContainer,
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Text(
                                  state.errorMessage!,
                                  style: Theme.of(screenContext)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: colors.onErrorContainer,
                                      ),
                                ),
                              ),
                            ],
                            SizedBox(height: 22.h),
                            SharedButton(
                              text: 'Save location',
                              icon: Icons.check_rounded,
                              isLoading: state.isLoading,
                              loadingLabel: 'Saving your location',
                              func: cubit.save,
                            ),
                            SizedBox(height: 8.h),
                            TextButton(
                              onPressed: state.isLoading ? null : cubit.skip,
                              child: const Text('Skip for now'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }
}
