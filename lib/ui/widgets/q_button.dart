import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Types of QButtons with their own styles
enum QButtonType {
  standard,
  mainMenu,
  round,
  toolbar,
}

/// A button worthy of a QQue program
class QButton extends StatefulWidget {
  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;
  final QButtonType type;
  final bool toggleable;
  final bool toggled;
  final ValueChanged<bool>? onToggled;

  const QButton({
    super.key,
    this.label,
    this.child,
    required this.onPressed,
    this.type = QButtonType.standard,
    this.toggleable = false,
    this.toggled = false,
    this.onToggled,
  }) : assert(
          label != null || child != null,
          'Provide either a label or a child widget for QButton.',
        );

  const QButton.mainMenu({
    super.key,
    this.label,
    this.child,
    required this.onPressed,
    this.toggleable = false,
    this.toggled = false,
    this.onToggled,
  })  : type = QButtonType.mainMenu,
        assert(
          label != null || child != null,
          'Provide either a label or a child widget for QButton.',
        );

  const QButton.round({
    super.key,
    this.label,
    this.child,
    required this.onPressed,
    this.toggleable = false,
    this.toggled = false,
    this.onToggled,
  })  : type = QButtonType.round,
        assert(
          label != null || child != null,
          'Provide either a label or a child widget for QButton.',
        );

  const QButton.toolbar({
    super.key,
    this.label,
    this.child,
    required this.onPressed,
    this.toggleable = false,
    this.toggled = false,
    this.onToggled,
  })  : type = QButtonType.toolbar,
        assert(
          label != null || child != null,
          'Provide either a label or a child widget for QButton.',
        );

  @override
  State<QButton> createState() => _QButtonState();
}

class _QButtonState extends State<QButton> {
  bool _isHovered = false;
  bool _isPressed = false;
  late bool _isToggled;

  @override
  void initState() {
    super.initState();
    _isToggled = widget.toggled;
  }

