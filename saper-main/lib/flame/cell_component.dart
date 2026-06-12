import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../models/cell.dart';
import 'board_palette.dart';

class CellComponent extends PositionComponent {
  CellComponent({
    required this.cell,
    required super.position,
    required double size,
    required this.textStyle,
    required this.palette,
  }) : super(size: Vector2.all(size));

  Cell cell;
  TextStyle textStyle;
  BoardPalette palette;

  void updateCell({
    required Cell nextCell,
    required double nextSize,
    required TextStyle nextTextStyle,
    required BoardPalette nextPalette,
  }) {
    cell = nextCell;
    size = Vector2.all(nextSize);
    textStyle = nextTextStyle;
    palette = nextPalette;
  }

  @override
  void render(Canvas canvas) {
    final rect = Offset.zero & Size(size.x, size.y);
    final radius = Radius.circular(size.x * 0.18);
    final rrect = RRect.fromRectAndRadius(rect.deflate(1), radius);
    final paint = Paint();
    if (cell.isOpen) {
      paint.color = palette.openColor;
    } else {
      final variant = ((cell.row * 5 + cell.column * 7) % 9) / 16;
      final start = Color.lerp(
        palette.closedStartColor,
        palette.closedEndColor,
        variant,
      )!;
      final end = Color.lerp(
        palette.closedEndColor,
        palette.closedStartColor,
        variant * 0.65,
      )!;
      paint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [start, end],
      ).createShader(rect);
    }
    canvas.drawRRect(rrect, paint);

    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = palette.borderColor;
    canvas.drawRRect(rrect, border);

    if (!cell.isOpen) {
      final shine = Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(size.x * 0.2, size.y * 0.22),
        Offset(size.x * 0.74, size.y * 0.22),
        shine,
      );
    }

    if (cell.isFlagged && !cell.isOpen) {
      _paintFlag(canvas);
      return;
    }
    if (!cell.isOpen) {
      return;
    }
    if (cell.hasMine) {
      _paintMine(canvas);
      return;
    }
    final label = _numberLabel;
    if (label == null) {
      return;
    }
    final painter = TextPainter(
      text: TextSpan(
        text: label.text,
        style: textStyle.copyWith(color: label.color),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.x);
    painter.paint(
      canvas,
      Offset((size.x - painter.width) / 2, (size.y - painter.height) / 2),
    );
  }

  _CellLabel? get _numberLabel {
    if (cell.adjacentMines > 0) {
      return _CellLabel(cell.adjacentMines.toString(), palette.textColor);
    }
    return null;
  }

  void _paintFlag(Canvas canvas) {
    final pole = Paint()
      ..color = palette.textColor.withValues(alpha: 0.82)
      ..strokeWidth = size.x * 0.08
      ..strokeCap = StrokeCap.round;
    final start = Offset(size.x * 0.38, size.y * 0.72);
    final top = Offset(size.x * 0.38, size.y * 0.24);
    canvas.drawLine(start, top, pole);

    final flag = Path()
      ..moveTo(size.x * 0.41, size.y * 0.25)
      ..lineTo(size.x * 0.74, size.y * 0.35)
      ..lineTo(size.x * 0.41, size.y * 0.48)
      ..close();
    canvas.drawPath(flag, Paint()..color = palette.flagColor);

    final base = Paint()
      ..color = palette.textColor.withValues(alpha: 0.5)
      ..strokeWidth = size.x * 0.06
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.x * 0.28, size.y * 0.75),
      Offset(size.x * 0.58, size.y * 0.75),
      base,
    );
  }

  void _paintMine(Canvas canvas) {
    final center = Offset(size.x / 2, size.y / 2);
    final spike = Paint()
      ..color = palette.mineColor.withValues(alpha: 0.72)
      ..strokeWidth = size.x * 0.06
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final angle = i * 0.785398;
      final inner = Offset(
        center.dx + size.x * 0.18 * math.cos(angle),
        center.dy + size.y * 0.18 * math.sin(angle),
      );
      final outer = Offset(
        center.dx + size.x * 0.31 * math.cos(angle),
        center.dy + size.y * 0.31 * math.sin(angle),
      );
      canvas.drawLine(inner, outer, spike);
    }
    canvas.drawCircle(center, size.x * 0.2, Paint()..color = palette.mineColor);
    canvas.drawCircle(
      Offset(size.x * 0.43, size.y * 0.42),
      size.x * 0.045,
      Paint()..color = Colors.white.withValues(alpha: 0.72),
    );
  }
}

class _CellLabel {
  const _CellLabel(this.text, this.color);

  final String text;
  final Color color;
}
