import 'package:flutter/material.dart';

import '../feed.dart';

Widget lazyFeed(
  ScrollController controller,
  double extent,
  Widget Function(int) row,
) {
  return ListView.builder(
    key: const ValueKey('feed'),
    controller: controller,
    itemExtent: extent,
    itemCount: itemCount,
    itemBuilder: (_, index) => row(index),
  );
}
