import 'package:material_ui/material_ui.dart';

class AutoHeightColumn extends StatefulWidget {
  final List<Widget> children;
  final void Function(double height) onHeightMeasured;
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
  State<AutoHeightColumn> createState() => AutoHeightColumnState();
}

class AutoHeightColumnState extends State<AutoHeightColumn> {
  double? lastMeasuredHeight;
  bool measurementScheduled = false;

  @override
  void initState() {
    super.initState();
    scheduleHeightMeasurement();
  }

  @override
  void didUpdateWidget(covariant AutoHeightColumn oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.onHeightMeasured != widget.onHeightMeasured) {
      lastMeasuredHeight = null;
      scheduleHeightMeasurement();
    }
  }

  void scheduleHeightMeasurement() {
    if (measurementScheduled) return;
    measurementScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((Duration timeStamp) {
      measurementScheduled = false;
      if (!mounted) return;

      final RenderObject? renderObject = context.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.hasSize) return;

      final double measuredHeight = renderObject.size.height;
      if (lastMeasuredHeight == measuredHeight) return;

      lastMeasuredHeight = measuredHeight;
      widget.onHeightMeasured(measuredHeight);
    });
  }

  bool handleSizeChanged(SizeChangedLayoutNotification notification) {
    scheduleHeightMeasurement();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<SizeChangedLayoutNotification>(
      onNotification: handleSizeChanged,
      child: Container(
        color:
            widget.backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
        child: SizeChangedLayoutNotifier(
          child: Column(
            mainAxisAlignment: widget.mainAxisAlignment,
            mainAxisSize: widget.mainAxisSize,
            crossAxisAlignment: widget.crossAxisAlignment,
            children: widget.children,
          ),
        ),
      ),
    );
  }
}
