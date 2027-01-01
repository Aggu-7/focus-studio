import 'dart:async';
import 'package:flutter/material.dart';
import 'focus_api.dart';
import 'daylight_theme.dart';
import 'focus_clock.dart';
import 'sky_landscape.dart';

void main() => runApp(const FocusApp());

class FocusApp extends StatelessWidget {
  const FocusApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Focus Studio',
    theme: Daylight.theme,
    home: const Dashboard(),
  );
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final api = FocusApi();
  final watch = Stopwatch();
  Timer? ticker;
  bool timed = true, busy = false, live = false;
  int minutes = 30;
  int userId = 1;
  String url = 'http://127.0.0.1:8000';
  String message = 'Demo mode · balances stay in memory';
  Map<String, num> balance = {
    'total_minutes': 180, 'available_seconds': 10800,
    'money': 0, 'skill_points': 0,
  };
  int get elapsed => watch.elapsed.inSeconds;
  int get shown => timed ? (minutes * 60 - elapsed).clamp(0, minutes * 60).toInt() : elapsed;

  void toggle() {
    if (busy) return;
    if (watch.isRunning) {
      finish(false);
      return;
    }
    watch..reset()..start();
    setState(() => message = timed ? 'Focusing · click clock to cancel' : 'Focusing · click clock to save');
    ticker?.cancel();
    ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (timed && elapsed >= minutes * 60) {
        finish(true);
      } else if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> finish(bool completed) async {
    ticker?.cancel();
    watch.stop();
    final duration = timed ? minutes * 60 : elapsed;
    final shouldSave = timed ? completed || elapsed >= duration : duration > 0;
    if (!shouldSave) {
      watch.reset();
      setState(() => message = 'Cancelled · no focus credited');
      return;
    }
    await perform(() async {
      if (live) {
        await api.saveSession(url, userId, duration);
        await refresh();
      } else {
        balance['total_minutes'] = balance['total_minutes']! + duration / 60;
        balance['available_seconds'] = balance['available_seconds']! + duration;
      }
      watch.reset();
      message = 'Session saved';
    });
  }

  Future<void> perform(Future<void> Function() action) async {
    setState(() => busy = true);
    try {
      await action();
    } catch (e) {
      message = 'Request failed: $e';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> refresh() async {
    balance = await api.balance(url, userId);
  }

  Future<void> redeem(bool skill) async {
    await perform(() async {
      final cost = skill ? 3600 : 60;
      if (live) {
        await api.redeem(url, userId, skill);
        await refresh();
      } else {
        if (balance['available_seconds']! < cost) throw Exception('Insufficient focus');
        balance['available_seconds'] = balance['available_seconds']! - cost;
        final key = skill ? 'skill_points' : 'money';
        balance[key] = balance[key]! + 1;
      }
      message = skill ? 'Skill point redeemed' : 'Coin redeemed';
    });
  }

  Future<void> settings() async {
    final address = TextEditingController(text: url);
    final id = TextEditingController(text: '$userId');
    final choice = await showDialog<bool>(context: context, builder: (context) =>
      AlertDialog(
        title: const Text('Backend connection'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: address, decoration: const InputDecoration(labelText: 'API base URL')),
          TextField(controller: id, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'User ID')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Use demo')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Connect')),
        ],
      ));
    final nextUrl = address.text.trim().replaceAll(RegExp(r'/+$'), '');
    final nextId = int.tryParse(id.text);
    address.dispose();
    id.dispose();
    if (!mounted || choice == null) return;
    if (!choice) {
      setState(() {
        live = false;
        balance = {'total_minutes': 180, 'available_seconds': 10800, 'money': 0, 'skill_points': 0};
        message = 'Demo mode · balances stay in memory';
      });
    } else if (nextId == null || nextId < 1 || !nextUrl.startsWith('http')) {
      setState(() => message = 'Enter a valid URL and positive user ID');
    } else {
      await perform(() async {
        final result = await api.balance(nextUrl, nextId);
        url = nextUrl;
        userId = nextId;
        balance = result;
        live = true;
        message = 'Connected to user $userId';
      });
    }
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  String format(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    String pad(int n) => n.toString().padLeft(2, '0');
    return h > 0 ? '${pad(h)}:${pad(m)}:${pad(s)}' : '${pad(m)}:${pad(s)}';
  }

  Widget stat(String label, String value, IconData icon) => SizedBox(width: 205,
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16), child: Row(children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: icon == Icons.monetization_on ? Daylight.softYellow
              : icon == Icons.school ? Daylight.softGreen : Daylight.softSky,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, size: 20, color: icon == Icons.monetization_on
            ? const Color(0xff886419) : icon == Icons.school
            ? const Color(0xff426c4b) : Daylight.blue),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Daylight.secondaryText)),
        Text(value, style: const TextStyle(fontSize: 23, color: Daylight.text, fontWeight: FontWeight.w700)),
      ])),
    ])),
  );

  @override
  Widget build(BuildContext context) {
    final locked = watch.isRunning || busy;
    return Scaffold(
      appBar: AppBar(title: const Text('Focus Studio'), actions: [
        TextButton.icon(onPressed: locked ? null : settings, icon: const Icon(Icons.settings),
          label: Text(live ? 'Connected' : 'Demo')),
        const SizedBox(width: 16),
      ]),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Daylight.softSky, Daylight.background, Daylight.softGreen],
          stops: [0, .55, 1],
        )),
        child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040),
        child: SingleChildScrollView(padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 16 : 28), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Daylight.radius),
              gradient: const LinearGradient(colors: [Daylight.card, Daylight.softSky]),
              border: Border.all(color: Daylight.border),
            ),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Focus dashboard', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(message, style: const TextStyle(color: Daylight.secondaryText)),
              ])),
              const ExcludeSemantics(child: Icon(Icons.wb_cloudy_outlined, color: Daylight.sky, size: 36)),
            ]),
          ),
          const SizedBox(height: 20),
          SkyLandscape(child: Column(children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Timed'), icon: Icon(Icons.hourglass_top)),
                ButtonSegment(value: false, label: Text('Stopwatch'), icon: Icon(Icons.timer)),
              ],
              selected: {timed},
              onSelectionChanged: locked ? null : (v) => setState(() {
                timed = v.first; watch.reset(); message = 'Click clock to start';
              }),
            ),
            if (timed) Padding(padding: const EdgeInsets.all(12), child: DropdownButton<int>(
              value: minutes,
              items: [15, 30, 45, 60, 90, 120].map((n) =>
                DropdownMenuItem(value: n, child: Text('$n minutes'))).toList(),
              onChanged: locked ? null : (n) => setState(() { minutes = n!; watch.reset(); }),
            )),
            FocusClock(
              time: format(shown), running: watch.isRunning, timed: timed,
              progress: timed ? elapsed / (minutes * 60) : (elapsed % 60) / 60,
              onTap: busy ? null : toggle,
            ),
            const SizedBox(height: 12),
            const Text('Timed sessions count only when completed. Stopwatch saves when stopped.',
              textAlign: TextAlign.center),
          ])),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            stat('Lifetime minutes', (balance['total_minutes'] ?? 0).toStringAsFixed(1), Icons.history),
            stat('Available focus', format((balance['available_seconds'] ?? 0).toInt()), Icons.schedule),
            stat('Coins', '${balance['money']?.toInt() ?? 0}', Icons.monetization_on),
            stat('Skill points', '${balance['skill_points']?.toInt() ?? 0}', Icons.school),
          ]),
          const SizedBox(height: 16),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Redeem focus', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(spacing: 12, runSpacing: 12, children: [
                FilledButton.tonal(onPressed: locked ? null : () => redeem(false),
                  child: const Text('1 coin · 1 min')),
                FilledButton.tonal(onPressed: locked ? null : () => redeem(true),
                  child: const Text('1 skill point · 60 min')),
              ]),
            ],
          )),
        ])),
      ))),
    );
  }
}
