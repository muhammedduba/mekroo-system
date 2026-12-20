/// Every pixel value of the original dashboard (`reference/web/app/globals.css`) and the Lucide icon sizes of `page.tsx`.
///
/// CSS px = logical px (no screen scaling). Values are named by number, one constant per value and kind.
abstract class AppDimensions {
  ///region fonts
  static const double fontSize00 = 0.0;
  static const double fontSize08 = 8.0;
  static const double fontSize09 = 9.0;
  static const double fontSize10 = 10.0;
  static const double fontSize11 = 11.0;
  static const double fontSize12 = 12.0;
  static const double fontSize13 = 13.0;
  static const double fontSize14 = 14.0;
  static const double fontSize15 = 15.0;
  static const double fontSize16 = 16.0;
  static const double fontSize19 = 19.0;
  static const double fontSize20 = 20.0;
  static const double fontSize21 = 21.0;
  static const double fontSize22 = 22.0;
  static const double fontSize23 = 23.0;
  static const double fontSize25 = 25.0;
  static const double fontSize27 = 27.0;
  static const double fontSize28 = 28.0;
  static const double fontSize30 = 30.0;

  /// `h3` without a size: the browser's 1.17em of the 13px body.
  static const double fontSize15_21 = 15.21;

  ///endregion fonts

  ///region padding or margin
  static const double paddingOrMargin0 = 0.0;
  static const double paddingOrMargin2 = 2.0;
  static const double paddingOrMargin3 = 3.0;
  static const double paddingOrMargin4 = 4.0;
  static const double paddingOrMargin5 = 5.0;
  static const double paddingOrMargin6 = 6.0;
  static const double paddingOrMargin7 = 7.0;
  static const double paddingOrMargin8 = 8.0;
  static const double paddingOrMargin9 = 9.0;
  static const double paddingOrMargin10 = 10.0;
  static const double paddingOrMargin11 = 11.0;
  static const double paddingOrMargin12 = 12.0;
  static const double paddingOrMargin13 = 13.0;
  static const double paddingOrMargin14 = 14.0;
  static const double paddingOrMargin15 = 15.0;
  static const double paddingOrMargin16 = 16.0;
  static const double paddingOrMargin17 = 17.0;
  static const double paddingOrMargin18 = 18.0;
  static const double paddingOrMargin19 = 19.0;
  static const double paddingOrMargin20 = 20.0;
  static const double paddingOrMargin21 = 21.0;
  static const double paddingOrMargin22 = 22.0;
  static const double paddingOrMargin23 = 23.0;
  static const double paddingOrMargin24 = 24.0;
  static const double paddingOrMargin25 = 25.0;
  static const double paddingOrMargin27 = 27.0;
  static const double paddingOrMargin28 = 28.0;
  static const double paddingOrMargin30 = 30.0;
  static const double paddingOrMargin32 = 32.0;
  static const double paddingOrMargin35 = 35.0;
  static const double paddingOrMargin50 = 50.0;

  /// The browser's heading margins: `h2` 0.83em of 19px, `h3` 1em of 15.21px.
  static const double paddingOrMargin15_77 = 15.77;
  static const double paddingOrMargin15_21 = 15.21;

  ///endregion padding or margin

  ///region position (top / right / bottom / left offsets)
  static const double position0 = 0.0;
  static const double position8 = 8.0;
  static const double position10 = 10.0;
  static const double position12 = 12.0;
  static const double position15 = 15.0;
  static const double position16 = 16.0;
  static const double position17 = 17.0;
  static const double position18 = 18.0;
  static const double position30 = 30.0;

  /// `.pin span {bottom:30px}` measured from the pin box (24px): 30 + the 3px border.
  static const double position33 = 33.0;
  static const double position45 = 45.0;
  static const double position70 = 70.0;

  ///endregion position

  ///region gap
  static const double gap0 = 0.0;
  static const double gap3 = 3.0;

