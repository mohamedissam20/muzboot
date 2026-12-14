import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/utils/pick_image.dart';

class CameraPickerWidget extends StatefulWidget {
  final String? imageUrl;
  final File? initialCroppedImage;
  final ValueChanged<File?> onCroppedImageChanged;
  final bool isEnabled;
  final String label;

  const CameraPickerWidget({
    super.key,
    required this.onCroppedImageChanged,
    this.imageUrl,
    this.initialCroppedImage,
    this.isEnabled = true,
    this.label = 'Profile photo',
  });

  @override
  State<CameraPickerWidget> createState() => CameraPickerWidgetState();
}

class CameraPickerWidgetState extends State<CameraPickerWidget> {
  File? croppedImage;
  bool isLoading = false;
  bool isRemoteImageRemoved = false;

  @override
  void initState() {
    super.initState();
    croppedImage = widget.initialCroppedImage;
  }

  @override
  void didUpdateWidget(CameraPickerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCroppedImage != widget.initialCroppedImage) {
      croppedImage = widget.initialCroppedImage;
    }
    if (oldWidget.imageUrl != widget.imageUrl) {
      isRemoteImageRemoved = false;
    }
  }

  Future<void> openImagePicker() async {
    if (!mounted || !widget.isEnabled || isLoading) return;

    setState(() => isLoading = true);
    try {
      await showImagePickerOptions(
        context1: context,
        showDeleteOption: hasImage,
        onDelete: removeImage,
        onGetImage: (File file) => updateCroppedImage(file),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void updateCroppedImage(File? image) {
    if (!mounted) return;
    setState(() {
      croppedImage = image;
      isRemoteImageRemoved = false;
    });
    widget.onCroppedImageChanged(image);
  }

  void removeImage() {
    if (!mounted) return;
    setState(() {
      croppedImage = null;
      isRemoteImageRemoved = true;
    });
    widget.onCroppedImageChanged(null);
  }

  bool get hasImage =>
      croppedImage != null ||
      (!isRemoteImageRemoved && (widget.imageUrl?.trim().isNotEmpty ?? false));

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool canPickImage = widget.isEnabled && !isLoading;
    final File? image = croppedImage;
    final String? imageUrl = widget.imageUrl?.trim();
    final bool showRemoteImage =
        image == null &&
        !isRemoteImageRemoved &&
        imageUrl != null &&
        imageUrl.isNotEmpty;
    final bool showImage = image != null || showRemoteImage;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label, style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: 12.h),
        Semantics(
          button: true,
          enabled: canPickImage,
          label: showImage ? 'Edit profile photo' : 'Add a profile photo',
          child: SizedBox.square(
            dimension: 124.r,
            child: Material(
              color: showImage
                  ? colors.surfaceContainerLow
                  : colors.primaryContainer,
              shape: CircleBorder(
                side: BorderSide(color: colors.outlineVariant, width: 1),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                excludeFromSemantics: true,
                customBorder: const CircleBorder(),
                onTap: canPickImage ? openImagePicker : null,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: image != null
                          ? Image.file(
                              image,
                              key: ValueKey<String>(image.path),
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (
                                    BuildContext imageContext,
                                    Object error,
                                    StackTrace? stackTrace,
                                  ) => Icon(
                                    Icons.broken_image_outlined,
                                    size: 40.r,
                                    color: colors.onSurfaceVariant,
                                  ),
                            )
                          : showRemoteImage
                          ? CachedNetworkImage(
                              imageUrl: imageUrl,
                              key: ValueKey<String>(imageUrl),
                              fit: BoxFit.cover,
                              fadeInDuration: const Duration(milliseconds: 180),
                              placeholder:
                                  (BuildContext imageContext, String url) =>
                                      Center(
                                        child: SizedBox.square(
                                          dimension: 26.r,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.4,
                                            color: colors.primary,
                                          ),
                                        ),
                                      ),
                              errorWidget:
                                  (
                                    BuildContext imageContext,
                                    String url,
                                    Object error,
                                  ) => Icon(
                                    Icons.broken_image_outlined,
                                    size: 40.r,
                                    color: colors.onSurfaceVariant,
                                  ),
                            )
                          : Icon(
                              Icons.person_outline_rounded,
                              key: const ValueKey<String>('emptyProfilePhoto'),
                              size: 48.r,
                              color: colors.onPrimaryContainer,
                            ),
                    ),
                    PositionedDirectional(
                      end: 2.r,
                      bottom: 2.r,
                      child: Container(
                        width: 34.r,
                        height: 34.r,
                        decoration: BoxDecoration(
                          color: canPickImage
                              ? colors.primary
                              : colors.surfaceContainerHigh,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.surface, width: 3.r),
                        ),
                        child: Icon(
                          Icons.camera_alt_outlined,
                          size: 17.r,
                          color: canPickImage
                              ? colors.onPrimary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (isLoading)
                      Positioned.fill(
                        child: ColoredBox(
                          color: colors.scrim.withValues(alpha: 0.48),
                          child: Center(
                            child: SizedBox.square(
                              dimension: 26.r,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: colors.onPrimary,
                                semanticsLabel: 'Preparing profile photo',
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 4.h),
        TextButton.icon(
          onPressed: canPickImage ? openImagePicker : null,
          icon: Icon(
            showImage ? Icons.edit_outlined : Icons.add_a_photo_outlined,
            size: 18.r,
          ),
          label: Text(
            isLoading
                ? 'Preparing photo'
                : showImage
                ? 'Edit photo'
                : 'Add photo',
          ),
        ),
        if (!showImage)
          Text(
            'Optional',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
      ],
    );
  }
}
