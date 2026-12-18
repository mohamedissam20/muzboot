import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/onboarding_account_card.dart';
import 'package:shopping/user/core/components/route_return_listener.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/router/app_navigator_observer.dart';
import 'package:shopping/user/core/router/route_session_reset_manager.dart';
import 'package:shopping/user/core/text_form_fields/location_name/location_name_form_field.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';

import '../controller/at_least_one_location_cubit.dart';
import '../controller/at_least_one_location_states.dart';

class AtLeastOneLocationScreen extends StatelessWidget {
  final AppNavigatorObserver? rootNavigatorObserver;

  const AtLeastOneLocationScreen({
    super.key,
    this.rootNavigatorObserver,
  });

  @override
  Widget build(BuildContext context) {
    final AtLeastOneLocationCubit cubit = context
        .read<AtLeastOneLocationCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String? email = cubit.authenticationUserEntity.email;
    final bool hasEmail = email != null && email.trim().isNotEmpty;

    final Widget screen = BlocListener<AtLeastOneLocationCubit, AtLeastOneLocationStates>(
      listener: (BuildContext listenerContext, AtLeastOneLocationStates state) {
        if (state is AtLeastOneLocationCompleted) {
          final bool isAnonymous = state.authenticationUserEntity.isAnonymous;
          final bool basicInfoSkipped = state.authenticationUserEntity.remotePreferences.basicInfoSkipped;
          final bool atLeastOneLocationSkipped = state.authenticationUserEntity.remotePreferences.atLeastOneLocationSkipped;
          final String destination;

          if (isAnonymous) {
            destination = Routes.homeScreen;
          } else if (!basicInfoSkipped) {
            destination = Routes.basicInfoScreen;
          } else if (!atLeastOneLocationSkipped) {
            destination = Routes.atLeastOneLocationScreen;
          } else {
            destination = Routes.homeScreen;
          }

          RouteSessionResetManager.resetTo(
            destination,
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
                bool isLocationNameValid,
                String? errorMessage,
              })
            >(
              selector: (AtLeastOneLocationStates state) => (
                isLoading: state.isLoading,
                selectedLocation: state.selectedLocation,
                isLocationNameValid: state.isLocationNameValid,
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
                                value: 0.5,
                                minHeight: 5.h,
                                backgroundColor: colors.surfaceContainerHigh,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color.lerp(
                                    colors.primary,
                                    colors.onSurfaceVariant,
                                    0.35,
                                  )!,
                                ),
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Container(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                11.w,
                                8.h,
                                11.w,
                                8.h,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(13.r),
                                border: Border.all(
                                  color: colors.outlineVariant.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 17.r,
                                    color: colors.primary,
                                  ),
                                  SizedBox(width: 7.w),
                                  Text(
                                    'Basic information complete',
                                    style: Theme.of(screenContext)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: colors.primary,
                                        ),
                                  ),
                                ],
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
                                        await cubit.selectLocation(result);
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
                              Form(
                                key: cubit.locationNameFormKey,
                                child: LocationNameFormField(
                                  controller: cubit.nameController,
                                  focusNode: cubit.nameFocusNode,
                                  isEnabled: !state.isLoading,
                                  isValidField: state.isLocationNameValid,
                                  onChanged: cubit.onNameChanged,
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

    final AppNavigatorObserver? routeObserver = rootNavigatorObserver;
    if (routeObserver == null) return screen;

    return RouteReturnListener(
      routeObserver: routeObserver,
      onRouteReturn: cubit.stopLoading,
      child: screen,
    );
  }
}
