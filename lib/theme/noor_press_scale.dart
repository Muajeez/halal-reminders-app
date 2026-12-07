/// Reusable tactile press-scale wrapper (`0.97` scale on tap down, `120ms`
/// `Curves.easeOut`) that never interferes with child gesture detectors.
library;

import 'package:flutter/widgets.dart';

class NoorPressScale extends StatefulWidget {
  const NoorPressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.97,
    this.duration = const Duration(milliseconds: 120),
    this.enabled = true,
  });

  final Widget child;
  final double pressedScale;
  final Duration duration;
  final bool enabled;

  @override
  State<NoorPressScale> createState() => _NoorPressScaleState();
}

class _NoorPressScaleState extends State<NoorPressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: widget.duration,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
