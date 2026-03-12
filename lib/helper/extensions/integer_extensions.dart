


extension IterableExtensions<T> on Iterable<T> {
  Iterable<E> mapIndexed<E>(E Function(T item, int index) f) sync* {
    var index = 0;
    for (final item in this) {
      yield f(item, index);
      index = index + 1;
    }
  }
}

String formatDateToString(DateTime date) {
  String day = date.day.toString().padLeft(2, '0'); // Ensures two-digit format
  String month = date.month.toString().padLeft(2, '0'); // Ensures two-digit format
  String year = date.year.toString();

  return '$day - $month - $year';
}
