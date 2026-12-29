import 'package:flutter/material.dart';

import 'exercise/eager_feed.dart';
import 'feed.dart';
import 'solution/lazy_feed.dart';

enum Stage { baseline, lazy, precomputed, optimized }

class LabApp extends StatelessWidget {
  const LabApp({super.key, required this.stage, this.score = scoreFor});

  final Stage stage;
  final int Function(int) score;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Flutter Performance Lab',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xff006959)),
    home: _Trails(key: ValueKey((stage, score)), stage: stage, score: score),
  );
}

class _Trails extends StatefulWidget {
  const _Trails({super.key, required this.stage, required this.score});

  final Stage stage;
  final int Function(int) score;

  @override
  State<_Trails> createState() => _TrailsState();
}

class _TrailsState extends State<_Trails> {
  final _controller = ScrollController();
  List<int>? _scores;
  final _metrics = ValueNotifier<double>(0);
  late final _progress = Listenable.merge([_controller, _metrics]);

  @override
  void initState() {
    super.initState();
    if (widget.stage == Stage.precomputed || widget.stage == Stage.optimized) {
      // Move work to startup. Measure that tradeoff separately.
      _scores = List<int>.unmodifiable(List.generate(itemCount, widget.score));
    }
  }

  @override
  void dispose() {
    _metrics.dispose();
    _controller.dispose();
    super.dispose();
  }

  Widget _row(int index) {
    final score = _scores?[index] ?? widget.score(index);
    return DecoratedBox(
      key: ValueKey('row-$index'),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titleFor(index),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            Text('Score $score', style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    final position = _controller.hasClients ? _controller.position : null;
    final fraction =
        position != null &&
            position.hasContentDimensions &&
            position.maxScrollExtent > 0
        ? (position.pixels / position.maxScrollExtent).clamp(0.0, 1.0)
        : 0.0;
    final percent = '${(fraction * 100).round()}%';
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.primaryContainer,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Trails',
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Semantics(
                  label: 'Scroll progress',
                  value: percent,
                  excludeSemantics: true,
                  child: Text(
                    percent,
                    key: const ValueKey('progress'),
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                ),
              ],
            ),
          ),
          ExcludeSemantics(child: LinearProgressIndicator(value: fraction)),
        ],
      ),
    );
  }

  Widget _layout(Widget header) => LayoutBuilder(
    builder: (context, constraints) {
      final scaler = MediaQuery.textScalerOf(context);
      // Allow each two-word label to wrap on narrow screens with large text.
      final available = constraints.maxWidth - 40;
      double height(double size) {
        final scaled = scaler.scale(size);
        return scaled * 1.6 * (available < scaled * 9 ? 2 : 1);
      }

      final extent = 24 + height(18) + height(14);
      final feed = widget.stage == Stage.baseline ? eagerFeed : lazyFeed;
      return Column(
        children: [
          header,
          Expanded(child: feed(_controller, extent, _row)),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final scoped = widget.stage == Stage.optimized;
    final listener = ListenableBuilder(
      listenable: _progress,
      builder: (_, child) => scoped ? _header() : _layout(_header()),
    );
    return Scaffold(
      body: NotificationListener<ScrollMetricsNotification>(
        onNotification: (event) {
          _metrics.value = event.metrics.maxScrollExtent;
          return false;
        },
        child: SafeArea(child: scoped ? _layout(listener) : listener),
      ),
    );
  }
}
