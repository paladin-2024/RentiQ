import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// The cloth that identifies one rental company everywhere in the app.
class Cloth {
  const Cloth._(this.seed, this.field, this.thread, this.car);

  factory Cloth.of(int companyId) {
    const looks = [
      (Tones.raffia, Tones.ink, Tones.camwood),
      (Tones.palm, Tones.raffia, Tones.pale),
      (Tones.indigo, Tones.raffia, Tones.pale),
      (Tones.camwood, Tones.pale, Tones.raffia),
    ];
    final (field, thread, car) = looks[(companyId - 1) % looks.length];
    return Cloth._(companyId, field, thread, car);
  }

  final int seed;
  final Color field;
  final Color thread;
  final Color car;
}

class Weave extends StatelessWidget {
  const Weave(this.cloth, {super.key, this.width, this.height, this.tile = 14, this.origin = Offset.zero});
  final Cloth cloth;
  final double? width;
  final double? height;
  final double tile;

  /// Where this piece sits on the whole cloth, so neighbouring pieces join up.
  final Offset origin;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size(width ?? double.infinity, height ?? double.infinity),
      painter: _WeavePainter(cloth, tile, origin),
    ),
  );
}

class _WeavePainter extends CustomPainter {
  _WeavePainter(this.cloth, this.tile, this.origin);
  final Cloth cloth;
  final double tile;
  final Offset origin;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = cloth.field);
    canvas.translate(-origin.dx, -origin.dy);
    canvas.rotate(pi / 4);
    final thread = Paint()
      ..color = cloth.thread
      ..strokeWidth = tile / 7;
    // The visible rectangle in the rotated grid.
    final area = origin & size;
    final corners = [area.topLeft, area.topRight, area.bottomLeft, area.bottomRight];
    final us = corners.map((c) => (c.dx + c.dy) / sqrt2), vs = corners.map((c) => (c.dy - c.dx) / sqrt2);
    for (var i = (us.reduce(min) / tile).floor(); i <= us.reduce(max) / tile; i++) {
      for (var j = (vs.reduce(min) / tile).floor(); j <= vs.reduce(max) / tile; j++) {
        _tile(canvas, thread, i, j);
      }
    }
  }

  void _tile(Canvas canvas, Paint p, int i, int j) {
    final x = i * tile, y = j * tile, step = tile / 3.5;
    // Kuba weavers break their own rule now and then; so does one tile in nine.
    final broken = (i * 73856093 ^ j * 19349663 ^ cloth.seed * 83492791) % 9 == 0;
    final flip = (i + j).isEven != broken;
    // Shifts by one every four companies, so colours and pattern do not repeat together until the 17th.
    switch ((cloth.seed + (cloth.seed - 1) ~/ 4) % 4) {
      case 0: // nested lozenges
        for (var k = 0; k < 2; k++) {
          final inset = step * k + step / 2;
          canvas.drawRect(
            Rect.fromLTWH(x + inset, y + inset, tile - inset * 2, tile - inset * 2),
            Paint()
              ..color = p.color
              ..strokeWidth = p.strokeWidth
              ..style = broken && k == 1 ? PaintingStyle.fill : PaintingStyle.stroke,
          );
        }
      case 1: // over-under plaiting
        for (var k = 0; k < 3; k++) {
          final o = step * k + step * .75;
          canvas.drawLine(
            flip ? Offset(x, y + o) : Offset(x + o, y),
            flip ? Offset(x + tile, y + o) : Offset(x + o, y + tile),
            p,
          );
        }
      case 2: // interlocking hooks
        for (var k = 0; k < 3; k++) {
          final o = step * k + step * .75;
          final corner = flip ? Offset(x + o, y + o) : Offset(x + tile - o, y + tile - o);
          canvas
            ..drawLine(corner, Offset(flip ? x + tile : x, corner.dy), p)
            ..drawLine(corner, Offset(corner.dx, flip ? y + tile : y), p);
        }
      default: // chevrons with solid blocks
        if (flip) {
          for (var k = 0; k < 3; k++) {
            final o = step * k + step * .75;
            canvas.drawLine(Offset(x + o, y), Offset(x + o, y + tile), p);
          }
        } else {
          canvas.drawRect(Rect.fromLTWH(x + step * .6, y + step * .6, tile - step * 1.2, tile - step * 1.2), p);
        }
    }
  }

  @override
  bool shouldRepaint(_WeavePainter old) => old.cloth.seed != cloth.seed || old.tile != tile || old.origin != origin;
}
