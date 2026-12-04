import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mime/mime.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_cubit.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_states.dart';
import 'package:shopping/user/core/text_form_fields/name/name_form_field.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => ProfileSetupScreenState();
}

class ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final ImagePicker imagePicker = ImagePicker();

  UserProfileLookupEntity? get profileLookup {
    final AccountAccessState accountState = context
        .read<AccountAccessCubit>()
        .state;
    if (accountState.status != AccountAccessStatus.profileRequired) return null;
    return accountState.profileLookup;
  }

  @override
  void initState() {
    super.initState();
    final UserProfileLookupEntity? lookup = profileLookup;
    context.read<ProfileSetupCubit>().initialize(
      fullName: lookup?.profile?.fullName,
      homeLatitude: lookup?.homeLocation?.latitude,
      homeLongitude: lookup?.homeLocation?.longitude,
    );
  }

  Future<void> chooseProfileImage() async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
      );
      if (!mounted || image == null) return;
      final String? mimeType = lookupMimeType(image.path);
      if (mimeType != 'image/jpeg' &&
          mimeType != 'image/png' &&
          mimeType != 'image/webp') {
        showToast(
          text: 'Choose a JPEG, PNG, or WebP image.',
          state: ToastStates.warning,
        );
        return;
      }
      context.read<ProfileSetupCubit>().setProfileImage(
        imagePath: image.path,
        imageMimeType: mimeType!,
      );
    } catch (error, stackTrace) {
      if (!mounted) return;
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      showToast(text: failure.message, state: ToastStates.error);
    }
  }

  Future<void> chooseHomeLocation() async {
    final double? currentLatitude = context
        .read<ProfileSetupCubit>()
        .state
        .homeLatitude;
    final double? currentLongitude = context
        .read<ProfileSetupCubit>()
        .state
        .homeLongitude;
    final LatLng? initialLocation =
        currentLatitude == null || currentLongitude == null
        ? null
        : LatLng(currentLatitude, currentLongitude);
    final Object? result = await context.push<Object?>(
      '/profile/map',
      extra: {'initialLocation': initialLocation, 'dontUpdateRemotely': true},
    );
    if (!mounted || result is! LocationLatLngAndDisplayNameEntity) return;
    context.read<ProfileSetupCubit>().setHomeLocation(
      latitude: result.lat.toDouble(),
      longitude: result.lon.toDouble(),
    );
  }

  Future<void> submitProfile() =>
      context.read<ProfileSetupCubit>().completeProfile();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final UserProfileLookupEntity? lookup = profileLookup;
    if (lookup == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final String? existingImageLink = lookup.profile?.imageLink;
    final ProfileSetupCubit cubit = context.read<ProfileSetupCubit>();

    return BlocListener<ProfileSetupCubit, ProfileSetupState>(
      listenWhen: (ProfileSetupState previous, ProfileSetupState current) =>
          previous.status != current.status,
      listener: (BuildContext context, ProfileSetupState state) {
        if (state.status == ProfileSetupStatus.completed &&
            state.completedProfile != null) {
          context.read<AccountAccessCubit>().markProfileReady(
            state.completedProfile!,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Set up your profile')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: EdgeInsetsDirectional.fromSTEB(20.w, 20.h, 20.w, 32.h),
                children: [
                  Text(
                    'A few details before you start',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Your name and Home location help us personalize your account.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  SizedBox(height: 24.h),
                  BlocSelector<ProfileSetupCubit, ProfileSetupState, String?>(
                    selector: (ProfileSetupState state) => state.imagePath,
                    builder: (BuildContext context, String? imagePath) {
                      return Center(
                        child: Semantics(
                          label: 'Profile photo preview',
                          child: CircleAvatar(
                            radius: 48.r,
                            backgroundColor: colors.primaryContainer,
                            foregroundImage: imagePath != null
                                ? FileImage(File(imagePath))
                                : existingImageLink == null
                                ? null
                                : NetworkImage(existingImageLink),
                            child: Icon(
                              Icons.person_rounded,
                              size: 46.r,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 10.h),
                  Center(
                    child:
                        BlocSelector<
                          ProfileSetupCubit,
                          ProfileSetupState,
                          bool
                        >(
                          selector: (ProfileSetupState state) =>
                              state.isWorking,
                          builder: (BuildContext context, bool isWorking) {
                            return TextButton.icon(
                              onPressed: isWorking ? null : chooseProfileImage,
                              icon: const Icon(Icons.add_a_photo_outlined),
                              label:
                                  BlocSelector<
                                    ProfileSetupCubit,
                                    ProfileSetupState,
                                    String?
                                  >(
                                    selector: (ProfileSetupState state) =>
                                        state.imagePath,
                                    builder:
                                        (
                                          BuildContext context,
                                          String? imagePath,
                                        ) {
                                          return Text(
                                            imagePath == null
                                                ? 'Add an optional photo'
                                                : 'Choose a different photo',
                                          );
                                        },
                                  ),
                            );
                          },
                        ),
                  ),
                  Text(
                    'Profile photos use a public image link. Anyone with that link can view the photo.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  SizedBox(height: 24.h),
                  BlocSelector<ProfileSetupCubit, ProfileSetupState, bool>(
                    selector: (ProfileSetupState state) => state.isWorking,
                    builder: (BuildContext context, bool isWorking) {
                      return NameFormField(
                        cubit: cubit.nameFormFieldCubit,
                        isEnabled: !isWorking,
                        fieldLabel: 'Full name',
                        maxLength: 120,
                      );
                    },
                  ),
                  SizedBox(height: 16.h),
                  BlocSelector<ProfileSetupCubit, ProfileSetupState, bool>(
                    selector: (ProfileSetupState state) => state.isWorking,
                    builder: (BuildContext context, bool isWorking) {
                      return OutlinedButton.icon(
                        onPressed: isWorking ? null : chooseHomeLocation,
                        icon: const Icon(Icons.location_on_outlined),
                        label:
                            BlocSelector<
                              ProfileSetupCubit,
                              ProfileSetupState,
                              double?
                            >(
                              selector: (ProfileSetupState state) =>
                                  state.homeLatitude,
                              builder:
                                  (BuildContext context, double? homeLatitude) {
                                    return Text(
                                      homeLatitude == null
                                          ? 'Choose Home on the map'
                                          : 'Change Home location',
                                    );
                                  },
                            ),
                      );
                    },
                  ),
                  const HomeLocationSummary(),
                  SizedBox(height: 22.h),
                  BlocSelector<ProfileSetupCubit, ProfileSetupState, bool>(
                    selector: (ProfileSetupState state) => state.isWorking,
                    builder: (BuildContext context, bool isWorking) {
                      return SharedButton(
                        text: 'Continue',
                        icon: Icons.arrow_forward_rounded,
                        isLoading: isWorking,
                        func: isWorking ? null : submitProfile,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeLocationSummary extends StatelessWidget {
  const HomeLocationSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return BlocSelector<ProfileSetupCubit, ProfileSetupState, double?>(
      selector: (ProfileSetupState state) => state.homeLatitude,
      builder: (BuildContext context, double? homeLatitude) {
        if (homeLatitude == null) return const SizedBox.shrink();
        return BlocSelector<ProfileSetupCubit, ProfileSetupState, double?>(
          selector: (ProfileSetupState state) => state.homeLongitude,
          builder: (BuildContext context, double? homeLongitude) {
            if (homeLongitude == null) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: Text(
                'Home coordinates: ${homeLatitude.toStringAsFixed(5)}, ${homeLongitude.toStringAsFixed(5)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            );
          },
        );
      },
    );
  }
}
