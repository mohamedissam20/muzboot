import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';

const int shakeDurationInMilliseconds = 400;

class ShakeWidget extends StatefulWidget {
  final Widget child;
  final bool shake;
  final int? shakeRevision;
  final double shakeOffset;
  final double shakeCount;
  final Duration duration;

  const ShakeWidget({
    super.key,
    required this.child,
    this.shake = false,
    this.shakeRevision,
    this.shakeOffset = 5,
    this.shakeCount = 3,
    this.duration = const Duration(milliseconds: shakeDurationInMilliseconds),
  });

  @override
  ShakeWidgetState createState() => ShakeWidgetState();
}

class ShakeWidgetState extends State<ShakeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  late Animation<double> offsetAnimation;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(duration: widget.duration, vsync: this);

    offsetAnimation = createOffsetAnimation();
    controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        controller.reset();
      }
    });
    if (widget.shake) controller.forward();
  }

  Animation<double> createOffsetAnimation() {
    return Tween<double>(begin: 0, end: widget.shakeOffset)
        .chain(CurveTween(curve: ShakeCurve(count: widget.shakeCount)))
        .animate(controller);
  }

  @override
  void didUpdateWidget(ShakeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) {
      controller.duration = widget.duration;
    }
    if (widget.shakeOffset != oldWidget.shakeOffset ||
        widget.shakeCount != oldWidget.shakeCount) {
      offsetAnimation = createOffsetAnimation();
    }
    final int? currentShakeRevision = widget.shakeRevision;
    final bool shouldShake = currentShakeRevision != null
        ? currentShakeRevision > (oldWidget.shakeRevision ?? 0)
        : widget.shake && !oldWidget.shake;
    if (shouldShake) {
      controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: offsetAnimation,
      builder: (BuildContext animationContext, Widget? child) {
        return Transform.translate(
          offset: Offset(offsetAnimation.value, 0),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class ShakeCurve extends Curve {
  final double count;

  const ShakeCurve({this.count = 3});

  @override
  double transformInternal(double t) {
    return sin(count * 2 * pi * t);
  }
}
