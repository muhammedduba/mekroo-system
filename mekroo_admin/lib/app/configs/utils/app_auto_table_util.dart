/// Column widths of a `<table style="width:100%">` with the browser's automatic layout.
///
/// Each column has a narrowest ([mins]) and a widest ([maxes]) width, padding included:
/// - no room for the narrowest widths: every column takes its narrowest (the table overflows);
/// - room between both totals: each column grows from its narrowest by the same share of its range;
/// - more room than the widest total: the widest widths grow in proportion to themselves.
abstract class AppAutoTableUtil {
  static List<double> columnWidths({
    required List<double> mins,
    required List<double> maxes,
    required double available,
  }) {
    assert(mins.length == maxes.length);
    final minTotal = mins.fold<double>(0, (sum, width) => sum + width);
    final maxTotal = maxes.fold<double>(0, (sum, width) => sum + width);

    if (available <= minTotal) return List.of(mins);

    if (available < maxTotal) {
      final share = (available - minTotal) / (maxTotal - minTotal);
      return [for (var i = 0; i < mins.length; i++) mins[i] + (maxes[i] - mins[i]) * share];
    }

    if (maxTotal == 0) return [for (final _ in maxes) available / maxes.length];
    return [for (final width in maxes) width * available / maxTotal];
  }
}
