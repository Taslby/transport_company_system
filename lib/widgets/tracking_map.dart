import 'package:flutter/material.dart';

class VehicleTracking {
  const VehicleTracking({
    required this.id,
    required this.truckName,
    required this.shipmentId,
    required this.plate,
    required this.driverName,
    required this.licensePoints,
    required this.currentAddress,
    required this.origin,
    required this.destination,
    required this.remainingKilometers,
    required this.deliveryStatus,
    required this.cargo,
    required this.estimatedArrival,
    required this.progress,
    required this.speed,
    required this.position,
    required this.color,
  });

  final String id;
  final String truckName;
  final String shipmentId;
  final String plate;
  final String driverName;
  final int licensePoints;
  final String currentAddress;
  final String origin;
  final String destination;
  final int remainingKilometers;
  final String deliveryStatus;
  final String cargo;
  final String estimatedArrival;
  final int progress;
  final int speed;
  final Offset position;
  final Color color;
}

class TrackingMap extends StatelessWidget {
  const TrackingMap({
    required this.vehicles,
    this.title = 'France live vehicle tracking',
    this.subtitle = 'Click a truck to view its position and delivery details.',
    super.key,
  });

  final List<VehicleTracking> vehicles;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _TrackingHeader(title: title, subtitle: subtitle),
        const SizedBox(height: 18),
        _ShipmentTrackingTable(vehicles: vehicles),
        const SizedBox(height: 18),
        Container(
          height: 560,
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _FranceMapPainter()),
                  ),
                  for (final vehicle in vehicles)
                    Positioned(
                      left: vehicle.position.dx * constraints.maxWidth - 22,
                      top: vehicle.position.dy * constraints.maxHeight - 22,
                      child: _TruckMarker(
                        vehicle: vehicle,
                        onTap: () => _showVehicleDetails(context, vehicle),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  void _showVehicleDetails(BuildContext context, VehicleTracking vehicle) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(vehicle.truckName),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailRow('Plate', vehicle.plate),
                _DetailRow('Driver', vehicle.driverName),
                _DetailRow('License points', '${vehicle.licensePoints}/12'),
                _DetailRow('Address', vehicle.currentAddress),
                _DetailRow(
                  'Route',
                  '${vehicle.origin} -> ${vehicle.destination}',
                ),
                _DetailRow('Remaining', '${vehicle.remainingKilometers} km'),
                _DetailRow('Speed', '${vehicle.speed} km/h'),
                _DetailRow('Cargo', vehicle.cargo),
                _DetailRow('ETA', vehicle.estimatedArrival),
                _DetailRow('Delivery status', vehicle.deliveryStatus),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

class _ShipmentTrackingTable extends StatelessWidget {
  const _ShipmentTrackingTable({required this.vehicles});

  final List<VehicleTracking> vehicles;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder.all(color: Colors.black, width: 1.2),
        children: [
          const TableRow(
            children: [
              _TrackingTableCell('shipment', isHeader: true),
              _TrackingTableCell('driver', isHeader: true),
              _TrackingTableCell('status', isHeader: true),
              _TrackingTableCell('progress', isHeader: true),
            ],
          ),
          ...vehicles.map(
            (vehicle) => TableRow(
              children: [
                _TrackingTableCell(vehicle.shipmentId.toLowerCase()),
                _TrackingTableCell(_firstName(vehicle.driverName)),
                _TrackingTableCell(vehicle.deliveryStatus.toLowerCase()),
                _TrackingTableCell('${vehicle.progress}%'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _firstName(String fullName) {
    return fullName.trim().split(RegExp(r'\s+')).first.toLowerCase();
  }
}

class _TrackingTableCell extends StatelessWidget {
  const _TrackingTableCell(this.text, {this.isHeader = false});

  final String text;
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 52,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      color: Colors.white,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.black,
          fontSize: 15,
          fontWeight: isHeader ? FontWeight.w500 : FontWeight.w400,
        ),
      ),
    );
  }
}

class _TrackingHeader extends StatelessWidget {
  const _TrackingHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF10213F),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.map_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xCCEAF2FF),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TruckMarker extends StatelessWidget {
  const _TruckMarker({required this.vehicle, required this.onTap});

  final VehicleTracking vehicle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${vehicle.plate} - ${vehicle.deliveryStatus}',
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: vehicle.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: vehicle.color.withValues(alpha: 0.35),
                blurRadius: 18,
                spreadRadius: 3,
              ),
            ],
          ),
          child: const Icon(
            Icons.local_shipping_outlined,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF111827),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FranceMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final seaPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE0F2FE), Color(0xFFF8FAFC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    final landPaint = Paint()
      ..color = const Color(0xFFDCFCE7)
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = const Color(0xFF15803D)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final roadPaint = Paint()
      ..color = const Color(0xFF64748B)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    final majorRoadPaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;
    final regionPaint = Paint()
      ..color = const Color(0xFF86EFAC).withValues(alpha: 0.55)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final cityPaint = Paint()..color = const Color(0xFF1D4ED8);

    canvas.drawRect(Offset.zero & size, seaPaint);

    final france = Path()
      ..moveTo(size.width * 0.37, size.height * 0.08)
      ..cubicTo(
        size.width * 0.47,
        size.height * 0.05,
        size.width * 0.58,
        size.height * 0.08,
        size.width * 0.65,
        size.height * 0.16,
      )
      ..cubicTo(
        size.width * 0.74,
        size.height * 0.18,
        size.width * 0.79,
        size.height * 0.28,
        size.width * 0.76,
        size.height * 0.39,
      )
      ..cubicTo(
        size.width * 0.80,
        size.height * 0.49,
        size.width * 0.73,
        size.height * 0.58,
        size.width * 0.69,
        size.height * 0.66,
      )
      ..cubicTo(
        size.width * 0.67,
        size.height * 0.75,
        size.width * 0.56,
        size.height * 0.78,
        size.width * 0.49,
        size.height * 0.88,
      )
      ..cubicTo(
        size.width * 0.40,
        size.height * 0.84,
        size.width * 0.31,
        size.height * 0.86,
        size.width * 0.24,
        size.height * 0.76,
      )
      ..cubicTo(
        size.width * 0.15,
        size.height * 0.70,
        size.width * 0.17,
        size.height * 0.59,
        size.width * 0.12,
        size.height * 0.50,
      )
      ..cubicTo(
        size.width * 0.18,
        size.height * 0.39,
        size.width * 0.14,
        size.height * 0.28,
        size.width * 0.23,
        size.height * 0.20,
      )
      ..cubicTo(
        size.width * 0.29,
        size.height * 0.16,
        size.width * 0.31,
        size.height * 0.10,
        size.width * 0.37,
        size.height * 0.08,
      )
      ..close();

    canvas.drawPath(france, landPaint);
    canvas.drawPath(france, borderPaint);

    final cities = <String, Offset>{
      'Lille': Offset(size.width * 0.48, size.height * 0.14),
      'Paris': Offset(size.width * 0.47, size.height * 0.29),
      'Rennes': Offset(size.width * 0.25, size.height * 0.36),
      'Nantes': Offset(size.width * 0.27, size.height * 0.48),
      'Bordeaux': Offset(size.width * 0.33, size.height * 0.65),
      'Toulouse': Offset(size.width * 0.43, size.height * 0.77),
      'Lyon': Offset(size.width * 0.60, size.height * 0.55),
      'Marseille': Offset(size.width * 0.62, size.height * 0.79),
      'Strasbourg': Offset(size.width * 0.72, size.height * 0.31),
      'Nice': Offset(size.width * 0.72, size.height * 0.76),
    };

    for (final region in [
      [cities['Rennes']!, cities['Paris']!, cities['Nantes']!],
      [cities['Paris']!, cities['Lyon']!, cities['Strasbourg']!],
      [cities['Bordeaux']!, cities['Toulouse']!, cities['Marseille']!],
      [cities['Lyon']!, cities['Marseille']!, cities['Nice']!],
    ]) {
      _drawRoad(canvas, region, regionPaint);
    }

    _drawRoad(canvas, [cities['Lille']!, cities['Paris']!], majorRoadPaint);
    _drawRoad(canvas, [
      cities['Paris']!,
      cities['Lyon']!,
      cities['Marseille']!,
    ], majorRoadPaint);
    _drawRoad(canvas, [
      cities['Paris']!,
      cities['Bordeaux']!,
      cities['Toulouse']!,
    ], roadPaint);
    _drawRoad(canvas, [
      cities['Toulouse']!,
      cities['Marseille']!,
      cities['Nice']!,
    ], roadPaint);
    _drawRoad(canvas, [cities['Paris']!, cities['Strasbourg']!], roadPaint);
    _drawRoad(canvas, [cities['Rennes']!, cities['Nantes']!], roadPaint);

    _drawRoadLabel(canvas, 'A1', cities['Lille']!.translate(8, 48));
    _drawRoadLabel(canvas, 'A6', cities['Paris']!.translate(38, 104));
    _drawRoadLabel(canvas, 'A7', cities['Lyon']!.translate(20, 92));
    _drawRoadLabel(canvas, 'A10', cities['Bordeaux']!.translate(-2, -60));
    _drawRoadLabel(canvas, 'A62', cities['Toulouse']!.translate(-10, -26));

    for (final city in cities.entries) {
      canvas.drawCircle(city.value, 5.5, cityPaint);
      canvas.drawCircle(
        city.value,
        8.5,
        Paint()
          ..color = cityPaint.color.withValues(alpha: 0.16)
          ..style = PaintingStyle.fill,
      );
      _drawText(canvas, city.key, city.value + const Offset(8, -17));
    }
  }

  void _drawRoad(Canvas canvas, List<Offset> points, Paint paint) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(path, paint);
  }

  void _drawRoadLabel(Canvas canvas, String text, Offset offset) {
    final background = RRect.fromRectAndRadius(
      Rect.fromLTWH(offset.dx - 4, offset.dy - 3, 34, 20),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      background,
      Paint()..color = const Color(0xFF1D4ED8).withValues(alpha: 0.92),
    );
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, offset);
  }

  void _drawText(Canvas canvas, String text, Offset offset) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xFF0F172A),
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
