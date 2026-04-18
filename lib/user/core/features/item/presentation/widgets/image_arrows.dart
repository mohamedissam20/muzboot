import 'package:flutter/material.dart';
import 'dart:async';

import 'package:shopping/user/core/utils/color_manager.dart';

class ProductImageNavigator extends StatefulWidget {
  final PageController controller;
  final int totalImages;
  final Function(int) onImageSelected;

  const ProductImageNavigator({
    super.key,
    required this.controller,
    required this.totalImages,
    required this.onImageSelected,
  });

  @override
  State<ProductImageNavigator> createState() => _ProductImageNavigatorState();
}

class _ProductImageNavigatorState extends State<ProductImageNavigator> {
  int selectedImage = 0;
  bool showArrows = true;
  Timer? hideTimer;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_pageListener);
    _resetHideTimer();
  }

  void _pageListener() {
    final page = widget.controller.page?.round() ?? 0;
    if (page != selectedImage) {
      setState(() => selectedImage = page);
      widget.onImageSelected(page);
      _resetHideTimer();
    }
  }

  void _resetHideTimer() {
    setState(() => showArrows = true);
    hideTimer?.cancel();
    hideTimer = Timer(Duration(seconds: 2), () {
      setState(() => showArrows = false);
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_pageListener);
    hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _resetHideTimer, // لو لمس الصورة ترجع الأسهم تظهر
      onPanDown: (_) => _resetHideTimer(), // لو بدأ يسحب الصورة
      child: Stack(
        children: [
          // Arrows
          Align(
            alignment: Alignment.center,
            child: Row(
              children: [
                _buildAnimatedArrow(
                  visible: showArrows && selectedImage != 0,
                  icon: Icons.chevron_left_rounded,
                  onPressed: () => _goToPage(selectedImage - 1),
                ),
                Spacer(),
                _buildAnimatedArrow(
                  visible:
                      showArrows && selectedImage != widget.totalImages - 1,
                  icon: Icons.chevron_right_rounded,
                  onPressed: () => _goToPage(selectedImage + 1),
                ),
              ],
            ),
          ),

          // Dot indicators
          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.totalImages, (index) {
                final isActive = index == selectedImage;
                return AnimatedContainer(
                  duration: Duration(milliseconds: 250),
                  margin: EdgeInsets.symmetric(horizontal: 3),
                  height: 6,
                  width: isActive ? 18 : 6,
                  decoration: BoxDecoration(
                    color: isActive
                        ? ColorManager.themeReverseColor(context: context)
                        : Colors.grey.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedArrow({
    required bool visible,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: Duration(milliseconds: 250),
      child: InkWell(
        onTap: () {
          onPressed();
          _resetHideTimer();
        },
        borderRadius: BorderRadius.circular(50),
        child: Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: ColorManager.grey(context: context),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 28,
            color: ColorManager.themeSameColor(context: context),
          ),
        ),
      ),
    );
  }

  void _goToPage(int page) {
    widget.controller.animateToPage(
      page,
      duration: Duration(milliseconds: 400),
      curve: Curves.decelerate,
    );
  }
}
