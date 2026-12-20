import 'package:flutter/material.dart';

const ink = Color(0xff123e3a),
    paper = Color(0xfff8f5eb),
    gold = Color(0xfff9bd54),
    teal = Color(0xff087263);

/// Senaryonun vektör kapağı. Ağ bağlantısı veya resim dosyası gerektirmez.
class CampusArt extends CustomPainter {
  const CampusArt();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 340, size.height / 200);
    const mint = Color(0xff9dd8bf),
        shade = Color(0xff22665b),
        coral = Color(0xffd96d45);
    final p = Paint();
    void box(double x, double y, double w, double h, Color c) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), p..color = c);
    void disk(double x, double y, double radius, Color c) =>
        canvas.drawCircle(Offset(x, y), radius, p..color = c);
    void triangle(double x, double y, double w, double h, Color c) =>
        canvas.drawPath(
          Path()
            ..moveTo(x - w, y)
            ..lineTo(x, y - h)
            ..lineTo(x + w, y)
            ..close(),
          p..color = c,
        );
    box(0, 0, 340, 200, ink);
    disk(238, 73, 48, gold);
    for (final star in const [
      Offset(40, 42),
      Offset(119, 23),
      Offset(292, 29),
      Offset(74, 74),
      Offset(207, 15),
    ]) {
      box(star.dx - 3, star.dy, 7, 1, paper);
      box(star.dx, star.dy - 3, 1, 7, paper);
    }
    for (int i = 0; i < 9; i++) {
      disk(40 * i.toDouble(), 139 - (i % 3) * 10, 44, shade);
    }
    box(0, 147, 340, 53, shade);
    box(63, 114, 214, 41, mint);
    box(58, 108, 224, 7, coral);
    for (int i = 0; i < 12; i++) {
      box(72 + 17.0 * i, 122, 7, 20, ink);
    }
    box(145, 68, 50, 57, paper);
    box(141, 65, 58, 5, coral);
    triangle(170, 65, 30, 30, coral);
    box(169, 20, 2, 20, paper);
    box(171, 20, 16, 9, gold);
    disk(170, 88, 13, ink);
    disk(170, 88, 11, gold);
    box(169, 80, 2, 9, ink);
    box(169, 87, 7, 2, ink);
    box(115, 118, 110, 39, paper);
    triangle(170, 120, 62, 21, coral);
    triangle(170, 116, 40, 13, gold);
    box(127, 124, 86, 31, ink);
    for (int i = 0; i < 6; i++) {
      box(124 + 17.0 * i, 123, 7, 35, paper);
    }
    box(162, 139, 16, 18, gold);
    disk(170, 139, 8, gold);
    for (int i = 0; i < 3; i++) {
      box(113 - i * 5.0, 156 + i * 5.0, 114 + i * 10.0, 4, paper);
    }
    for (final x in [27.0, 54.0, 88.0, 256.0, 289.0, 318.0]) {
      final top = x % 2 == 0 ? 89.0 : 66.0;
      box(x - 2, 127, 4, 44, ink);
      triangle(x, 148, 17, 148 - top, ink);
      triangle(x - 3, 140, 10, 130 - top, teal);
    }
    triangle(170, 224, 63, 69, mint);
    box(0, 183, 110, 2, mint);
    box(230, 183, 110, 2, mint);
  }

  @override
  bool shouldRepaint(CampusArt oldDelegate) => false;
}
