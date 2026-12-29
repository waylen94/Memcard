import 'package:flutter/material.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.error,
  });
  final String title, subtitle;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;
            final compact = constraints.maxHeight < 640;
            final brand = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (wide || !compact)
                  SizedBox(
                    height: wide ? 230 : 126,
                    width: double.infinity,
                    child: const CustomPaint(painter: _DeckPainter()),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!wide && compact) ...[
                      Icon(Icons.style_rounded, color: cs.primary),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        'Memcard',
                        style: TextStyle(
                          fontSize: wide ? 38 : 25,
                          letterSpacing: -1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
            final panel = Container(
              padding: EdgeInsets.all(wide ? 36 : 22),
              decoration: BoxDecoration(
                color: theme.cardTheme.color ?? cs.surface,
                borderRadius: BorderRadius.circular(26),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x100F1044),
                    blurRadius: 36,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(subtitle, style: TextStyle(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 24),
                  if (error != null)
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cs.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          error!,
                          style: TextStyle(color: cs.onErrorContainer),
                        ),
                      ),
                    ),
                  AutofillGroup(child: child),
                ],
              ),
            );
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    constraints: BoxConstraints(maxWidth: wide ? 960 : 480),
                    child: wide
                        ? Row(
                            children: [
                              Expanded(child: brand),
                              const SizedBox(width: 36),
                              Expanded(child: panel),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              brand,
                              const SizedBox(height: 22),
                              panel,
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// A stack of flashcards with a sunrise on the front.
class _DeckPainter extends CustomPainter {
  const _DeckPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    final scale = size.height / 160;
    canvas.scale(scale);
    final paint = Paint();
    final card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-65, -45, 130, 90),
      const Radius.circular(13),
    );
    void layer(double x, double angle, Color color) {
      canvas.save();
      canvas.translate(x, 0);
      canvas.rotate(angle);
      canvas.drawShadow(
        Path()..addRRect(card),
        const Color(0x55321D77),
        6,
        false,
      );
      canvas.drawRRect(card, paint..color = color);
      canvas.restore();
    }

    layer(-24, -0.30, const Color(0xff9686ff));
    layer(22, 0.24, const Color(0xffffb787));
    layer(0, -0.06, Colors.white);
    canvas.save();
    canvas.rotate(-0.06);
    canvas.clipRRect(card.deflate(6));
    canvas.drawColor(const Color(0xffedeaff), BlendMode.srcOver);
    canvas.drawCircle(
      const Offset(22, -13),
      14,
      paint..color = const Color(0xffff9858),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-65, 18)
        ..lineTo(-23, -19)
        ..lineTo(42, 45)
        ..lineTo(-65, 45)
        ..close(),
      paint..color = const Color(0xff9485fa),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-65, 34)
        ..quadraticBezierTo(0, 28, 65, -9)
        ..lineTo(65, 45)
        ..lineTo(-65, 45)
        ..close(),
      paint..color = const Color(0xff5441cb),
    );
    canvas.restore();
    for (final p in [
      const Offset(-115, -22),
      const Offset(108, 32),
      const Offset(84, -57),
    ]) {
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.drawPath(
        Path()
          ..moveTo(0, -13)
          ..quadraticBezierTo(1, -1, 10, 0)
          ..quadraticBezierTo(1, 1, 0, 13)
          ..quadraticBezierTo(-1, 1, -10, 0)
          ..quadraticBezierTo(-1, -1, 0, -13),
        paint..color = const Color(0xff947bff),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DeckPainter oldDelegate) => false;
}
