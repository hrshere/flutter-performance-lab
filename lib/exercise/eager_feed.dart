import 'package:flutter/material.dart';

import '../feed.dart';

/// Exercise: notice when the factory runs, even for offscreen rows.
Widget eagerFeed(
  ScrollController controller,
  double extent,
  Widget Function(int) row,
) {
  return ListView(
    key: const ValueKey('feed'),
    controller: controller,
    itemExtent: extent,
    children: List.generate(itemCount, row),
  );
}
