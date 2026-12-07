/// Shared custom painters and visual emblems for the Editorial Sanctuary UI.
library;

import 'package:flutter/material.dart';

/// Hexagonal metallic lantern medal used on Home, Journey, and Milestone sheets.
class NoorHexLanternMedalPainter extends CustomPainter {
  const NoorHexLanternMedalPainter({
    this.locked = false,
    this.isNext = false,
  });

  final bool locked;
  final bool isNext;

  Path _roundedHex(Size size, double inset, double cornerRadius) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rx = (size.width / 2) - inset;
    final ry = (size.height / 2) - inset;

    final pts = <Offset>[
      Offset(cx, cy - ry),
      Offset(cx + rx * 0.92, cy - ry * 0.48),
      Offset(cx + rx * 0.92, cy + ry * 0.48),
      Offset(cx, cy + ry),
      Offset(cx - rx * 0.92, cy + ry * 0.48),
      Offset(cx - rx * 0.92, cy - ry * 0.48),
    ];

    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final prev = pts[(i - 1 + pts.length) % pts.length];
      final curr = pts[i];
      final next = pts[(i + 1) % pts.length];

      final v1 = prev - curr;
      final v2 = next - curr;
      final p1 = curr + v1 / v1.distance * cornerRadius;
      final p2 = curr + v2 / v2.distance * cornerRadius;

      if (i == 0) {
        path.moveTo(p1.dx, p1.dy);
      } else {
        path.lineTo(p1.dx, p1.dy);
      }
      path.quadraticBezierTo(curr.dx, curr.dy, p2.dx, p2.dy);
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const baseSize = Size(74, 82);
    canvas.save();
    canvas.scale(size.width / baseSize.width, size.height / baseSize.height);

    final outerPath = _roundedHex(baseSize, 2, 9);
    final innerPath = _roundedHex(baseSize, 9, 6);

    final outerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: locked
            ? const [Color(0xFFD8DBD6), Color(0xFFAEB2AC), Color(0xFFC5C9C3)]
            : isNext
                ? const [Color(0xFFFCE28A), Color(0xFFC88719), Color(0xFFF0B941)]
                : const [Color(0xFFAEE25B), Color(0xFF538A1F), Color(0xFF82BA3B)],
      ).createShader(Offset.zero & baseSize);
    canvas.drawPath(outerPath, outerPaint);

    final innerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: locked
            ? const [Color(0xFF8E928C), Color(0xFF7A7E78)]
            : isNext
                ? const [Color(0xFF231C11), Color(0xFF332818)]
                : const [Color(0xFF132216), Color(0xFF1F3624)],
      ).createShader(Offset.zero & baseSize);
    canvas.drawPath(innerPath, innerPaint);

    final innerBorder = Paint()
      ..color = Colors.white.withValues(alpha: locked ? 0.24 : 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(innerPath, innerBorder);

    final cx = baseSize.width / 2;
    final cy = baseSize.height / 2 + 2;
    final silverPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: locked
            ? const [Color(0xFFDDE0DC), Color(0xFFB5B8B3)]
            : const [Color(0xFFC2C4C8), Color(0xFF7B7D81)],
      ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: 34, height: 48));

    final ringPaint = Paint()
      ..color = locked ? const Color(0xFFD0D3CE) : const Color(0xFFB5B7BB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy - 17), width: 12, height: 12),
      3.14,
      3.14,
      false,
      ringPaint,
    );

    final roof = Path()
      ..moveTo(cx - 12, cy - 10)
      ..lineTo(cx + 12, cy - 10)
      ..lineTo(cx + 7, cy - 16)
      ..lineTo(cx - 7, cy - 16)
      ..close();
    canvas.drawPath(roof, silverPaint);

    final body = Path()
      ..moveTo(cx - 10, cy - 9)
      ..lineTo(cx + 10, cy - 9)
      ..lineTo(cx + 8, cy + 12)
      ..lineTo(cx - 8, cy + 12)
      ..close();
    canvas.drawPath(body, silverPaint);

    final glass = Path()
      ..moveTo(cx - 6.5, cy - 6)
      ..lineTo(cx + 6.5, cy - 6)
      ..lineTo(cx + 5, cy + 9)
      ..lineTo(cx - 5, cy + 9)
      ..close();
    canvas.drawPath(
      glass,
      Paint()..color = locked ? const Color(0xFF81857F) : const Color(0xFF1F2023),
    );

    final flame = Path()
      ..moveTo(cx, cy - 3)
      ..lineTo(cx + 3.6, cy + 2)
      ..lineTo(cx, cy + 7)
      ..lineTo(cx - 3.6, cy + 2)
      ..close();
    canvas.drawPath(
      flame,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: locked
              ? const [Color(0xFFD6CBA5), Color(0xFFB2A67F)]
              : const [Color(0xFFE0CC8A), Color(0xFFA88F4A)],
        ).createShader(Rect.fromCenter(center: Offset(cx, cy + 2), width: 8, height: 10)),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + 14.5), width: 22, height: 4),
        const Radius.circular(1.5),
      ),
      silverPaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant NoorHexLanternMedalPainter oldDelegate) =>
      oldDelegate.locked != locked || oldDelegate.isNext != isNext;
}

