import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/layouts/app_fill_column_layout.dart';

const _body = Key('body');
const _footer = Key('footer');

/// A body that fills a bounded height and is 120 tall otherwise, like the route map.
Widget _fillingBody() => LayoutBuilder(
  key: _body,
  builder: (context, constraints) => SizedBox(height: constraints.hasBoundedHeight ? constraints.maxHeight : 120),
);

Future<void> pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.rtl,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 300, child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('with a height, the body takes what the footer leaves', (tester) async {
    await pump(
      tester,
      SizedBox(
        height: 500,
        child: AppFillColumnLayout(
          body: _fillingBody(),
          footer: const SizedBox(key: _footer, height: 60),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(_body)), const Size(300, 440));
    expect(tester.getRect(find.byKey(_footer)).top, 440);
    expect(tester.getSize(find.byKey(_footer)).width, 300);
  });

  testWidgets('without a height, the body takes its own and the footer follows', (tester) async {
    await pump(
      tester,
      SingleChildScrollView(
        child: AppFillColumnLayout(
          body: _fillingBody(),
          footer: const SizedBox(key: _footer, height: 60),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(_body)).height, 120);
    expect(tester.getRect(find.byKey(_footer)).top, 120);
    expect(tester.getSize(find.byType(AppFillColumnLayout)).height, 180);
  });

  testWidgets('without a footer, the body fills alone', (tester) async {
    await pump(tester, SizedBox(height: 400, child: AppFillColumnLayout(body: _fillingBody())));

    expect(tester.getSize(find.byKey(_body)).height, 400);
  });
}
