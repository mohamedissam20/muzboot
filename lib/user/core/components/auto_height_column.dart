import 'package:material_ui/material_ui.dart';

/// Widget that automatically measures and returns the total height of its children
typedef OnHeightMeasured = void Function(double height);

class AutoHeightColumn extends StatefulWidget {
  final List<Widget> children;
  final OnHeightMeasured onHeightMeasured;
  final Color? backgroundColor;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final CrossAxisAlignment crossAxisAlignment;

  const AutoHeightColumn({
    super.key,
    required this.children,
    required this.onHeightMeasured,
    this.backgroundColor,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.min,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  @override
  State<AutoHeightColumn> createState() => _AutoHeightColumnState();
}

class _AutoHeightColumnState extends State<AutoHeightColumn> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureHeight());
  }

  void _measureHeight() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final height = renderBox.size.height;
    widget.onHeightMeasured(height);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: widget.backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        mainAxisAlignment: widget.mainAxisAlignment,
        mainAxisSize: widget.mainAxisSize,
        crossAxisAlignment: widget.crossAxisAlignment,
        children: widget.children,
      ),
    );
  }
}