/// Soft sage & hijab/girl avatar illustration for the top navigation & profile.
class NoorGirlAvatarPainter extends CustomPainter {
  const NoorGirlAvatarPainter({this.isSister = true});

  final bool isSister;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE6F0D4), Color(0xFFCDE1AD)],
        ).createShader(Offset.zero & size),
    );

    if (isSister) {
      final hijabOuter = Path()
        ..moveTo(cx - w * 0.34, h * 0.96)
        ..quadraticBezierTo(cx - w * 0.35, h * 0.22, cx, h * 0.16)
        ..quadraticBezierTo(cx + w * 0.35, h * 0.22, cx + w * 0.34, h * 0.96)
        ..close();
      canvas.drawPath(hijabOuter, Paint()..color = const Color(0xFF4F7A28));

      final drape = Path()
        ..moveTo(cx - w * 0.28, h * 0.96)
        ..quadraticBezierTo(cx, h * 0.70, cx + w * 0.28, h * 0.96)
        ..close();
      canvas.drawPath(drape, Paint()..color = const Color(0xFF3E631E));
    } else {
      // Brother shoulders / thobe
      final shoulders = Path()
        ..moveTo(cx - w * 0.34, h * 0.98)
        ..quadraticBezierTo(cx - w * 0.30, h * 0.72, cx, h * 0.70)
        ..quadraticBezierTo(cx + w * 0.30, h * 0.72, cx + w * 0.34, h * 0.98)
        ..close();
      canvas.drawPath(shoulders, Paint()..color = const Color(0xFF3E631E));
    }

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.45),
        width: w * 0.36,
        height: h * 0.40,
      ),
      Paint()..color = const Color(0xFFF3D2BA),
    );

    if (!isSister) {
      // Kufi cap
      final kufi = Path()
        ..moveTo(cx - w * 0.18, h * 0.34)
        ..quadraticBezierTo(cx - w * 0.18, h * 0.18, cx, h * 0.18)
        ..quadraticBezierTo(cx + w * 0.18, h * 0.18, cx + w * 0.18, h * 0.34)
        ..close();
      canvas.drawPath(kufi, Paint()..color = const Color(0xFFF7F7F2));
      canvas.drawLine(
        Offset(cx - w * 0.17, h * 0.33),
        Offset(cx + w * 0.17, h * 0.33),
        Paint()
          ..color = const Color(0xFF71AD00)
          ..strokeWidth = 1.6,
      );
    }

    final blushPaint = Paint()..color = const Color(0x40E27D72);
    canvas.drawCircle(Offset(cx - w * 0.11, h * 0.49), w * 0.045, blushPaint);
    canvas.drawCircle(Offset(cx + w * 0.11, h * 0.49), w * 0.045, blushPaint);

    final eyePaint = Paint()..color = const Color(0xFF242622);
    canvas.drawCircle(Offset(cx - w * 0.075, h * 0.44), w * 0.025, eyePaint);
    canvas.drawCircle(Offset(cx + w * 0.075, h * 0.44), w * 0.025, eyePaint);

    final smilePaint = Paint()
      ..color = const Color(0xFF8C4A42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.51),
        width: w * 0.12,
        height: h * 0.08,
      ),
      0.15,
      2.84,
      false,
      smilePaint,
    );
  }

  @override
  bool shouldRepaint(covariant NoorGirlAvatarPainter oldDelegate) =>
      oldDelegate.isSister != isSister;
}

