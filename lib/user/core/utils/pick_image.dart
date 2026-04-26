import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart' as app_settings;
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/image_failure.dart';
import 'package:shopping/user/core/failures/permission_failure_mapper.dart';
import 'package:shopping/user/core/utils/dialog.dart';
import 'package:shopping/user/core/services/local/permission_handler.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/core/services/local/get_images_helper.dart';

/// Shows a stylized bottom sheet to choose between Camera and Gallery.
Future<void> showImagePickerOptions({
  required BuildContext context1,
  required Function(File) onGetImage,
  bool isCover = false,
  bool showDeleteOption = false,
  VoidCallback? onDelete,
}) {
  return showModalBottomSheet(
    context: context1,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: ColorManager.themeSameColor(context: context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: ColorManager.grey(context: context).withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            "Select Image Source",
            style: TextStyles.font18Bold(context: context),
          ),
          SizedBox(height: 32.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _PickerOption(
                icon: Icons.camera_alt_rounded,
                label: "Camera",
                color: Colors.blue,
                onTap: () {
                  Navigator.pop(context);
                  getImage(
                    pageContextNotSelectImageSourceDialog: context1,
                    imageSource: ImageSource.camera,
                    onGetImage: onGetImage,
                    isCover: isCover,
                  );
                },
              ),
              _PickerOption(
                icon: Icons.photo_library_rounded,
                label: "Gallery",
                color: Colors.purple,
                onTap: () {
                  Navigator.pop(context);
                  getImage(
                    pageContextNotSelectImageSourceDialog: context1,
                    imageSource: ImageSource.gallery,
                    onGetImage: onGetImage,
                    isCover: isCover,
                  );
                },
              ),
              if (showDeleteOption)
                _PickerOption(
                  icon: Icons.delete_outline_rounded,
                  label: "Delete",
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    onDelete?.call();
                  },
                ),
            ],
          ),
          SizedBox(height: 32.h),
        ],
      ),
    ),
  );
}

/// Pick image from a specific source.
Future<void> getImage({
  required BuildContext pageContextNotSelectImageSourceDialog,
  required ImageSource imageSource,
  required Function(File) onGetImage,
  bool isCover = false,
}) async {
  final GetImagesHelper getImagesHelper = GetImagesHelper(
    permissionHandler: PermissionHandlerService(),
  );
  final Either<Failure, File> result = await getImagesHelper.getImage(
    imageSource: imageSource,
    isCover: isCover,
  );

  return result.fold((Failure failure) {
    if (failure is CancelImageFailure) return;

    if (failure is CameraPermissionFailure ||
        failure is GalleryPermissionFailure) {
      showPermissionDialog(
        context: pageContextNotSelectImageSourceDialog,
        imageSource: imageSource,
      );
    } else {
      showToast(text: failure.message, state: ToastStates.error);
    }
  }, (File file) => onGetImage(file));
}

/// Global permission dialog runner (usually called from BlocListener).
Future<void> showPermissionDialog({
  required BuildContext context,
  required ImageSource imageSource,
}) async {
  final bool? result = await showAppDialog(
    context: context,
    title: imageSource == ImageSource.camera
        ? "Camera Permission Required"
        : "Gallery Permission Required",
    content: imageSource == ImageSource.camera
        ? "Please enable camera access from settings to take photos."
        : "Please enable gallery access from settings to choose images.",
    type: DialogType.warning,
    confirmText: "Open Settings",
  );

  if (result == true) {
    await app_settings.openAppSettings();
  }
}

/// Private helper widget for source options.
class _PickerOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PickerOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Icon(icon, color: color, size: 32.r),
          ),
          SizedBox(height: 8.h),
          Text(label, style: TextStyles.font14Bold(context: context)),
        ],
      ),
    );
  }
}
