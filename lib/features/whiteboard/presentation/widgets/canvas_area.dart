
import 'package:flutter/material.dart';
import 'package:flutter_painter_v2/flutter_painter.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../controllers/whiteboard_controller.dart';

class CanvasArea extends StatelessWidget {
  const CanvasArea({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();
    return Container(
      color: ctrl.boardColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background layout (grid / lines / dots)
          _BoardBackground(layout: ctrl.boardLayout, boardColor: ctrl.boardColor),

          // Main painter canvas
          FlutterPainter(controller: ctrl.painterController),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Board background painter
// ─────────────────────────────────────────────────────────────────────────────

class _BoardBackground extends StatelessWidget {
  final BoardLayout layout;
  final Color boardColor;

  const _BoardBackground({required this.layout, required this.boardColor});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BackgroundPainter(layout: layout, boardColor: boardColor),
      size: Size.infinite,
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  final BoardLayout layout;
  final Color boardColor;

  _BackgroundPainter({required this.layout, required this.boardColor});

  @override
  void paint(Canvas canvas, Size size) {
    final isDark = boardColor.computeLuminance() < 0.5;
    final lineColor = isDark
        ? Colors.white.withOpacity(0.12)
        : Colors.black.withOpacity(0.08);

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    switch (layout) {
      case BoardLayout.plain:
        break;

      case BoardLayout.lined:
        _drawHorizontalLines(canvas, size, paint, 40);
        break;

      case BoardLayout.narrowRuled:
        _drawHorizontalLines(canvas, size, paint, 24);
        break;

      case BoardLayout.twoLines:
        _drawDoubleLines(canvas, size, paint, 60);
        break;

      case BoardLayout.nineLines:
        _drawHorizontalLines(canvas, size, paint, size.height / 9);
        break;

      case BoardLayout.grid:
        _drawHorizontalLines(canvas, size, paint, 40);
        _drawVerticalLines(canvas, size, paint, 40);
        break;

      case BoardLayout.dots:
        _drawDots(canvas, size, paint, 40);
        break;

      case BoardLayout.isometric:
        _drawIsometric(canvas, size, paint, 40);
        break;

      case BoardLayout.binary:
        _drawBinaryDots(canvas, size, paint, 40);
        break;
    }
  }

  void _drawHorizontalLines(Canvas c, Size s, Paint p, double gap) {
    for (double y = gap; y < s.height; y += gap) {
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
  }

  void _drawVerticalLines(Canvas c, Size s, Paint p, double gap) {
    for (double x = gap; x < s.width; x += gap) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
  }

  void _drawDoubleLines(Canvas c, Size s, Paint p, double gap) {
    for (double y = gap; y < s.height; y += gap) {
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
      c.drawLine(Offset(0, y + 14), Offset(s.width, y + 14), p);
    }
  }

  void _drawDots(Canvas c, Size s, Paint p, double gap) {
    p.style = PaintingStyle.fill;
    for (double x = gap; x < s.width; x += gap) {
      for (double y = gap; y < s.height; y += gap) {
        c.drawCircle(Offset(x, y), 1.5, p);
      }
    }
  }

  void _drawIsometric(Canvas c, Size s, Paint p, double gap) {
    // Horizontal lines
    _drawHorizontalLines(c, s, p, gap);
    // 60° diagonal lines
    final diag = gap * 1.1547; // gap / sin(60°)
    for (double x = -s.height; x < s.width + s.height; x += diag) {
      c.drawLine(Offset(x, 0), Offset(x + s.height, s.height), p);
    }
    for (double x = -s.height; x < s.width + s.height; x += diag) {
      c.drawLine(Offset(x + s.height, 0), Offset(x, s.height), p);
    }
  }

  void _drawBinaryDots(Canvas c, Size s, Paint p, double gap) {
    p.style = PaintingStyle.fill;
    bool fill = true;
    for (double x = gap; x < s.width; x += gap) {
      for (double y = gap; y < s.height; y += gap) {
        if (fill) c.drawCircle(Offset(x, y), 2, p);
        fill = !fill;
      }
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) =>
      old.layout != layout || old.boardColor != boardColor;
}