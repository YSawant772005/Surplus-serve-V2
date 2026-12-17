import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import './demo_data.dart';

class DemoMap extends StatefulWidget {
  const DemoMap({
    super.key,
    required this.donations,
    required this.role,
    required this.onDonationTap,
    this.selected,
  });

  final List<DemoDonation> donations;
  final DemoRole role;
  final void Function(DemoDonation) onDonationTap;
  final DemoDonation? selected;

  @override
  State<DemoMap> createState() => _DemoMapState();
}

class _DemoMapState extends State<DemoMap> {
  DemoDonation? _active;

  @override
  void didUpdateWidget(covariant DemoMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != null && widget.selected != oldWidget.selected) {
      _active = widget.selected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _active ?? widget.selected;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight.clamp(260.0, 520.0).toDouble();

        return Container(
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xFFF6F4EA),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFDCE6D8)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _CityMapPainter(),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: _Pill(
                  icon: Icons.podcasts,
                  label: 'LIVE DEMO MAP',
                  color: kPrimaryColor,
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE3E8DF)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _LegendDot(color: Color(0xFFF59E0B), label: 'Available'),
                      SizedBox(height: 6),
                      _LegendDot(color: Color(0xFF3B82F6), label: 'Accepted'),
                      SizedBox(height: 6),
                      _LegendDot(color: Color(0xFF22C55E), label: 'Delivered'),
                    ],
                  ),
                ),
              ),
              ...widget.donations.map((donation) {
                final pos = _pinPosition(donation, width, height);
                final isActive = active?.id == donation.id;
                final color = _statusColor(donation.status);
                return Positioned(
                  left: pos.dx - 22,
                  top: pos.dy - 22,
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _active = donation);
                      widget.onDonationTap(donation);
                    },
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 160),
                      scale: isActive ? 1.12 : 1.0,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              donation.emoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.35),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              if (active != null)
                _buildPopup(active, width, height),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPopup(DemoDonation donation, double width, double height) {
    final pos = _pinPosition(donation, width, height);
    const cardWidth = 230.0;
    final left = (pos.dx - cardWidth / 2).clamp(12.0, width - cardWidth - 12.0);
    final preferAbove = pos.dy > height * 0.45;
    final top = preferAbove ? (pos.dy - 150).clamp(52.0, height - 150.0) : (pos.dy + 36).clamp(52.0, height - 150.0);
    final hint = widget.role == DemoRole.donor
        ? 'Your donation is live'
        : 'Tap Accept in the list to claim this';

    return Positioned(
      left: left,
      top: top,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: cardWidth,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5EAE2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(donation.emoji, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      donation.foodName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: kTextPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _active = null),
                    child: const Icon(Icons.close, size: 16, color: kTextSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _InfoChip(label: donation.quantity),
                  _InfoChip(label: '${donation.distanceKm} km away'),
                  _InfoChip(label: donation.expiry),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _statusColor(donation.status),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _statusLabel(donation.status),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _statusColor(donation.status),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                hint,
                style: const TextStyle(
                  fontSize: 11,
                  color: kTextSecondary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Offset _pinPosition(DemoDonation donation, double width, double height) {
    final dx = (donation.x.clamp(0.08, 0.92)) * width;
    final dy = (donation.y.clamp(0.12, 0.88)) * height;
    return Offset(dx, dy);
  }

  Color _statusColor(DemoDonationStatus status) {
    switch (status) {
      case DemoDonationStatus.available:
        return const Color(0xFFF59E0B);
      case DemoDonationStatus.accepted:
        return const Color(0xFF3B82F6);
      case DemoDonationStatus.delivered:
        return const Color(0xFF22C55E);
    }
  }

  String _statusLabel(DemoDonationStatus status) {
    switch (status) {
      case DemoDonationStatus.available:
        return 'Available';
      case DemoDonationStatus.accepted:
        return 'Accepted';
      case DemoDonationStatus.delivered:
        return 'Delivered';
    }
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: kTextPrimary,
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6F1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: kTextSecondary,
        ),
      ),
    );
  }
}

