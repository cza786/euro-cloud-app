import 'package:material_ui/material_ui.dart';

/// Deterministic vector QR-style matrix rendered with CustomPaint for offline
/// QR payment payloads, remittance receipts, and statement sharing.
class QrMatrixWidget extends StatelessWidget {
  const QrMatrixWidget({
    required this.payload,
    this.size = 180,
    this.foregroundColor = const Color(0xFF1E1B4B),
    this.backgroundColor = Colors.white,
    super.key,
  });

  final String payload;
  final double size;
  final Color foregroundColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: CustomPaint(
        painter: _QrMatrixPainter(
          payload: payload,
          foregroundColor: foregroundColor,
        ),
      ),
    );
  }
}

class _QrMatrixPainter extends CustomPainter {
  _QrMatrixPainter({
    required this.payload,
    required this.foregroundColor,
  });

  final String payload;
  final Color foregroundColor;

  static const int _grid = 21;

  bool _isFinder(int r, int c, int top, int left) {
    final dr = r - top;
    final dc = c - left;
    if (dr < 0 || dr >= 7 || dc < 0 || dc >= 7) return false;
    if (dr == 0 || dr == 6 || dc == 0 || dc == 6) return true;
    if (dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4) return true;
    return false;
  }

  bool _inFinderZone(int r, int c) {
    if (r < 8 && c < 8) return true;
    if (r < 8 && c >= _grid - 8) return true;
    if (r >= _grid - 8 && c < 8) return true;
    return false;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = foregroundColor
      ..style = PaintingStyle.fill;

    final cell = size.width / _grid;
    int seed = 2166136261;
    for (final unit in payload.codeUnits) {
      seed ^= unit;
      seed = (seed * 16777619) & 0x7fffffff;
    }

    for (var r = 0; r < _grid; r++) {
      for (var c = 0; c < _grid; c++) {
        bool filled = false;
        if (_isFinder(r, c, 0, 0) ||
            _isFinder(r, c, 0, _grid - 7) ||
            _isFinder(r, c, _grid - 7, 0)) {
          filled = true;
        } else if (!_inFinderZone(r, c)) {
          if (r == 6 || c == 6) {
            filled = (r + c) % 2 == 0;
          } else {
            final hash = (seed ^ (r * 73856093) ^ (c * 19349663)) & 0x7fffffff;
            filled = (hash % 11) < 5;
          }
        }
        if (filled) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(c * cell, r * cell, cell * 0.92, cell * 0.92),
              Radius.circular(cell * 0.18),
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) =>
      oldDelegate.payload != payload ||
      oldDelegate.foregroundColor != foregroundColor;
}
