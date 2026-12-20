import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/utils/app_auto_table_util.dart';

/// The cities table columns (padding included), from the contents measured in Chrome:
/// "المدينة" / the 180px name field, "المسارات" / "عدد المسارات", the two coordinate labels, and the
/// view button (124.59 above 1200, 110 at ≤1200) with its 10px margin and the 26px delete button.
const _minsDesktop = [66.44, 75.14, 104.09, 164.59];
const _maxesDesktop = [210.0, 96.64, 464.0, 190.59];
const _minsLaptop = [66.44, 75.14, 104.09, 150.0];
const _maxesLaptop = [210.0, 96.64, 464.0, 176.0];

void main() {
  void expectWidths(List<double> actual, List<double> expected) {
    expect(actual, hasLength(expected.length));
    for (var i = 0; i < expected.length; i++) {
      expect(actual[i], closeTo(expected[i], 0.1), reason: 'column $i');
    }
  }

  group('AppAutoTableUtil.columnWidths', () {
    test('more room than the widest widths: shared in proportion to them (1550)', () {
      final widths = AppAutoTableUtil.columnWidths(mins: _minsDesktop, maxes: _maxesDesktop, available: 1201);
      expectWidths(widths, [262.38, 120.73, 579.73, 238.16]);
      expect(widths.reduce((a, b) => a + b), closeTo(1201, 0.001));
    });

    test('between the totals: the same share of each range (1250, 1200, 1000, 650)', () {
      expectWidths(AppAutoTableUtil.columnWidths(mins: _minsDesktop, maxes: _maxesDesktop, available: 901), [
        194.30,
        94.28,
        424.64,
        187.78,
      ]);
      expectWidths(AppAutoTableUtil.columnWidths(mins: _minsLaptop, maxes: _maxesLaptop, available: 914), [
        201.48,
        95.36,
        442.67,
        174.48,
      ]);
      expectWidths(AppAutoTableUtil.columnWidths(mins: _minsLaptop, maxes: _maxesLaptop, available: 825), [
        178.30,
        91.89,
        384.53,
        170.28,
      ]);
      expectWidths(AppAutoTableUtil.columnWidths(mins: _minsLaptop, maxes: _maxesLaptop, available: 579), [
        114.20,
        82.28,
        223.84,
        158.67,
      ]);
    });

    test('no room: the narrowest widths, wider than the table (360)', () {
      final widths = AppAutoTableUtil.columnWidths(mins: _minsLaptop, maxes: _maxesLaptop, available: 289);
      expectWidths(widths, _minsLaptop);
      expect(widths.reduce((a, b) => a + b), closeTo(395.67, 0.001));
    });

    test('exactly the widest total: the widest widths', () {
      expectWidths(AppAutoTableUtil.columnWidths(mins: [10, 20], maxes: [30, 40], available: 70), [30, 40]);
    });

    test('empty columns share the room equally', () {
      expectWidths(AppAutoTableUtil.columnWidths(mins: [0, 0], maxes: [0, 0], available: 100), [50, 50]);
    });
  });
}
