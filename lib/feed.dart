const itemCount = 500;

String titleFor(int index) => 'Trail ${(index + 1).toString().padLeft(3, '0')}';

/// Synthetic CPU work. Use the same function in every experiment.
int scoreFor(int index) {
  var value = index + 1;
  for (var step = 0; step < 10000; step++) {
    value = (value * 48271) % 2147483647;
  }
  return value % 101;
}
