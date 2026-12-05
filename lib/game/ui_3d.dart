import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'game_config.dart';
import 'pixel_sprites.dart';

/// Tactile 3D press micro-interaction wrapper.
/// Uses a translucent [Listener] so child [InkWell] and buttons receive taps
/// cleanly without gesture arena conflicts.
class PressDepth3D extends StatefulWidget {
  const PressDepth3D({
    super.key,
    required this.child,
    this.pressedScale = 0.965,
    this.pressedOffsetY = 2.0,
    this.enabled = true,
  });

  final Widget child;
  final double pressedScale;
  final double pressedOffsetY;
  final bool enabled;

  @override
  State<PressDepth3D> createState() => _PressDepth3DState();
}

class _PressDepth3DState extends State<PressDepth3D> {
  bool _pressed = false;

  void _setPressed(bool next) {
    if (!widget.enabled || _pressed == next) return;
    setState(() => _pressed = next);
  }

  @override
  Widget build(BuildContext context) {
    final bool disableAnim = MediaQuery.disableAnimationsOf(context);
    if (disableAnim || !widget.enabled) {
      return widget.child;
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 95),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(
          0.0,
          _pressed ? widget.pressedOffsetY : 0.0,
          0.0,
        ),
        child: AnimatedScale(
          scale: _pressed ? widget.pressedScale : 1.0,
          duration: const Duration(milliseconds: 95),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Elevated 3D card surface with top inner specular bevel, layered depth shadow,
/// and subtle satin gradient.
class DimensionalCard3D extends StatelessWidget {
  const DimensionalCard3D({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20.0,
    this.topColor = Colors.white,
    this.bottomColor = const Color(0xFFF8FBFF),
    this.borderColor,
    this.borderWidth = 1.3,
    this.lipColor = const Color(0x220F2744),
    this.glowColor,
    this.elevationOffset = 4.0,
    this.maxWidth,
    this.graphicsQuality = GraphicsQuality.high,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color topColor;
  final Color bottomColor;
  final Color? borderColor;
  final double borderWidth;
  final Color lipColor;
  final Color? glowColor;
  final double elevationOffset;
  final double? maxWidth;
  final GraphicsQuality graphicsQuality;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);
    final bool simplified = graphicsQuality == GraphicsQuality.low;

    final Widget card = Container(
      width: maxWidth != null ? double.infinity : null,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[topColor, bottomColor],
        ),
        borderRadius: radius,
        border: Border.all(
          color: borderColor ?? GameColors.panelBorder.withValues(alpha: 0.14),
          width: borderWidth,
        ),
        boxShadow: simplified
            ? <BoxShadow>[
                BoxShadow(
                  color: lipColor,
                  blurRadius: 10,
                  offset: Offset(0, elevationOffset),
                ),
              ]
            : <BoxShadow>[
                BoxShadow(
                  color: lipColor,
                  offset: Offset(0, elevationOffset),
                ),
                BoxShadow(
                  color: glowColor ?? const Color(0x1E0F2744),
                  blurRadius: 24,
                  offset: Offset(0, elevationOffset + 8),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(math.max(0.0, borderRadius - 1.0)),
        child: Stack(
          children: [
            if (!simplified)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 2,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[
                          Colors.white.withValues(alpha: 0.25),
                          Colors.white.withValues(alpha: 0.92),
                          Colors.white.withValues(alpha: 0.25),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: padding,
              child: child,
            ),
          ],
        ),
      ),
    );

    if (maxWidth != null) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth!),
        child: card,
      );
    }
    return card;
  }
}

/// 3D metallic Rank Badge emblem with subtle perspective tilt, soft aura,
/// and periodic diagonal specular sheen sweep.
class AnimatedRankBadge3D extends StatefulWidget {
  const AnimatedRankBadge3D({
    super.key,
    required this.badge,
    required this.size,
    this.locked = false,
    this.enableGlow = true,
    this.phaseOffset = 0.0,
  });