  /// `.status:before {margin-left:4px}`
  static const double gap4 = 4.0;
  static const double gap5 = 5.0;
  static const double gap6 = 6.0;
  static const double gap7 = 7.0;
  static const double gap8 = 8.0;
  static const double gap9 = 9.0;
  static const double gap10 = 10.0;
  static const double gap12 = 12.0;
  static const double gap13 = 13.0;
  static const double gap14 = 14.0;
  static const double gap15 = 15.0;
  static const double gap16 = 16.0;
  static const double gap18 = 18.0;
  static const double gap20 = 20.0;
  static const double gap25 = 25.0;
  static const double gap35 = 35.0;
  static const double gap45 = 45.0;

  ///endregion gap

  ///region map reveal
  /// The comet head (glow and core) and the travelling light.
  static const double mapCometGlow = 26.0;
  static const double mapCometCore = 10.0;
  static const double mapCometCoreBorder = 2.5;
  static const double mapCometBlur = 10.0;

  ///endregion map reveal

  ///region radius
  static const double radius3 = 3.0;
  static const double radius4 = 4.0;
  static const double radius5 = 5.0;
  static const double radius6 = 6.0;
  static const double radius7 = 7.0;
  static const double radius8 = 8.0;
  static const double radius9 = 9.0;
  static const double radius10 = 10.0;
  static const double radius11 = 11.0;
  static const double radius12 = 12.0;
  static const double radius13 = 13.0;
  static const double radius14 = 14.0;
  static const double radius18 = 18.0;
  static const double radius25 = 25.0;
  static const double radius40 = 40.0;

  ///endregion radius

  ///region border
  static const double border0 = 0.0;
  static const double border1 = 1.0;
  static const double border2 = 2.0;
  static const double border3 = 3.0;

  /// Stroke of Chrome's `<select>` arrow (measured).
  static const double selectArrowStroke = 2.4;
  static const double border7 = 7.0;

  /// A 1px `dashed` border as Chrome draws it: 3px dashes, 3px gaps.
  static const double dashLength = 3.0;

  /// Keyboard focus outline (the browser default width for `outline-color:#34a853`).
  static const double focusRing = 2.0;

  /// `border-collapse:collapse`: a 1px border between two table rows counts half in each.
  static const double tableBorderHalf = 0.5;

  ///endregion border

  ///region icon size
  static const double iconSize0 = 0.0;
  static const double iconSize13 = 13.0;
  static const double iconSize14 = 14.0;
  static const double iconSize15 = 15.0;
  static const double iconSize16 = 16.0;
  static const double iconSize17 = 17.0;
  static const double iconSize18 = 18.0;
  static const double iconSize19 = 19.0;
  static const double iconSize20 = 20.0;
  static const double iconSize21 = 21.0;
  static const double iconSize22 = 22.0;

  /// Lucide default size (an icon without a `size` prop).
  static const double iconSize24 = 24.0;
  static const double iconSize27 = 27.0;

  ///endregion icon size

  ///region width
  /// Hidden sidebar (`display:none` at ≤650).
  static const double width0 = 0.0;
  static const double width2 = 2.0;
  static const double width4 = 4.0;
  static const double width5 = 5.0;
  static const double width6 = 6.0;
  static const double width8 = 8.0;
  static const double width9 = 9.0;
  static const double width20 = 20.0;
  static const double width21 = 21.0;
  static const double width24 = 24.0;
  static const double width26 = 26.0;
  static const double width27 = 27.0;
  static const double width28 = 28.0;
  static const double width30 = 30.0;
  static const double width32 = 32.0;
  static const double width33 = 33.0;
  static const double width34 = 34.0;
  static const double width36 = 36.0;
  static const double width42 = 42.0;
  static const double width43 = 43.0;
  static const double width74 = 74.0;
  static const double width80 = 80.0;
  static const double width90 = 90.0;
  static const double width100 = 100.0;
  static const double width109 = 109.0;
  static const double width110 = 110.0;
  static const double width128 = 128.0;
  static const double width145 = 145.0;
  static const double width170 = 170.0;
  static const double width180 = 180.0;
  static const double width185 = 185.0;
  static const double width220 = 220.0;
  static const double width224 = 224.0;
  static const double width240 = 240.0;
  static const double width250 = 250.0;
  static const double width256 = 256.0;
  static const double width260 = 260.0;
  static const double width280 = 280.0;
  static const double width286 = 286.0;
  static const double width300 = 300.0;
  static const double width320 = 320.0;
  static const double width350 = 350.0;
  static const double width360 = 360.0;
  static const double width380 = 380.0;
  static const double width440 = 440.0;
  static const double width800 = 800.0;

