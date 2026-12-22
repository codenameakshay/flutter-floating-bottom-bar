// Frame build and raster times of the bar in profile mode. Run it with
// `make bench`; it prints a table and quits.
import 'dart:io';
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _rounds = 3;

const _glass = BottomBarThemeData(
  surface: BottomBarSurface(blur: 20, fillOpacity: 0.6),
);
const _pill = BottomBarIndicator.pill();
const _variants = <String, (BottomBarThemeData?, BottomBarIndicator?)>{
  'solid': (null, null),
  'solid, pill indicator': (null, _pill),
  'glass, pill indicator': (_glass, _pill),
};

const _hides = BottomBarScrollBehavior();
const _follows = BottomBarScrollBehavior(followScroll: true);
const _stays = BottomBarScrollBehavior(hideOnScroll: false);
final _scenarios =
    <String, (BottomBarScrollBehavior, Future<void> Function(_Bench))>{
      'scroll, bar shown': (_stays, (b) => b.drag([(60, -6)])),
      'scroll, bar hidden': (_hides, (b) => b.drag([(60, -6)])),
      'hide and show': (
        _hides,
        (b) async {
          b.bar.hide();
          await b.settle();
          b.bar.show();
          await b.settle();
        },
      ),
      'tab change': (
        _hides,
        (b) async {
          b.page.currentState!.select(2);
          await b.settle();
          b.page.currentState!.select(0);
          await b.settle();
        },
      ),
      'minimize and expand': (
        _hides,
        (b) async {
          b.bar.minimize();
          await b.settle();
          b.bar.show();
          await b.settle();
        },
      ),
      'follow the finger': (_follows, (b) => b.drag([(30, -4), (30, 4)])),
    };

Future<void> main() async {
  try {
    await _run();
  } catch (error, stack) {
    stderr.writeln('$error\n$stack');
    await stderr.flush();
    exit(1);
  }
}

/// Keeps drawing when another window covers this one. Flutter stops then, and
/// the run would wait for a frame that never comes.
class _Binding extends WidgetsFlutterBinding {
  @override
  void handleAppLifecycleStateChanged(AppLifecycleState state) =>
      super.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

Future<void> _run() async {
  _Binding();
  final timings = <FrameTiming>[];
  SchedulerBinding.instance.addTimingsCallback(timings.addAll);
  final results = <String, List<List<FrameTiming>>>{};

  Future<List<FrameTiming>> measure(String variant, String scenario) async {
    final (theme, indicator) = _variants[variant]!;
    final (scroll, run) = _scenarios[scenario]!;
    final bench = _Bench();
    try {
      runApp(
        MaterialApp(
          key: UniqueKey(),
          home: _Page(
            key: bench.page,
            bar: bench.bar,
            theme: theme,
            indicator: indicator,
            scroll: scroll,
          ),
        ),
      );
      await bench.settle();
      if (scenario == 'scroll, bar hidden') {
        bench.bar.hide();
        await bench.settle();
      }
      await _flush();
      timings.clear();
      await run(bench);
      await _flush();
      final measured = [...timings];
      return measured;
    } finally {
      try {
        runApp(const SizedBox.shrink());
        await bench.settle();
      } finally {
        bench.bar.dispose();
      }
    }
  }

  // The app's first frames are slow, so they do not count.
  await measure(_variants.keys.last, _scenarios.keys.first);
  for (var round = 0; round < _rounds; round++) {
    for (final variant in _variants.keys) {
      for (final scenario in _scenarios.keys) {
        (results['$variant | $scenario'] ??= []).add(
          await measure(variant, scenario),
        );
      }
    }
  }

  for (final MapEntry(key: name, value: rounds) in results.entries) {
    if (rounds.any((round) => round.isEmpty)) {
      stderr.writeln('$name: a round drew no frames');
      await stderr.flush();
      exit(1);
    }
  }

  final view = PlatformDispatcher.instance.views.first;
  final size = view.physicalSize / view.devicePixelRatio;
  final out = StringBuffer()
    ..writeln(
      '${Platform.operatingSystemVersion}, '
      '${size.width.round()}x${size.height.round()} at '
      '${view.devicePixelRatio}x, ${view.display.refreshRate.round()} Hz, '
      '$_rounds rounds',
    )
    ..writeln(
      'Median ms per frame (range of the round medians), then the 90th '
      'percentile.',
    )
    ..writeln('| bar | scenario | frames | build | p90 | raster | p90 |')
    ..writeln('| --- | --- | --- | --- | --- | --- | --- |');
  for (final MapEntry(key: name, value: rounds) in results.entries) {
    final frames = rounds.fold(0, (sum, round) => sum + round.length);
    out.writeln(
      '| $name | $frames | ${_stats(rounds, (t) => t.buildDuration)} '
      '| ${_stats(rounds, (t) => t.rasterDuration)} |',
    );
  }
  stdout.write(out);
  await stdout.flush();
  exit(0);
}

/// Waits until the engine has reported every frame drawn so far. It reports
/// them in batches, 100 ms apart.
Future<void> _flush() =>
    Future<void>.delayed(const Duration(milliseconds: 150));

double _percentile(Iterable<double> values, double p) {
  final sorted = values.toList()..sort();
  if (sorted.isEmpty) {
    throw ArgumentError.value(values, 'values', 'must not be empty');
  }
  return sorted[((sorted.length - 1) * p).round()];
}

String _stats(
  List<List<FrameTiming>> rounds,
  Duration Function(FrameTiming) of,
) {
  List<double> ms(List<FrameTiming> round) => [
    for (final timing in round) of(timing).inMicroseconds / 1000,
  ];
  final all = rounds.expand(ms);
  final medians = [for (final round in rounds) _percentile(ms(round), 0.5)]
    ..sort();
  String f(double value) => value.toStringAsFixed(2);
  return '${f(_percentile(all, 0.5))} (${f(medians.first)}-'
      '${f(medians.last)}) | ${f(_percentile(all, 0.9))}';
}

class _Bench {
  final bar = BottomBarController();
  final page = GlobalKey<_PageState>();
  final _tester = LiveWidgetController(WidgetsBinding.instance);

