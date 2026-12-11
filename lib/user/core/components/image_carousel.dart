import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class ImageCarousel extends StatefulWidget {
  final List<String> images;
  final double? dimension;

  const ImageCarousel({super.key, required this.images, this.dimension});

  @override
  State<ImageCarousel> createState() => ImageCarouselState();
}

class ImageCarouselState extends State<ImageCarousel> {
  late final PageController pageController;
  int selectedImage = 0;
  bool showArrows = true;
  Timer? hideTimer;

  @override
  void initState() {
    super.initState();
    pageController = PageController();
    resetHideTimer();
  }

  @override
  void didUpdateWidget(covariant ImageCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (listEquals(oldWidget.images, widget.images)) return;

    showArrows = true;
    if (widget.images.isEmpty || selectedImage >= widget.images.length) {
      selectedImage = 0;
      if (pageController.hasClients) pageController.jumpToPage(0);
    }
    resetHideTimer();
  }

  @override
  void dispose() {
    hideTimer?.cancel();
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double dimension =
        widget.dimension ?? MediaQuery.sizeOf(context).height * 0.48;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return SizedBox.square(
      dimension: dimension,
      child: widget.images.isEmpty
          ? ColoredBox(
              color: colorScheme.surfaceContainerHighest,
              child: Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: 32.r,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  onTap: showNavigationControls,
                  child: PageView.builder(
                    controller: pageController,
                    itemCount: widget.images.length,
                    onPageChanged: handlePageChanged,
                    itemBuilder: (BuildContext context, int imageIndex) {
                      return CachedNetworkImage(
                        imageUrl: widget.images[imageIndex],
                        fit: BoxFit.cover,
                        placeholder: (BuildContext context, String imageUrl) =>
                            Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2.r,
                                color: colorScheme.primary,
                              ),
                            ),
                        errorWidget:
                            (
                              BuildContext context,
                              String imageUrl,
                              Object error,
                            ) => Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                size: 28.r,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                      );
                    },
                  ),
                ),
                if (widget.images.length > 1) ...[
                  Positioned(
                    left: 8.r,
                    right: 8.r,
                    top: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      ignoring: !showArrows,
                      child: AnimatedOpacity(
                        opacity: showArrows ? 1 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            buildArrowButton(
                              context: context,
                              icon: Icons.chevron_left_rounded,
                              tooltip: 'Previous image',
                              isVisible: selectedImage > 0,
                              onPressed: () => goToPage(selectedImage - 1),
                            ),
                            buildArrowButton(
                              context: context,
                              icon: Icons.chevron_right_rounded,
                              tooltip: 'Next image',
                              isVisible:
                                  selectedImage < widget.images.length - 1,
                              onPressed: () => goToPage(selectedImage + 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 10.r,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(widget.images.length, (
                        int imageIndex,
                      ) {
                        final bool isSelected = imageIndex == selectedImage;
                        return Semantics(
                          label:
                              'Image ${imageIndex + 1} of ${widget.images.length}',
                          selected: isSelected,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: EdgeInsets.symmetric(horizontal: 3.r),
                            height: 6.r,
                            width: isSelected ? 18.r : 6.r,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colorScheme.primary
                                  : colorScheme.onSurface.withValues(
                                      alpha: 0.35,
                                    ),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget buildArrowButton({
    required BuildContext context,
    required IconData icon,
    required String tooltip,
    required bool isVisible,
    required VoidCallback onPressed,
  }) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return AnimatedOpacity(
      opacity: isVisible ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: IgnorePointer(
        ignoring: !isVisible,
        child: IconButton(
          tooltip: tooltip,
          onPressed: () {
            onPressed();
            showNavigationControls();
          },
          style: IconButton.styleFrom(
            backgroundColor: colorScheme.surface.withValues(alpha: 0.9),
            foregroundColor: colorScheme.onSurface,
            fixedSize: Size(42.r, 42.r),
            shape: const CircleBorder(),
          ),
          icon: Icon(icon, size: 28.r),
        ),
      ),
    );
  }

  void handlePageChanged(int imageIndex) {
    setState(() => selectedImage = imageIndex);
    showNavigationControls();
  }

  void showNavigationControls() {
    if (!mounted) return;
    if (!showArrows) setState(() => showArrows = true);
    resetHideTimer();
  }

  void resetHideTimer() {
    hideTimer?.cancel();
    if (widget.images.length <= 1) return;

    hideTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => showArrows = false);
    });
  }

  void goToPage(int imageIndex) {
    if (!pageController.hasClients) return;
    pageController.animateToPage(
      imageIndex,
      duration: const Duration(milliseconds: 400),
      curve: Curves.decelerate,
    );
  }
}