/// Islamic pointed arch + 8-point geometric star crest for Sahaba Cards.
class NoorSahabaArchCrestPainter extends CustomPainter {
  const NoorSahabaArchCrestPainter({
    required this.unlocked,
    required this.accentColor,
  });

  final bool unlocked;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final arch = Path()
      ..moveTo(w * 0.14, h * 0.94)
      ..lineTo(w * 0.14, h * 0.42)
      ..quadraticBezierTo(w * 0.14, h * 0.14, cx, h * 0.06)
      ..quadraticBezierTo(w * 0.86, h * 0.14, w * 0.86, h * 0.42)
      ..lineTo(w * 0.86, h * 0.94)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: unlocked
            ? const [Color(0xFF2F3B2B), Color(0xFF1B2318)]
            : const [Color(0xFFF3F5EF), Color(0xFFE7EBE1)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(arch, fillPaint);

    final borderPaint = Paint()
      ..color = unlocked
          ? accentColor.withValues(alpha: 0.72)
          : const Color(0xFFCBD2C3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawPath(arch, borderPaint);

    final motifPaint = Paint()
      ..color = unlocked
          ? accentColor.withValues(alpha: 0.22)
          : const Color(0xFF9EA697).withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final starCenter = Offset(cx, h * 0.54);
    canvas.drawRect(
      Rect.fromCenter(center: starCenter, width: w * 0.40, height: w * 0.40),
      motifPaint,
    );
    canvas.save();
    canvas.translate(starCenter.dx, starCenter.dy);
    canvas.rotate(0.785398);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: w * 0.40, height: w * 0.40),
      motifPaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant NoorSahabaArchCrestPainter oldDelegate) =>
      oldDelegate.unlocked != unlocked ||
      oldDelegate.accentColor != accentColor;
}

/// Returns a distinct symbolic icon and accent color for each Sahaba Card order.
({IconData icon, Color tint}) sahabaCardEmblem(int order) {
  const emblems = [
    (icon: Icons.wb_twilight_rounded, tint: Color(0xFFE6C567)),
    (icon: Icons.balance_rounded, tint: Color(0xFF8EC22D)),
    (icon: Icons.auto_awesome_rounded, tint: Color(0xFF7FD1B9)),
    (icon: Icons.menu_book_rounded, tint: Color(0xFFA7DA4B)),
    (icon: Icons.favorite_rounded, tint: Color(0xFFE69FA2)),
    (icon: Icons.mosque_rounded, tint: Color(0xFF95CE78)),
    (icon: Icons.shield_rounded, tint: Color(0xFF8EB8E5)),
    (icon: Icons.nights_stay_rounded, tint: Color(0xFFC5B4E3)),
    (icon: Icons.explore_rounded, tint: Color(0xFFE0B46B)),
    (icon: Icons.spa_rounded, tint: Color(0xFF7BC8A4)),
    (icon: Icons.volunteer_activism_rounded, tint: Color(0xFFE29B78)),
    (icon: Icons.light_mode_rounded, tint: Color(0xFFE6CE6A)),
    (icon: Icons.star_rounded, tint: Color(0xFF9AD45A)),
    (icon: Icons.workspace_premium_rounded, tint: Color(0xFFD9BE71)),
    (icon: Icons.eco_rounded, tint: Color(0xFF73C48F)),
  ];
  return emblems[(order - 1).clamp(0, emblems.length - 1)];
}
