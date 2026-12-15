import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// Observes the pointer without joining the child's gesture arena.
class PhotoTreePressable extends StatefulWidget {
  const PhotoTreePressable({required this.child, super.key});
  final Widget child;

  @override
  State<PhotoTreePressable> createState() => _PhotoTreePressableState();
}

class _PhotoTreePressableState extends State<PhotoTreePressable>
    with SingleTickerProviderStateMixin {
  late final _scale = AnimationController.unbounded(vsync: this, value: 1);
  int? _pointer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pointer = null;
      _scale.value = 1;
    }
  }

  void _release(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _scale.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 600, damping: 40),
        _scale.value,
        1,
        0,
        snapToEnd: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: MediaQuery.disableAnimationsOf(context)
        ? null
        : (event) {
            if (_pointer != null) return;
            _pointer = event.pointer;
            _scale.value = .96;
          },
    onPointerUp: _release,
    onPointerCancel: _release,
    child: AnimatedBuilder(
      animation: _scale,
      builder: (_, child) => Transform.scale(
        scale: _scale.value,
        transformHitTests: false,
        child: child,
      ),
      child: widget.child,
    ),
  );

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }
}

/// App-owned drag and return rules. Flutter supplies input, frames and drawing;
/// this component contains no Android or device-brand behavior.
class DragSpring extends StatefulWidget {
  const DragSpring({
    required this.child,
    this.maxOffset = const Offset(96, 96),
    this.spring = const SpringDescription(mass: 1, stiffness: 180, damping: 28),
    super.key,
  });

  final Widget child;
  final Offset maxOffset;
  final SpringDescription spring;

  @override
  State<DragSpring> createState() => _DragSpringState();
}

class _DragSpringState extends State<DragSpring>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _x;
  late final AnimationController _y;
  late final Listenable _position;
  bool _acceptInput = true;

  @override
  void initState() {
    super.initState();
    _x = AnimationController.unbounded(vsync: this);
    _y = AnimationController.unbounded(vsync: this);
    _position = Listenable.merge([_x, _y]);
    WidgetsBinding.instance.addObserver(this);
  }

  void _stop() {
    _x.stop();
    _y.stop();
  }

  void _drag(DragUpdateDetails details) {
    if (!_acceptInput) return;
    _x.value = (_x.value + details.delta.dx)
        .clamp(-widget.maxOffset.dx, widget.maxOffset.dx)
        .toDouble();
    _y.value = (_y.value + details.delta.dy)
        .clamp(-widget.maxOffset.dy, widget.maxOffset.dy)
        .toDouble();
  }

  void _returnToOrigin([Offset velocity = Offset.zero]) {
    if (!_acceptInput) return;
    // Return from the displayed position. A fresh touch stops both simulations
    // before any drag threshold, so taking over never resets to the origin.
    if (_x.value != 0) {
      _x.animateWith(
        SpringSimulation(
          widget.spring,
          _x.value,
          0,
          velocity.dx.clamp(-1800.0, 1800.0),
          snapToEnd: true,
        ),
      );
    }
    if (_y.value != 0) {
      _y.animateWith(
        SpringSimulation(
          widget.spring,
          _y.value,
          0,
          velocity.dy.clamp(-1800.0, 1800.0),
          snapToEnd: true,
        ),
      );
    }
  }

  @override
  void didUpdateWidget(DragSpring oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.maxOffset != oldWidget.maxOffset) {
      // A rotated or resized sample must remain reachable inside its surface.
      _stop();
      _x.value = _x.value
          .clamp(-widget.maxOffset.dx, widget.maxOffset.dx)
          .toDouble();
      _y.value = _y.value
          .clamp(-widget.maxOffset.dy, widget.maxOffset.dy)
          .toDouble();
      _returnToOrigin();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _acceptInput = state == AppLifecycleState.resumed;
    if (!_acceptInput) {
      _stop();
      _x.value = 0;
      _y.value = 0;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _x.dispose();
    _y.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _position,
        builder: (context, child) => Transform.translate(
          offset: Offset(_x.value, _y.value),
          child: child,
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanDown: (_) => _stop(),
          onPanUpdate: _drag,
          onPanEnd: (details) =>
              _returnToOrigin(details.velocity.pixelsPerSecond),
          onPanCancel: _returnToOrigin,
          child: widget.child,
        ),
      ),
    );
  }
}
