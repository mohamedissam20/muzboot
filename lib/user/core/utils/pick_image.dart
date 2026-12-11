import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart' as app_settings;
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/media_failures/media_failures.dart';
import 'package:shopping/user/core/failures/permission_failures/permission_failures.dart';
import 'package:shopping/user/core/services/local/get_images_helper.dart';
import 'package:shopping/user/core/services/local/permission_handler.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/dialog.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

Future<void> showImagePickerOptions({
  required BuildContext context1,
  required ValueChanged<File> onGetImage,
  bool isCover = false,
  bool showDeleteOption = false,
  VoidCallback? onDelete,
}) async {
  if (!context1.mounted) return;

  await showModalBottomSheet<void>(
    context: context1,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final ColorScheme colorScheme = Theme.of(sheetContext).colorScheme;

      return SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.all(24.r),
          decoration: BoxDecoration(
            color: ColorManager.themeSameColor(context: sheetContext),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: ColorManager.grey(context: sheetContext)
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                "Select Image Source",
                style: TextStyles.font18Bold(context: sheetContext),
              ),
              SizedBox(height: 24.h),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12.w,
                runSpacing: 12.h,
                children: [
                  ImagePickerOption(
                    icon: Icons.camera_alt_rounded,
                    label: "Camera",
                    color: colorScheme.primary,
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await getImage(
                        pageContextNotSelectImageSourceDialog: context1,
                        imageSource: ImageSource.camera,
                        onGetImage: onGetImage,
                        isCover: isCover,
                      );
                    },
                  ),
                  ImagePickerOption(
                    icon: Icons.photo_library_rounded,
                    label: "Gallery",
                    color: colorScheme.tertiary,
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await getImage(
                        pageContextNotSelectImageSourceDialog: context1,
                        imageSource: ImageSource.gallery,
                        onGetImage: onGetImage,
                        isCover: isCover,
                      );
                    },
                  ),
                  if (showDeleteOption && onDelete != null)
                    ImagePickerOption(
                      icon: Icons.delete_outline_rounded,
                      label: "Delete",
                      color: colorScheme.error,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        onDelete.call();
                      },
                    ),
                ],
              ),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> getImage({
  required BuildContext pageContextNotSelectImageSourceDialog,
  required ImageSource imageSource,
  required ValueChanged<File> onGetImage,
  bool isCover = false,
}) async {
  final GetImagesHelper getImagesHelper = GetImagesHelper(
    permissionHandler: PermissionHandlerService(),
  );
  final Either<Failure, File> result = await getImagesHelper.getImage(
    imageSource: imageSource,
    isCover: isCover,
  );

  if (!pageContextNotSelectImageSourceDialog.mounted) return;

  if (result.isLeft()) {
    final Failure failure = result.swap().getOrElse(
      () => throw StateError('Expected an image selection failure'),
    );

    if (failure is MediaCancelledFailure) return;

    if (failure is CameraPermissionFailure ||
        failure is GalleryPermissionFailure) {
      await showPermissionDialog(
        context: pageContextNotSelectImageSourceDialog,
        imageSource: imageSource,
      );
      return;
    }

    showToast(text: failure.message, state: ToastStates.error);
    return;
  }

  final File file = result.getOrElse(
    () => throw StateError('Expected a selected image'),
  );
  onGetImage(file);
}

Future<void> showPermissionDialog({
  required BuildContext context,
  required ImageSource imageSource,
}) async {
  if (!context.mounted) return;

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

  if (result == true) await app_settings.openAppSettings();
}

class ImagePickerOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const ImagePickerOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: 84.w, minHeight: 88.h),
            child: Padding(
              padding: EdgeInsets.all(8.r),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
            ),
          ),
        ),
      ),
    );
  }
}
