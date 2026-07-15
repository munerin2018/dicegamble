// =============================================================
// dice_painter.dart
// サイコロ1個の描画担当（CustomPainter）。
//   ・角丸の白いサイコロ
//   ・目の数に応じた黒い点（pip）の配置
// ロジックは持たず「描くだけ」に徹しています。
// =============================================================

import 'package:flutter/material.dart';

class DicePainter extends CustomPainter {
  final int value; // 出目（1〜6）

  DicePainter({required this.value});

  // 各目の点の位置（0〜1の割合座標）。サイコロの定番配置。
  static const Map<int, List<List<double>>> _pips = {
    1: [
      [0.5, 0.5]
    ],
    2: [
      [0.28, 0.28],
      [0.72, 0.72]
    ],
    3: [
      [0.28, 0.28],
      [0.5, 0.5],
      [0.72, 0.72]
    ],
    4: [
      [0.28, 0.28],
      [0.72, 0.28],
      [0.28, 0.72],
      [0.72, 0.72]
    ],
    5: [
      [0.28, 0.28],
      [0.72, 0.28],
      [0.5, 0.5],
      [0.28, 0.72],
      [0.72, 0.72]
    ],
    6: [
      [0.28, 0.25],
      [0.72, 0.25],
      [0.28, 0.5],
      [0.72, 0.5],
      [0.28, 0.75],
      [0.72, 0.75]
    ],
  };

  @override
  void paint(Canvas canvas, Size size) {
    // サイコロ本体（白い角丸四角）
    final body = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.18),
    );
    canvas.drawRRect(body, Paint()..color = Colors.white);
    canvas.drawRRect(
      body,
      Paint()
        ..color = Colors.black26
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // 目（点）を描く
    final pipPaint = Paint()..color = const Color(0xFF222222);
    final radius = size.width * 0.09;
    final pips = _pips[value] ?? const [];
    for (final p in pips) {
      canvas.drawCircle(
        Offset(p[0] * size.width, p[1] * size.height),
        radius,
        pipPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant DicePainter oldDelegate) =>
      oldDelegate.value != value;
}
