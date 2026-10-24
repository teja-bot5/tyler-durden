import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays its child out at full height but reports [overlap] less, so the next
/// item in a list paints over its bottom edge, like paper on a stack.
class Overlap extends SingleChildRenderObjectWidget {
  const Overlap({super.key, required this.overlap, super.child});

  final double overlap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderOverlap(overlap);

  @override
  void updateRenderObject(BuildContext context, RenderOverlap renderObject) {
    renderObject.overlap = overlap;
  }
}

class RenderOverlap extends RenderProxyBox {
  RenderOverlap(this._overlap);

  double _overlap;
  set overlap(double value) {
    if (value == _overlap) return;
    _overlap = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(
      constraints.loosen().copyWith(minWidth: constraints.minWidth),
      parentUsesSize: true,
    );
    final h = (child.size.height - _overlap).clamp(0.0, double.infinity);
    size = constraints.constrain(Size(child.size.width, h));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final s = child!.getDryLayout(constraints.loosen());
    return constraints.constrain(Size(s.width, s.height - _overlap));
  }
}