  Future<void> settle() async {
    const maxFrames = 600;
    for (var frames = 0; frames < maxFrames; frames++) {
      await _tester.pump();
      if (!SchedulerBinding.instance.hasScheduledFrame) return;
    }
    throw StateError('did not settle within $maxFrames frames');
  }

  /// Drags the list by each (frames, pixels per frame) in turn.
  Future<void> drag(List<(int, double)> moves) async {
    final list = _tester.getRect(find.byType(ListView));
    final gesture = await _tester.startGesture(list.center);
    for (final (frames, dy) in moves) {
      for (var i = 0; i < frames; i++) {
        await gesture.moveBy(Offset(0, dy));
        await _tester.pump();
      }
    }
    await gesture.up();
    await settle();
  }
}

class _Page extends StatefulWidget {
  const _Page({
    super.key,
    required this.bar,
    required this.theme,
    required this.indicator,
    required this.scroll,
  });

  final BottomBarController bar;
  final BottomBarThemeData? theme;
  final BottomBarIndicator? indicator;
  final BottomBarScrollBehavior scroll;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  int _tab = 0;

  void select(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BottomBar(
      controller: widget.bar,
      theme: widget.theme,
      scrollBehavior: widget.scroll,
      body: ListView.builder(
        itemCount: 500,
        itemBuilder: (context, i) => ListTile(
          leading: CircleAvatar(child: Text('$i')),
          title: Text('Row $i'),
          subtitle: const Text('A second line of text'),
        ),
      ),
      child: BottomBarItems(
        selectedIndex: _tab,
        onSelected: select,
        indicator: widget.indicator,
        children: const [
          BottomBarItem(icon: Icon(Icons.home), label: Text('Home')),
          BottomBarItem(icon: Icon(Icons.search), label: Text('Search')),
          BottomBarItem(icon: Icon(Icons.bookmark), label: Text('Saved')),
          BottomBarItem(icon: Icon(Icons.person), label: Text('Me')),
        ],
      ),
    ),
  );
}
