import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('body is Alexandria 13px in the body color', () {
    final body = AppTextStyle.body;
    expect(body.fontFamily, contains('Alexandria'));
    expect(body.fontSize, 13);
    expect(body.fontWeight, FontWeight.w400);
    expect(body.color, AppColors.text);
  });

  test('h1 is 27/600/-1px and 22px on mobile', () {
    final desktop = AppTextStyle.h1(isMobile: false);
    expect(desktop.fontSize, 27);
    expect(desktop.fontWeight, FontWeight.w600);
    expect(desktop.letterSpacing, -1);
    expect(AppTextStyle.h1(isMobile: true).fontSize, 22);
  });

  test('p, label and fields use their CSS colors', () {
    final paragraph = AppTextStyle.paragraph(11);
    expect(paragraph.color, AppColors.paragraph);
    expect(paragraph.height, 1.9);
    expect(AppTextStyle.label.fontSize, 11);
    expect(AppTextStyle.label.color, AppColors.label);
    expect(AppTextStyle.field.color, AppColors.fieldText);
  });

  test('Arial rules render with Arimo', () {
    final eyebrow = AppTextStyle.eyebrow10;
    expect(eyebrow.fontFamily, contains('Arimo'));
    expect(eyebrow.fontSize, 10);
    expect(eyebrow.letterSpacing, 2);
    expect(eyebrow.color, AppColors.eyebrow);

    final code = AppTextStyle.code600_10;
    expect(code.fontFamily, contains('Arimo'));
    // Arial has no 600 face: browsers render `600 Arial` with the bold face.
    expect(code.fontWeight, FontWeight.w700);
    expect(code.fontSize, 10);
  });
}