  /// Chrome's own width of an `<input>` whose `width` cannot be resolved (`size=20`), at 11px / 13px:
  /// what a `width:100%` field adds to the widest width of a table column.
  static const double inputDefaultWidth11 = 159.0;
  static const double inputDefaultWidth13 = 184.0;
  static const double width1900 = 1900.0;

  ///endregion width

  ///region height
  static const double height2 = 2.0;
  static const double height4 = 4.0;
  static const double height6 = 6.0;
  static const double height8 = 8.0;
  static const double height9 = 9.0;
  static const double height15 = 15.0;
  static const double height17 = 17.0;
  static const double height18 = 18.0;
  static const double height20 = 20.0;
  static const double height22 = 22.0;
  static const double height24 = 24.0;
  static const double height26 = 26.0;
  static const double height27 = 27.0;
  static const double height32 = 32.0;
  static const double height34 = 34.0;
  static const double height35 = 35.0;
  static const double height37 = 37.0;
  static const double height43 = 43.0;
  static const double height48 = 48.0;
  static const double height60 = 60.0;
  static const double height66 = 66.0;
  static const double height76 = 76.0;
  static const double height109 = 109.0;
  static const double height128 = 128.0;
  static const double height130 = 130.0;
  static const double height145 = 145.0;
  static const double height160 = 160.0;
  static const double height170 = 170.0;
  static const double height256 = 256.0;
  static const double height300 = 300.0;
  static const double height310 = 310.0;
  static const double height330 = 330.0;
  static const double height400 = 400.0;
  static const double height440 = 440.0;
  static const double height450 = 450.0;
  static const double height500 = 500.0;
  static const double height520 = 520.0;
  static const double height650 = 650.0;
  static const double height670 = 670.0;
  static const double height720 = 720.0;
  static const double height750 = 750.0;
  static const double height800 = 800.0;
  static const double height850 = 850.0;

  ///endregion height

  ///region letter spacing
  static const double letterSpacingTight = -1.0;
  static const double letterSpacingNone = 0.0;
  static const double letterSpacingWide = 2.0;

  /// Any letter spacing makes Flutter place Arimo (Arial) glyphs at their exact widths, as Chrome does; with none
  /// it rounds each one up at small sizes (+0.25px a glyph at 9px). A spacing too small to see turns that on.
  static const double letterSpacingExactGlyphs = 0.001;

  ///endregion letter spacing

  ///region line height
  /// Alexandria's `hhea` ascent and descent (968 / 251 per 1000 units): Chrome rounds each for `line-height:normal`
  /// (see AppTextStyle.normalLine).
  static const double alexandriaAscent = 0.968;
  static const double alexandriaDescent = 0.251;

  /// Descent of the 13px body strut (round(13 × 0.251)): the room an inline icon on the baseline keeps below it.
  static const double strutDescent13 = 3;

  /// The browser's `font-size:smaller` (a `<small>` without a size): the parent size divided by 1.2.
  static const double fontSmallerRatio = 1.2;

  /// Arimo (Arial) `hhea` metrics per em (1854, 434 and a 67 line gap over 2048): Chrome's normal line rounds
  /// the three separately (10px → 11, 16px → 18).
  static const double arimoAscent = 1854 / 2048;
  static const double arimoDescent = 434 / 2048;
  static const double arimoLineGap = 67 / 2048;
  static const double lineHeight1_7 = 1.7;
  static const double lineHeight1_8 = 1.8;
  static const double lineHeight1_9 = 1.9;
  static const double lineHeight2 = 2.0;

  ///endregion line height

  ///region effects
  /// `.overlay` backdrop-filter blur.
  static const double blur4 = 4.0;

  /// `.brand-icon` rotation, in degrees.
  static const double brandIconRotation = -4.0;

  /// `.tiles` filter.
  static const double tilesSaturation = 0.35;
  static const double tilesBrightness = 1.03;

  ///endregion effects
}
