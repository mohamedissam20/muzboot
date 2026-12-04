import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mime/mime.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_cubit.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_states.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => ProfileSetupScreenState();
}

class ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final ImagePicker imagePicker = ImagePicker();

  LatLng? selectedHomeLocation;
  String? selectedImagePath;
  String? selectedImageMimeType;
  String? pickerError;

  @override
  void initState() {
    super.initState();
    final AccountAccessStates accountState = context
        .read<AccountAccessCubit>()
        .state;
    if (accountState is AccountAccessProfileRequired) {
      final String? savedName = accountState.profileLookup.profile?.fullName;
      if (savedName != null) fullNameController.text = savedName;
      final double? latitude =
          accountState.profileLookup.homeLocation?.latitude;
      final double? longitude =
          accountState.profileLookup.homeLocation?.longitude;
      if (latitude != null && longitude != null) {
        selectedHomeLocation = LatLng(latitude, longitude);
      }
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    super.dispose();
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
        setState(() {
          pickerError = 'Choose a JPEG, PNG, or WebP image.';
        });
        return;
      }
      setState(() {
        selectedImagePath = image.path;
        selectedImageMimeType = mimeType;
        pickerError = null;
      });
    } catch (error, stackTrace) {
      if (!mounted) return;
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      setState(() {
        pickerError = failure.message;
      });
    }
  }

  Future<void> chooseHomeLocation() async {
    final Object? result = await context.push<Object?>(
      '/profile/map',
      extra: {
        'initialLocation': selectedHomeLocation,
        'dontUpdateRemotely': true,
      },
    );
    if (!mounted || result is! LocationLatLngAndDisplayNameEntity) return;
    setState(() {
      selectedHomeLocation = LatLng(
        result.lat.toDouble(),
        result.lon.toDouble(),
      );
    });
  }

  Future<void> submitProfile() async {
    if (formKey.currentState?.validate() != true) return;
    final LatLng? homeLocation = selectedHomeLocation;
    if (homeLocation == null) {
      setState(() {
        pickerError = 'Choose your Home location on the map.';
      });
      return;
    }
    setState(() {
      pickerError = null;
    });
    await context.read<ProfileSetupCubit>().completeProfile(
      input: ProfileSetupInputEntity(
        fullName: fullNameController.text,
        latitude: homeLocation.latitude,
        longitude: homeLocation.longitude,
        imagePath: selectedImagePath,
        imageMimeType: selectedImageMimeType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final AccountAccessProfileRequired accountState =
        context.read<AccountAccessCubit>().state
            as AccountAccessProfileRequired;
    final String? existingImageLink =
        accountState.profileLookup.profile?.imageLink;

    return BlocListener<ProfileSetupCubit, ProfileSetupStates>(
      listener: (BuildContext context, ProfileSetupStates state) {
        if (state is ProfileSetupCompleted) {
          context.read<AccountAccessCubit>().markProfileReady(state.profile);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Set up your profile')),
        body: SafeArea(
          child: Form(
            key: formKey,
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(20.w, 14.h, 20.w, 32.h),
              children: [
                Text(
                  'A few details before you start',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                SizedBox(height: 8.h),
                Text(
                  'Your name and Home location help us personalize your account.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                SizedBox(height: 24.h),
                Center(
                  child: Semantics(
                    label: 'Profile photo preview',
                    child: CircleAvatar(
                      radius: 48.r,
                      backgroundColor: colors.primaryContainer,
                      foregroundImage: selectedImagePath != null
                          ? FileImage(File(selectedImagePath!))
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
                ),
                SizedBox(height: 10.h),
                Center(
                  child: TextButton.icon(
                    onPressed: chooseProfileImage,
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: Text(
                      selectedImagePath == null
                          ? 'Add an optional photo'
                          : 'Choose a different photo',
                    ),
                  ),
                ),
                Text(
                  'Profile photos use a public image link. Anyone with that link can view the photo.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                SizedBox(height: 24.h),
                TextFormField(
                  controller: fullNameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: 120,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    hintText: 'Your name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (String? value) {
                    final String fullName = value?.trim() ?? '';
                    if (fullName.isEmpty) return 'Enter your name.';
                    if (fullName.length > 120) {
                      return 'Use 120 characters or fewer.';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.h),
                OutlinedButton.icon(
                  onPressed: chooseHomeLocation,
                  icon: const Icon(Icons.location_on_outlined),
                  label: Text(
                    selectedHomeLocation == null
                        ? 'Choose Home on the map'
                        : 'Change Home location',
                  ),
                ),
                if (selectedHomeLocation != null) ...[
                  SizedBox(height: 8.h),
                  Text(
                    'Home coordinates: ${selectedHomeLocation!.latitude.toStringAsFixed(5)}, ${selectedHomeLocation!.longitude.toStringAsFixed(5)}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
                if (pickerError != null) ...[
                  SizedBox(height: 12.h),
                  Text(
                    pickerError!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.error),
                  ),
                ],
                BlocSelector<ProfileSetupCubit, ProfileSetupStates, String?>(
                  selector: (ProfileSetupStates state) =>
                      state is ProfileSetupFailure ? state.message : null,
                  builder: (BuildContext context, String? errorMessage) {
                    if (errorMessage == null) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.error),
                      ),
                    );
                  },
                ),
                SizedBox(height: 22.h),
                BlocSelector<ProfileSetupCubit, ProfileSetupStates, bool>(
                  selector: (ProfileSetupStates state) =>
                      state is ProfileSetupWorking,
                  builder: (BuildContext context, bool isWorking) {
                    return FilledButton(
                      onPressed: isWorking ? null : submitProfile,
                      child: isWorking
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Continue'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
