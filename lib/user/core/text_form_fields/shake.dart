import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';

const int shakeDurationInMilliseconds = 400;

class ShakeWidget extends StatefulWidget {
  final Widget child;
  final bool shake;
  final double shakeOffset;
  final double shakeCount;
  final Duration duration;

  const ShakeWidget({
    super.key,
    required this.child,
    required this.shake,
    this.shakeOffset = 5,
    this.shakeCount = 3,
    this.duration = const Duration(milliseconds: shakeDurationInMilliseconds),
  });

  @override
  ShakeWidgetState createState() => ShakeWidgetState();
}

class ShakeWidgetState extends State<ShakeWidget> with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> offsetAnimation;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    offsetAnimation = Tween(
      begin: 0.0,
      end: widget.shakeOffset,
    ).chain(CurveTween(curve: ShakeCurve(count: widget.shakeCount))).animate(controller)
      ..addListener(() {
        setState(() {});
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          controller.reset();
        }
      });
  }

  @override
  void didUpdateWidget(ShakeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shake && !controller.isAnimating) {
      controller.forward();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(offsetAnimation.value, 0),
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