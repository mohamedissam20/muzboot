import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';

class FreeDraggableController {
  VoidCallback? _show;
  VoidCallback? _hideLeft;
  VoidCallback? _hideRight;

  void show() => _show?.call();
  void hideLeft() => _hideLeft?.call();
  void hideRight() => _hideRight?.call();

  void _dispose() {
    _show = null;
    _hideLeft = null;
    _hideRight = null;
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
  State<FreeDraggableContainer> createState() => _FreeDraggableContainerState();
}

class _FreeDraggableContainerState extends State<FreeDraggableContainer> {
  late Offset _position;
  bool _isDragging = false;
  final double _containerWidth = 280.w;
  final double _snapHandleWidth = 35.w; // The piece that remains visible

  @override
  void initState() {
    super.initState();
    _position = widget.initialPosition;
    _registerController();
  }

  void _registerController() {
    if (widget.controller != null) {
      widget.controller!._show = () {
        setState(() {
          _position = Offset(20.w, _position.dy);
        });
      };
      widget.controller!._hideLeft = () {
        setState(() {
          _position = Offset(
            -(_containerWidth - _snapHandleWidth),
            _position.dy,
          );
        });
      };
      widget.controller!._hideRight = () {
        final screenWidth = MediaQuery.of(context).size.width;
        setState(() {
          _position = Offset(screenWidth - _snapHandleWidth, _position.dy);
        });
      };
    }
  }

  @override
  void dispose() {
    widget.controller?._dispose();
    super.dispose();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _position += details.delta;
      _isDragging = true;
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Snapping trigger: if more than 60% of the container is dragged off-screen
    final double snapOffScreenThreshold = _containerWidth * 0.6;

    double newX = _position.dx;
    double newY = _position.dy.clamp(0.0, screenHeight - 100.h);

    // Snap to left edge: if the left edge is pushed way past 0 (negative width)
    if (_position.dx < -snapOffScreenThreshold) {
      newX = -(_containerWidth - _snapHandleWidth);
    }
    // Snap to right edge: if the right edge is pushed way past screenWidth (positive width)
    else if (_position.dx + _containerWidth >
        screenWidth + snapOffScreenThreshold) {
      newX = screenWidth - _snapHandleWidth;
    }
    // Keep it where it is if dropped on screen
    else {
      newX = _position.dx.clamp(0.0, screenWidth - _containerWidth);
    }

    setState(() {
      _position = Offset(newX, newY);
      _isDragging = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isLeftSnapped = _position.dx < 0;
    final bool isRightSnapped = _position.dx + _containerWidth > screenWidth;

    return AnimatedPositioned(
      duration: _isDragging ? Duration.zero : const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onPanUpdate: _handleDragUpdate,
        onPanEnd: _handleDragEnd,
        child: Container(
          width: _containerWidth,
          decoration: BoxDecoration(
            color: ColorManager.themeSameColor(
              context: context,
            ).withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(
              color: ColorManager.appMainColor(
                context: context,
              ).withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                if (isRightSnapped)
                  _buildSidebarHandle(
                    Icons.chevron_left_rounded,
                    onTap: () {
                      setState(() {
                        _position = Offset(
                          screenWidth - _containerWidth - 20.w,
                          _position.dy,
                        );
                      });
                    },
                  ),

                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(16.r),
                    child: Opacity(
                      opacity: (isLeftSnapped || isRightSnapped) ? 0.3 : 1.0,
                      child: widget.child,
                    ),
                  ),
                ),

                if (isLeftSnapped)
                  _buildSidebarHandle(
                    Icons.chevron_right_rounded,
                    onTap: () {
                      setState(() {
                        _position = Offset(20.w, _position.dy);
                      });
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarHandle(IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: _snapHandleWidth,
        decoration: BoxDecoration(
          color: ColorManager.appMainColor(
            context: context,
          ).withValues(alpha: 0.1),
          borderRadius: BorderRadius.horizontal(
            left: Radius.circular(24.r),
            right: Radius.circular(24.r),
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          color: ColorManager.appMainColor(context: context),
          size: 29.r,
        ),
      ),
    );
  }
}
