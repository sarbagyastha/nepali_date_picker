// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// A square with a [shape] that morphs with an Expressive spring when it
/// changes.
class const MorphingShape({
  required final RoundedPolygon shape,
  required final Color color,
  required final double size,
  required final Widget child,
  super.key,
}) extends StatefulWidget {
  @override
  State<MorphingShape> createState() => _MorphingShapeState();
}

class _MorphingShapeState extends State<MorphingShape>
    with SingleTickerProviderStateMixin {
  // Unbounded, because the spring overshoots.
  late final _controller = AnimationController.unbounded(vsync: this, value: 1);
  late ShapeBorder _begin = _end;

  ShapeBorder get _end => MaterialShapeBorder(shape: widget.shape);

  ShapeBorder _borderTo(ShapeBorder end) =>
      ShapeBorder.lerp(_begin, end, _controller.value)!;

  @override
  void didUpdateWidget(MorphingShape oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shape == oldWidget.shape) return;

    _begin = _borderTo(MaterialShapeBorder(shape: oldWidget.shape));
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.animateWith(
        SpringSimulation(
          Springs.expressiveDefaultSpatial,
          0,
          1,
          0,
          snapToEnd: true,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => DecoratedBox(
        decoration: ShapeDecoration(
          color: widget.color,
          shape: _borderTo(_end),
        ),
        child: child,
      ),
      child: SizedBox.square(
        dimension: widget.size,
        child: Center(child: widget.child),
      ),
    );
  }
}