  @override
  void didUpdateWidget(covariant QButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.toggled != widget.toggled) {
      _isToggled = widget.toggled;
    }
  }

  void _handleTap() {
    if (widget.onPressed == null && !widget.toggleable) return;

    if (widget.toggleable) {
      setState(() {
        _isToggled = !_isToggled;
      });
      widget.onToggled?.call(_isToggled);
    }
    widget.onPressed?.call();
  }

  _QButtonSpec _spec() {
    switch (widget.type) {
      case QButtonType.standard:
        return const _QButtonSpec(
          baseColor: QColors.accent,
          borderWidth: 1,
          borderRadius: 12,
          padding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          fontSize: 18,
          fontWeight: FontWeight.bold,
          hasDropShadow: true,
        );
      case QButtonType.mainMenu:
        return const _QButtonSpec(
          baseColor: QColors.accent2,
          borderWidth: 2,
          borderRadius: 9,
          padding: EdgeInsets.symmetric(vertical: 15, horizontal: 30),
          fontSize: 28,
          fontWeight: FontWeight.bold,
          hasDropShadow: true,
        );
      case QButtonType.round:
        return const _QButtonSpec(
          baseColor: QColors.accent3,
          borderWidth: 1,
          borderRadius: 999,
          padding: EdgeInsets.zero,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          hasDropShadow: true,
          minSize: Size(45, 45),
        );
      case QButtonType.toolbar:
        return const _QButtonSpec(
          baseColor: Colors.transparent,
          borderWidth: 0,
          borderRadius: 5,
          padding: EdgeInsets.symmetric(vertical: 5, horizontal: 15),
          fontSize: 16,
          fontWeight: FontWeight.normal,
          hasDropShadow: false,
        );
    }
  }

  Color _backgroundColor(_QButtonSpec spec) {
    if (widget.type == QButtonType.toolbar) {
      if (_isToggled) {
        if (_isPressed) return QColors.derive(QColors.window, -0.30);
        if (_isHovered) return QColors.derive(QColors.window, -0.20);
        return QColors.derive(QColors.window, -0.15);
      }
      if (_isPressed) return QColors.derive(QColors.window, -0.20);
      if (_isHovered) return QColors.derive(QColors.window, -0.10);
      return Colors.transparent;
    }

    if (_isPressed) return QColors.derive(spec.baseColor, -0.35);
    if (_isToggled) {
      return QColors.derive(spec.baseColor, _isHovered ? -0.25 : -0.30);
    }
    if (_isHovered) return QColors.derive(spec.baseColor, 0.20);
    return spec.baseColor;
  }

  _InnerShadowSpec? _innerShadow() {
    if (widget.type == QButtonType.toolbar) {
      if (_isToggled && _isPressed) {
        return const _InnerShadowSpec(
          color: Color.fromRGBO(0, 0, 0, 0.5),
          blurRadius: 10,
          offset: Offset(0, -1),
        );
      }
      if (_isPressed) {
        return const _InnerShadowSpec(
          color: Color.fromRGBO(0, 0, 0, 0.4),
          blurRadius: 10,
          offset: Offset(0, -1),
        );
      }
      if (_isToggled) {
        return const _InnerShadowSpec(
          color: Color.fromRGBO(0, 0, 0, 0.2),
          blurRadius: 10,
          offset: Offset(0, -1),
        );
      }
      return null;
    }

    if (_isPressed) {
      return const _InnerShadowSpec(
        color: Color.fromRGBO(0, 0, 0, 0.5),
        blurRadius: 20,
        offset: Offset(0, -1),
      );
    }
    if (_isToggled) {
      return const _InnerShadowSpec(
        color: Color.fromRGBO(0, 0, 0, 0.5),
        blurRadius: 15,
        offset: Offset(0, -1),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null || widget.toggleable;
    final spec = _spec();
    final innerShadow = _innerShadow();
    final showDropShadow = spec.hasDropShadow && innerShadow == null;

    final borderColor = _isToggled ? QColors.toggledBorder : QColors.border;
    final textColor = _isToggled ? QColors.toggledBorder : QColors.text;

    final textStyle = TextStyle(
      fontSize: spec.fontSize,
      fontWeight: spec.fontWeight,
      color: textColor,
    );

    final content = widget.child ??
        Text(
          widget.label!,
          style: textStyle,
          textAlign: TextAlign.center,
        );

    final innerRadius = (spec.borderRadius - spec.borderWidth).clamp(0.0, 999.0);

    Widget button = Container(
      constraints: spec.minSize != null
          ? BoxConstraints(
              minWidth: spec.minSize!.width,
              minHeight: spec.minSize!.height,
            )
          : null,
      decoration: BoxDecoration(
        color: _backgroundColor(spec),
        borderRadius: BorderRadius.circular(spec.borderRadius),
        border: spec.borderWidth > 0
            ? Border.all(color: borderColor, width: spec.borderWidth)
            : null,
        boxShadow: showDropShadow
            ? const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.4),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: innerShadow != null
            ? _InnerShadowPainter(
                borderRadius: innerRadius,
                inset: spec.borderWidth,
                color: innerShadow.color,
                blurRadius: innerShadow.blurRadius,
                offset: innerShadow.offset,
              )
            : null,
        child: Padding(
          padding: spec.padding,
          child: Center(
            widthFactor: 1.0,
            heightFactor: 1.0,
            child: DefaultTextStyle.merge(
              style: textStyle,
              child: IconTheme.merge(
                data: IconThemeData(color: textColor, size: spec.fontSize),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );

    if (!enabled) {
      button = Opacity(opacity: 0.5, child: button);
    }

    return Semantics(
      button: true,
      enabled: enabled,
      toggled: widget.toggleable ? _isToggled : null,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: enabled ? (_) => setState(() => _isHovered = true) : null,
        onExit: enabled
            ? (_) => setState(() {
                  _isHovered = false;
                  _isPressed = false;
                })
            : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _isPressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _isPressed = false) : null,
          onTapCancel:
              enabled ? () => setState(() => _isPressed = false) : null,
          onTap: enabled ? _handleTap : null,
          child: button,
        ),
      ),
    );
  }
}

class _QButtonSpec {
  final Color baseColor;
  final double borderWidth;
  final double borderRadius;
  final EdgeInsets padding;
  final double fontSize;
  final FontWeight fontWeight;
  final bool hasDropShadow;
  final Size? minSize;

  const _QButtonSpec({
    required this.baseColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.padding,
    required this.fontSize,
    required this.fontWeight,
    required this.hasDropShadow,
    this.minSize,
  });
}

class _InnerShadowSpec {
  final Color color;
  final double blurRadius;
  final Offset offset;

  const _InnerShadowSpec({
    required this.color,
    required this.blurRadius,
    required this.offset,
  });
}

class _InnerShadowPainter extends CustomPainter {
  final double borderRadius;
  final double inset;
  final Color color;
  final double blurRadius;
  final Offset offset;

  const _InnerShadowPainter({
    required this.borderRadius,
    required this.inset,
    required this.color,
    required this.blurRadius,
    required this.offset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(inset);
    if (rect.isEmpty) return;
    final clampedRadius = borderRadius.clamp(0.0, rect.shortestSide / 2);
    final rrect =
        RRect.fromRectAndRadius(rect, Radius.circular(clampedRadius));

    canvas.save();
    canvas.clipRRect(rrect);

    final spread = blurRadius * 2 + 20;
    final outerRect = rect.inflate(spread);
    final shadowPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outerRect)
      ..addRRect(rrect.shift(offset));

    final paint = Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurRadius * 0.45);

    canvas.drawPath(shadowPath, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _InnerShadowPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.inset != inset ||
        oldDelegate.color != color ||
        oldDelegate.blurRadius != blurRadius ||
        oldDelegate.offset != offset;
  }
}
