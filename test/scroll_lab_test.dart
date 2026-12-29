import 'package:flutter/material.dart';
import 'package:flutter_performance_lab/feed.dart';
import 'package:flutter_performance_lab/lab.dart';
import 'package:flutter_performance_lab/main.dart' as baseline;
import 'package:flutter_performance_lab/main_lazy.dart' as lazy;
import 'package:flutter_performance_lab/main_optimized.dart' as optimized;
import 'package:flutter_performance_lab/main_precomputed.dart' as precomputed;
import 'package:flutter_test/flutter_test.dart';

final feed = find.byKey(const ValueKey('feed'));

ScrollPosition positionOf(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(of: feed, matching: find.byType(Scrollable)),
    )
    .position;

void expectRow(int index) {
  final row = find.byKey(ValueKey('row-$index'));
  for (final label in [
    'Trail ${(index + 1).toString().padLeft(3, '0')}',
    'Score ${scoreFor(index)}',
  ]) {
    expect(
      find.descendant(of: row, matching: find.text(label)),
      findsOneWidget,
    );
  }
}

void main() {
  final targets = {
    Stage.baseline: baseline.main,
    Stage.lazy: lazy.main,
    Stage.precomputed: precomputed.main,
    Stage.optimized: optimized.main,
  };

  for (final target in targets.entries) {
    testWidgets(
      '${target.key} launches and displays the same scrollable data',
      (tester) async {
        target.value();
        await tester.pump();
        await tester.pumpAndSettle();
        expect(tester.widget<LabApp>(find.byType(LabApp)).stage, target.key);
        expect(find.byKey(const ValueKey('progress')), findsOneWidget);
        expect(find.text('0%'), findsOneWidget);
        expectRow(0);
        expectRow(1);

        await tester.drag(feed, const Offset(0, -800));
        await tester.pumpAndSettle();
        final position = positionOf(tester);
        expect(position.pixels, greaterThan(0));
        expect(find.text('0%'), findsNothing);

        position.jumpTo(position.maxScrollExtent / 2);
        await tester.pumpAndSettle();
        expect(find.text('50%'), findsOneWidget);
        expectRow(249);

        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(find.text('100%'), findsOneWidget);
        expectRow(499);

        position.jumpTo(0);
        await tester.pumpAndSettle();
        expect(find.text('0%'), findsOneWidget);
        expectRow(0);
      },
    );

    testWidgets('${target.key} fits a narrow screen at double text size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(LabApp(stage: target.key));
      expectRow(0);
      expect(tester.takeException(), isNull);
    });

    // Functional checks of algorithm choice. No frame timings are measured.
    testWidgets('${target.key} evaluates scores at the intended time', (
      tester,
    ) async {
      final calls = <int>[];
      await tester.pumpWidget(
        LabApp(
          stage: target.key,
          score: (index) {
            calls.add(index);
            return index;
          },
        ),
      );
      if (target.key == Stage.lazy) {
        expect(calls.length, inInclusiveRange(1, itemCount - 1));
      } else {
        expect(calls, List.generate(itemCount, (i) => i));
      }
      final original = tester.widget<ListView>(feed);
      calls.clear();
      final position = positionOf(tester);
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(
        identical(original, tester.widget<ListView>(feed)),
        target.key == Stage.optimized,
      );
      switch (target.key) {
        case Stage.baseline:
          expect(calls.length, greaterThanOrEqualTo(itemCount));
        case Stage.lazy:
          expect(calls, contains(itemCount - 1));
          expect(calls.length, lessThan(itemCount));
        case Stage.precomputed:
        case Stage.optimized:
          expect(calls, isEmpty);
      }
    });
  }
}
