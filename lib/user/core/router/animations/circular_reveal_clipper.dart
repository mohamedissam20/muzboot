import 'dart:math';

import 'package:material_ui/material_ui.dart';

class CircularRevealClipper extends CustomClipper<Path> {
  final double revealPercent;

  CircularRevealClipper({required this.revealPercent});

  @override
  Path getClip(Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double maxRadius =
        sqrt(size.width * size.width + size.height * size.height) / 2;
    final double progress = revealPercent.clamp(0, 1).toDouble();
    final double radius = maxRadius * progress;

    return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(CircularRevealClipper oldClipper) {
    return oldClipper.revealPercent != revealPercent;
  }
}
