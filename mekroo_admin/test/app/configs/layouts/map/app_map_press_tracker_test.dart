import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/app_map_mode_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_press_tracker.dart';

const _start = Offset(100, 100);

/// Runs the original sequence: down at [_start], moves through [path], then up.
({List<AppMapPressAction> moves, bool adds}) press(AppMapModeEnum mode, {String? pin, List<Offset> path = const []}) {
  final tracker = AppMapPressTracker.down(mode: mode, start: _start, pointId: pin);
  final moves = [for (final position in path) tracker.move(position)];
  return (moves: moves, adds: tracker.up());
}

void main() {
  // 4 px in total is still a click; 5 px (|dx| + |dy|) is a drag
  const still = [Offset(102, 102)];
  const dragged = [Offset(103, 102)];

  for (final mode in AppMapModeEnum.values) {
    group(mode.name, () {
      test('a click off the pins adds only in add mode', () {
        final result = press(mode, path: still);
        expect(result.moves.single, isA<AppMapPressNone>());
        expect(result.adds, mode == AppMapModeEnum.adding);
      });

      test('a press without any move is a click too', () {
        expect(press(mode).adds, mode == AppMapModeEnum.adding);
      });

      test('a drag off the pins pans by the pointer delta and adds nothing', () {
        final result = press(mode, path: [...still, ...dragged, const Offset(150, 90)]);
        expect(result.moves[0], isA<AppMapPressNone>());
        expect((result.moves[1] as AppMapPressPan).delta, const Offset(3, 2));
        expect((result.moves[2] as AppMapPressPan).delta, const Offset(50, -10));
        expect(result.adds, isFalse);
      });

      test('once a drag, always a drag (coming back does not make it a click)', () {
        final result = press(mode, path: [const Offset(120, 100), _start]);
        expect((result.moves.last as AppMapPressPan).delta, Offset.zero);
        expect(result.adds, isFalse);
      });

      test('a press on a pin moves it from the first move when pins are editable, and never pans or adds', () {
        final result = press(mode, pin: 'p3', path: [...still, ...dragged]);
        for (final action in result.moves) {
          if (mode.canMovePins) {
            expect((action as AppMapPressMovePin).pointId, 'p3');
          } else {
            expect(action, isA<AppMapPressNone>());
          }
        }
        expect(result.adds, isFalse);
      });

      test('a click on a pin adds nothing', () {
        expect(press(mode, pin: 'p3').adds, isFalse);
      });
    });
  }

  test('the drag state is reported', () {
    final tracker = AppMapPressTracker.down(mode: AppMapModeEnum.readOnly, start: _start);
    tracker.move(const Offset(102, 102));
    expect(tracker.isDrag, isFalse);
    tracker.move(const Offset(100, 105));
    expect(tracker.isDrag, isTrue);
  });
}
