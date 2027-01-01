import 'package:flutter/material.dart';
import 'daylight_theme.dart';

class FocusClock extends StatelessWidget {
  final String time;
  final bool running;
  final bool timed;
  final double progress;
  final VoidCallback? onTap;

  const FocusClock({super.key, required this.time, required this.running,
    required this.timed, required this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Focus clock, $time',
    child: SizedBox.square(
      dimension: 260,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Daylight.blue.withValues(alpha: running ? 0.20 : 0.10),
            blurRadius: 28, offset: const Offset(0, 10))],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Daylight.softSky, Daylight.sky]),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Stack(alignment: Alignment.center, children: [
                Positioned.fill(child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0).toDouble()),
                    duration: const Duration(milliseconds: 200),
                    builder: (context, value, child) => CircularProgressIndicator(
                      value: value, strokeWidth: 4, strokeCap: StrokeCap.round,
                      backgroundColor: Daylight.card.withValues(alpha: 0.65), color: Daylight.blue,
                    ),
                  ),
                )),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(running ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    color: Daylight.blue, size: 30),
                  Text(time, style: const TextStyle(color: Daylight.text, fontSize: 42,
                    fontWeight: FontWeight.w600, letterSpacing: -1.8,
                    fontFeatures: [FontFeature.tabularFigures()])),
                  Text(running ? (timed ? 'Tap to cancel' : 'Tap to save') : 'Tap to start',
                    style: const TextStyle(color: Daylight.text, fontSize: 13, fontWeight: FontWeight.w500)),
                ]),
              ]),
            ),
          ),
        ),
      ),
    ),
  );
}
