import 'dart:math' as math;

import 'package:flutter/material.dart';

const paper = Color(0xfffff9f1);
const ink = Color(0xff28233d);
const orange = Color(0xffff6035);
const muted = Color(0xff726b7c);

class TimerPage extends StatefulWidget {
  const TimerPage({super.key});
  @override
  State<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends State<TimerPage> {
  final ticks = Stream.periodic(const Duration(seconds: 1), (i) => i + 1);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: orange,
                      child: Icon(
                        Icons.monitor_heart_outlined,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Пульс',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: ink,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.circle, size: 9, color: Color(0xff249374)),
                    SizedBox(width: 6),
                    Text(
                      'Автозапуск',
                      style: TextStyle(
                        color: muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                const Text(
                  'Секундомер',
                  style: TextStyle(
                    fontSize: 36,
                    letterSpacing: -1.6,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                const Text(
                  'Время с открытия экрана',
                  style: TextStyle(fontSize: 16, color: muted),
                ),
                const SizedBox(height: 32),
                Center(
                  child: SizedBox.square(
                    dimension: math.min(
                      350,
                      MediaQuery.sizeOf(context).height * .42,
                    ),
                    child: StreamBuilder<int>(
                      stream: ticks,
                      builder: (context, snapshot) {
                        final seconds = snapshot.data;
                        return CustomPaint(
                          painter: _Dial(seconds ?? 0),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.timer_outlined,
                                  color: orange,
                                  size: 30,
                                ),
                                FractionallySizedBox(
                                  widthFactor: .68,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      seconds?.toString() ?? 'Запуск...',
                                      style: TextStyle(
                                        color: ink,
                                        fontSize: seconds == null ? 32 : 96,
                                        height: 1.15,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -1,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                if (seconds != null)
                                  Text(
                                    _unit(seconds),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      color: muted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                // Board link
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

String _unit(int n) {
  if (n % 100 >= 11 && n % 100 <= 14) return 'секунд';
  return switch (n % 10) {
    1 => 'секунда',
    2 || 3 || 4 => 'секунды',
    _ => 'секунд',
  };
}

class _Dial extends CustomPainter {
  const _Dial(this.seconds);
  final int seconds;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(
      Offset.zero,
      r * .83,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xffffe1cc)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    final tick = Paint()..strokeCap = StrokeCap.round;
    final current = seconds % 60;
    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      tick
        ..strokeWidth = major ? 4 : 2
        ..color = i <= current
            ? orange
            : major
            ? ink
            : const Color(0xffd4c9c1);
      canvas.drawLine(
        Offset(0, -r * .98),
        Offset(0, -r * (major ? .87 : .92)),
        tick,
      );
      if (i == current)
        canvas.drawCircle(Offset(0, -r * .935), 7, Paint()..color = orange);
      canvas.rotate(math.pi / 30);
    }
  }

  @override
  bool shouldRepaint(_Dial oldDelegate) => seconds != oldDelegate.seconds;
}
