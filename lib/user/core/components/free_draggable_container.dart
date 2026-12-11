import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FreeDraggableController {
  VoidCallback? showAction;
  VoidCallback? hideLeftAction;
  VoidCallback? hideRightAction;
  Object? attachmentKey;

  void show() => showAction?.call();

  void hideLeft() => hideLeftAction?.call();

  void hideRight() => hideRightAction?.call();

  void attach({
    required Object key,
    required VoidCallback show,
    required VoidCallback hideLeft,
    required VoidCallback hideRight,
  }) {
    attachmentKey = key;
    showAction = show;
    hideLeftAction = hideLeft;
    hideRightAction = hideRight;
  }

  void detach(Object key) {
    if (!identical(attachmentKey, key)) return;

    attachmentKey = null;
    showAction = null;
    hideLeftAction = null;
    hideRightAction = null;
  }
}

class FreeDraggableContainer extends StatefulWidget {
  final Widget child;
  final Offset initialPosition;
  final FreeDraggableController? controller;

  const FreeDraggableContainer({
    super.key,
    required this.child,
    this.initialPosition = const Offset(20, 150),
    this.controller,
  });

  @override
  State<FreeDraggableContainer> createState() => FreeDraggableContainerState();
}

class FreeDraggableContainerState extends State<FreeDraggableContainer> {
  final Object attachmentKey = Object();
  late Offset position;
  bool isDragging = false;

  double get panelWidth {
    final double screenWidth = MediaQuery.of(context).size.width;
    return math.min(280.w, screenWidth).toDouble();
  }

  double get handleWidth => math.min(48.w, panelWidth).toDouble();

  @override
  void initState() {
    super.initState();
    position = widget.initialPosition;
    registerController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    position = clampPosition(position);
  }

  @override
  void didUpdateWidget(covariant FreeDraggableContainer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach(attachmentKey);
      registerController();
    }

    if (oldWidget.initialPosition != widget.initialPosition) {
      position = clampPosition(widget.initialPosition);
    }
  }

  void registerController() {
    widget.controller?.attach(
      key: attachmentKey,
      show: showPanel,
      hideLeft: hidePanelLeft,
      hideRight: hidePanelRight,
    );
  }

  void showPanel() {
    if (!mounted) return;
    setState(() {
      position = clampPosition(Offset(20.w, position.dy));
    });
  }

  void hidePanelLeft() {
    if (!mounted) return;
    setState(() {
      position = clampPosition(
        Offset(-(panelWidth - handleWidth), position.dy),
      );
    });
  }

  void hidePanelRight() {
    if (!mounted) return;
    final double screenWidth = MediaQuery.of(context).size.width;
    setState(() {
      position = clampPosition(Offset(screenWidth - handleWidth, position.dy));
    });
  }

  Offset clampPosition(Offset nextPosition) {
    final Size screenSize = MediaQuery.of(context).size;
    final double minimumX = -(panelWidth - handleWidth);
    final double maximumX = screenSize.width - handleWidth;
    final double maximumY = math.max(0.0, screenSize.height - 100.h).toDouble();

    return Offset(
      nextPosition.dx.clamp(minimumX, maximumX).toDouble(),
      nextPosition.dy.clamp(0.0, maximumY).toDouble(),
    );
  }

  void handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      position = clampPosition(position + details.delta);
      isDragging = true;
    });
  }

  void handleDragEnd(DragEndDetails details) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double threshold = panelWidth * 0.6;
    double nextX = position.dx;

    if (position.dx < -threshold) {
      nextX = -(panelWidth - handleWidth);
    } else if (position.dx + panelWidth > screenWidth + threshold) {
      nextX = screenWidth - handleWidth;
    } else {
      nextX = position.dx.clamp(0.0, screenWidth - panelWidth).toDouble();
    }

    setState(() {
      position = clampPosition(Offset(nextX, position.dy));
      isDragging = false;
    });
  }

  void showPanelFromLeft() {
    setState(() {
      position = clampPosition(Offset(20.w, position.dy));
    });
  }

  void showPanelFromRight() {
    final double screenWidth = MediaQuery.of(context).size.width;
    setState(() {
      position = clampPosition(
        Offset(screenWidth - panelWidth - 20.w, position.dy),
      );
    });
  }

  Widget buildSidebarHandle({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.horizontal(
            left: Radius.circular(24.r),
            right: Radius.circular(24.r),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.horizontal(
              left: Radius.circular(24.r),
              right: Radius.circular(24.r),
            ),
            child: SizedBox(
              width: handleWidth,
              height: 48.h,
              child: Icon(icon, color: colors.onPrimaryContainer, size: 28.r),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    widget.controller?.detach(attachmentKey);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isLeftSnapped = position.dx < 0;
    final bool isRightSnapped = position.dx + panelWidth > screenWidth;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final BorderRadius borderRadius = BorderRadius.circular(24.r);

    return AnimatedPositioned(
      duration: isDragging ? Duration.zero : const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      left: position.dx,
      top: position.dy,
      child: GestureDetector(
        onPanUpdate: handleDragUpdate,
        onPanEnd: handleDragEnd,
        child: Material(
          color: colors.surface.withValues(alpha: 0.96),
          borderRadius: borderRadius,
          elevation: 8,
          shadowColor: colors.shadow.withValues(alpha: 0.2),
          clipBehavior: Clip.antiAlias,
          child: Container(
            width: panelWidth,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  if (isRightSnapped)
                    buildSidebarHandle(
                      icon: Icons.chevron_left_rounded,
                      label: 'Show panel',
                      onTap: showPanelFromRight,
                    ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(16.r),
                      child: IgnorePointer(
                        ignoring: isLeftSnapped || isRightSnapped,
                        child: ExcludeSemantics(
                          excluding: isLeftSnapped || isRightSnapped,
                          child: Opacity(
                            opacity: isLeftSnapped || isRightSnapped ? 0 : 1,
                            child: widget.child,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isLeftSnapped)
                    buildSidebarHandle(
                      icon: Icons.chevron_right_rounded,
                      label: 'Show panel',
                      onTap: showPanelFromLeft,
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