  final RankBadge badge;
  final double size;
  final bool locked;
  final bool enableGlow;
  final double phaseOffset;

  @override
  State<AnimatedRankBadge3D> createState() => _AnimatedRankBadge3DState();
}

class _AnimatedRankBadge3DState extends State<AnimatedRankBadge3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool disableAnim = MediaQuery.disableAnimationsOf(context);
    if (disableAnim || widget.locked) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedRankBadge3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool disableAnim = MediaQuery.disableAnimationsOf(context);
    if (disableAnim || widget.locked) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool disableAnim = MediaQuery.disableAnimationsOf(context);
    if (disableAnim || widget.locked) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: RankBadgePainter(
            badge: widget.badge,
            locked: widget.locked,
          ),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        final double raw = (_controller.value + widget.phaseOffset) % 1.0;
        final double angle = raw * math.pi * 2.0;
        final double tiltY = math.sin(angle) * 0.24;
        final double tiltX = math.cos(angle * 0.5) * 0.08;
        final double glowPulse = 0.5 + 0.5 * math.sin(angle);
        final double shine =
            raw < 0.36 ? (raw / 0.36).clamp(0.0, 1.0) : -1.0;

        final Matrix4 matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.0022)
          ..rotateY(tiltY)
          ..rotateX(tiltX);

        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.enableGlow)
                Container(
                  width: widget.size * 0.86,
                  height: widget.size * 0.86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: widget.badge.category.primaryColor.withValues(
                          alpha: 0.16 + glowPulse * 0.16,
                        ),
                        blurRadius: widget.size * 0.32,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              Transform(
                alignment: Alignment.center,
                transform: matrix,
                child: SizedBox(
                  width: widget.size,
                  height: widget.size,
                  child: CustomPaint(
                    painter: RankBadgePainter(
                      badge: widget.badge,
                      locked: widget.locked,
                      shineProgress: shine,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Custom 3D tactile toggle switch replacing flat platform switches.
class TactileSwitch3D extends StatelessWidget {
  const TactileSwitch3D({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor = const Color(0xFF0284C7),
    this.activeGlowColor = const Color(0xFF38BDF8),
    this.inactiveColor = const Color(0xFFCBD5E1),
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;
  final Color activeGlowColor;
  final Color inactiveColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final bool disableAnim = MediaQuery.disableAnimationsOf(context);
    final Duration animDur =
        disableAnim ? Duration.zero : const Duration(milliseconds: 190);

    return Semantics(
      label: semanticLabel,
      toggled: value,
      button: true,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: AnimatedContainer(
            duration: animDur,
            curve: Curves.easeOutCubic,
            width: 54,
            height: 30,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: value
                    ? <Color>[activeGlowColor, activeColor]
                    : <Color>[const Color(0xFFE2E8F0), inactiveColor],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: value
                    ? activeColor.withValues(alpha: 0.9)
                    : const Color(0xFF94A3B8).withValues(alpha: 0.55),
                width: 1.2,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: value
                      ? activeColor.withValues(alpha: 0.30)
                      : const Color(0x180F2744),
                  blurRadius: value ? 10 : 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: AnimatedAlign(
              duration: animDur,
              curve: Curves.easeOutBack,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      Colors.white,
                      Color(0xFFF1F5F9),
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white,
                    width: 1.0,
                  ),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x360F2744),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: AnimatedContainer(
                  duration: animDur,
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value ? activeColor : const Color(0xFF94A3B8),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Smooth roll-up integer text counter.
class AnimatedMetricText extends StatelessWidget {
  const AnimatedMetricText({
    super.key,
    required this.value,
    required this.style,
    this.prefix = '',
    this.suffix = '',
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  final int value;
  final TextStyle style;
  final String prefix;
  final String suffix;
  final int maxLines;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    final bool disableAnim = MediaQuery.disableAnimationsOf(context);
    if (disableAnim) {
      return Text(
        '$prefix$value$suffix',
        maxLines: maxLines,
        overflow: overflow,
        style: style,
      );
    }
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(end: value.toDouble()),
      builder: (BuildContext context, double animVal, Widget? _) {
        return Text(
          '$prefix${animVal.round()}$suffix',
          maxLines: maxLines,
          overflow: overflow,
          style: style,
        );
      },
    );
  }
}

/// Smooth 3D entrance animation (fade + slight Y-rise + scale) that runs once
/// on mount and stays <= 260ms so modal transitions stay crisp.
class StaggeredEntrance3D extends StatefulWidget {
  const StaggeredEntrance3D({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.durationMs = 240,
    this.offsetY = 14.0,
    this.beginScale = 0.96,
  });

  final Widget child;
  final int delayMs;
  final int durationMs;
  final double offsetY;
  final double beginScale;

  @override
  State<StaggeredEntrance3D> createState() => _StaggeredEntrance3DState();
}

class _StaggeredEntrance3DState extends State<StaggeredEntrance3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.durationMs),
  );
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    _scheduled = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
      return;
    }
    if (widget.delayMs <= 0) {
      _controller.forward();
    } else {
      Future<void>.delayed(Duration(milliseconds: widget.delayMs), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeOutCubic.transform(_controller.value);
        final double dy = (1.0 - t) * widget.offsetY;
        final double scale =
            widget.beginScale + (1.0 - widget.beginScale) * t;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Lightweight ambient floating specular orbs backdrop for Store & Home screens.
class Ambient3DBackdrop extends StatefulWidget {
  const Ambient3DBackdrop({
    super.key,
    this.accentColor = const Color(0xFF38BDF8),
    this.secondaryColor = const Color(0xFFF59E0B),
    this.graphicsQuality = GraphicsQuality.high,
  });

  final Color accentColor;
  final Color secondaryColor;
  final GraphicsQuality graphicsQuality;

  @override
  State<Ambient3DBackdrop> createState() => _Ambient3DBackdropState();
}

class _Ambient3DBackdropState extends State<Ambient3DBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool disable = MediaQuery.disableAnimationsOf(context) ||
        widget.graphicsQuality == GraphicsQuality.low;
    if (disable) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant Ambient3DBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool disable = MediaQuery.disableAnimationsOf(context) ||
        widget.graphicsQuality == GraphicsQuality.low;
    if (disable) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) ||
        widget.graphicsQuality == GraphicsQuality.low) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _AmbientOrbsPainter(
            anim: _controller,
            accentColor: widget.accentColor,
            secondaryColor: widget.secondaryColor,
            orbCount: widget.graphicsQuality == GraphicsQuality.high ? 7 : 4,
          ),
        ),
      ),
    );
  }
}

class _AmbientOrbsPainter extends CustomPainter {
  const _AmbientOrbsPainter({
    required this.anim,
    required this.accentColor,
    required this.secondaryColor,
    required this.orbCount,
  }) : super(repaint: anim);

  final Animation<double> anim;
  final Color accentColor;
  final Color secondaryColor;
  final int orbCount;

  @override
  void paint(Canvas canvas, Size size) {
    final double phase = anim.value * math.pi * 2.0;
    for (int i = 0; i < orbCount; i++) {
      final double fx = ((i * 0.27 + 0.11) % 0.88) + 0.06;
      final double fy = ((i * 0.39 + 0.14) % 0.80) + 0.08;
      final double dx = math.sin(phase + i * 1.1) * 14.0;
      final double dy = math.cos(phase + i * 0.9) * 18.0;
      final Offset center = Offset(size.width * fx + dx, size.height * fy + dy);
      final double radius = 26.0 + (i % 3) * 18.0;
      final Color tint = i.isEven ? accentColor : secondaryColor;

      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              tint.withValues(alpha: 0.12),
              tint.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientOrbsPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor ||
      oldDelegate.secondaryColor != secondaryColor ||
      oldDelegate.orbCount != orbCount;
}