class _CityMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFF6F4EA);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Soft district blocks.
    final blockPaint = Paint()..color = const Color(0xFFECE8D8);
    final blocks = <Rect>[
      Rect.fromLTWH(size.width * 0.05, size.height * 0.08, size.width * 0.22, size.height * 0.18),
      Rect.fromLTWH(size.width * 0.32, size.height * 0.10, size.width * 0.18, size.height * 0.16),
      Rect.fromLTWH(size.width * 0.58, size.height * 0.08, size.width * 0.30, size.height * 0.20),
      Rect.fromLTWH(size.width * 0.08, size.height * 0.62, size.width * 0.24, size.height * 0.22),
      Rect.fromLTWH(size.width * 0.62, size.height * 0.58, size.width * 0.26, size.height * 0.24),
      Rect.fromLTWH(size.width * 0.40, size.height * 0.68, size.width * 0.16, size.height * 0.14),
    ];
    for (final r in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(10)),
        blockPaint,
      );
    }

    // Parks.
    final parkPaint = Paint()..color = const Color(0xFFDCEFD8);
    final parkBorder = Paint()
      ..color = const Color(0xFFB9D7B3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final park in [
      Rect.fromLTWH(size.width * 0.10, size.height * 0.36, size.width * 0.18, size.height * 0.16),
      Rect.fromLTWH(size.width * 0.70, size.height * 0.34, size.width * 0.16, size.height * 0.14),
    ]) {
      final rr = RRect.fromRectAndRadius(park, const Radius.circular(14));
      canvas.drawRRect(rr, parkPaint);
      canvas.drawRRect(rr, parkBorder);
      _drawTree(canvas, Offset(park.left + park.width * 0.3, park.top + park.height * 0.5));
      _drawTree(canvas, Offset(park.left + park.width * 0.65, park.top + park.height * 0.45));
    }

    // Water strip.
    final waterPath = Path()
      ..moveTo(size.width * 0.78, 0)
      ..quadraticBezierTo(size.width * 0.72, size.height * 0.25, size.width * 0.82, size.height * 0.45)
      ..quadraticBezierTo(size.width * 0.90, size.height * 0.65, size.width * 0.80, size.height)
      ..lineTo(size.width * 0.92, size.height)
      ..quadraticBezierTo(size.width * 1.0, size.height * 0.68, size.width * 0.92, size.height * 0.45)
      ..quadraticBezierTo(size.width * 0.84, size.height * 0.22, size.width * 0.90, 0)
      ..close();
    canvas.drawPath(waterPath, Paint()..color = const Color(0xFFD7EBF5));
    canvas.drawPath(
      waterPath,
      Paint()
        ..color = const Color(0xFFB9D8E8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Roads (wide base then center line).
    final roadBase = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final roadCenter = Paint()
      ..color = const Color(0xFFD2D8D1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final roads = <Path>[
      Path()
        ..moveTo(-10, size.height * 0.32)
        ..quadraticBezierTo(size.width * 0.25, size.height * 0.28, size.width * 0.5, size.height * 0.34)
        ..quadraticBezierTo(size.width * 0.75, size.height * 0.40, size.width + 10, size.height * 0.30),
      Path()
        ..moveTo(-10, size.height * 0.72)
        ..quadraticBezierTo(size.width * 0.30, size.height * 0.68, size.width * 0.55, size.height * 0.74)
        ..quadraticBezierTo(size.width * 0.78, size.height * 0.80, size.width + 10, size.height * 0.70),
      Path()
        ..moveTo(size.width * 0.28, -10)
        ..quadraticBezierTo(size.width * 0.30, size.height * 0.25, size.width * 0.26, size.height * 0.5)
        ..quadraticBezierTo(size.width * 0.22, size.height * 0.75, size.width * 0.30, size.height + 10),
      Path()
        ..moveTo(size.width * 0.62, -10)
        ..quadraticBezierTo(size.width * 0.58, size.height * 0.25, size.width * 0.64, size.height * 0.52)
        ..quadraticBezierTo(size.width * 0.70, size.height * 0.78, size.width * 0.62, size.height + 10),
      Path()
        ..moveTo(size.width * 0.10, size.height * 0.52)
        ..lineTo(size.width * 0.78, size.height * 0.52),
    ];

    for (final road in roads) {
      canvas.drawPath(road, roadBase);
    }
    // Road edge tint.
    final roadEdge = Paint()
      ..color = const Color(0xFFE8ECE6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 30
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final road in roads) {
      canvas.drawPath(road, roadEdge);
    }
    for (final road in roads) {
      canvas.drawPath(road, roadBase);
      canvas.drawPath(road, roadCenter);
    }

    // Roundabout.
    final center = Offset(size.width * 0.46, size.height * 0.52);
    canvas.drawCircle(center, 28, Paint()..color = const Color(0xFFE8ECE6));
    canvas.drawCircle(center, 24, Paint()..color = Colors.white);
    canvas.drawCircle(center, 24, roadCenter);
    canvas.drawCircle(center, 10, Paint()..color = const Color(0xFFDCEFD8));
    canvas.drawCircle(
      center,
      10,
      Paint()
        ..color = const Color(0xFFB9D7B3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Subtle grid/block lines for a map feel.
    final gridPaint = Paint()
      ..color = const Color(0xFFDADFD6).withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (double x = size.width * 0.05; x < size.width; x += size.width * 0.12) {
      canvas.drawLine(Offset(x, size.height * 0.04), Offset(x, size.height * 0.96), gridPaint);
    }
    for (double y = size.height * 0.06; y < size.height; y += size.height * 0.14) {
      canvas.drawLine(Offset(size.width * 0.04, y), Offset(size.width * 0.96, y), gridPaint);
    }

    // Small location labels/landmarks for "city" feel.
    _drawLandmark(canvas, Offset(size.width * 0.16, size.height * 0.16), Icons.storefront, const Color(0xFF9AA89A));
    _drawLandmark(canvas, Offset(size.width * 0.54, size.height * 0.18), Icons.apartment, const Color(0xFF9AA89A));
    _drawLandmark(canvas, Offset(size.width * 0.18, size.height * 0.82), Icons.local_cafe, const Color(0xFF9AA89A));
    _drawLandmark(canvas, Offset(size.width * 0.72, size.height * 0.78), Icons.school, const Color(0xFF9AA89A));

    // Corner compass.
    _drawCompass(canvas, Offset(size.width - 34, size.height - 34));
  }

  void _drawTree(Canvas canvas, Offset center) {
    canvas.drawCircle(center, 7, Paint()..color = const Color(0xFF9FC79A));
    canvas.drawCircle(
      center.translate(-4, 3),
      5,
      Paint()..color = const Color(0xFF8FBC89),
    );
    canvas.drawRect(
      Rect.fromCenter(center: center.translate(0, 9), width: 3, height: 6),
      Paint()..color = const Color(0xFFB59A7A),
    );
  }

  void _drawLandmark(Canvas canvas, Offset center, IconData icon, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 16,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: color.withValues(alpha: 0.55),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _drawCompass(Canvas canvas, Offset center) {
    final circlePaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawCircle(center, 18, circlePaint);
    canvas.drawCircle(
      center,
      18,
      Paint()
        ..color = const Color(0xFFD7DDD4)
        ..style = PaintingStyle.stroke,
    );
    final north = Path()
      ..moveTo(center.dx, center.dy - 10)
      ..lineTo(center.dx - 4, center.dy + 2)
      ..lineTo(center.dx + 4, center.dy + 2)
      ..close();
    canvas.drawPath(north, Paint()..color = const Color(0xFFE07A5F));
    final south = Path()
      ..moveTo(center.dx, center.dy + 10)
      ..lineTo(center.dx - 4, center.dy - 2)
      ..lineTo(center.dx + 4, center.dy - 2)
      ..close();
    canvas.drawPath(south, Paint()..color = const Color(0xFFCBD5CC));
    final tp = TextPainter(
      text: const TextSpan(
        text: 'N',
        style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: kTextSecondary),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - 20));
  }

  @override
  bool shouldRepaint(covariant _CityMapPainter oldDelegate) => false;
}
