# Contract: Shared controls

These are the public widget APIs that phases 003–008 consume. All of them live in
`lib/app/configs/layouts/`. Every visual value comes from `AppColors`, `AppDimensions`,
`AppConstants` or `AppTextStyle`, and the CSS origin is given next to each control.

## AppPressableLayout

`.button`/`nav button`/`.route-card` interaction base.

```dart
AppPressableLayout({
  required Widget child,
  required VoidCallback? onTap,      // null → disabled (no hover, no press, cursor forbidden)
  AppPressEffect effect = AppPressEffect.scale,
  double scale = 0.97,
  ValueChanged<bool>? onHover,
  FocusNode? focusNode,
  bool autofocus = false,
  String? semanticsLabel,
})
```

- **Cursor**: `SystemMouseCursors.click` when enabled, `forbidden` when disabled.
- **Keyboard**: Enter and Space activate when focused. It is wrapped in `AppFocusRingLayout`.
- **Press**: `AnimatedScale` over `AppConstants.pressDuration`, skipped when
  `context.reduceMotion` is true.

## AppFocusRingLayout

`outline-color:#34a853`.

```dart
AppFocusRingLayout({required Widget child, required bool visible, double radius = 8})
AppFocusRingLayout.forNode({required Widget child, required FocusNode focusNode, bool keyboardOnly = true, double radius = 8})
```

- Draws a 2px `AppColors.focus` outline outside the child when `visible` is true.
- `forNode` follows a focus node: with `keyboardOnly` (buttons, selects) the outline shows
  only in the traditional (keyboard) highlight mode; text inputs pass `keyboardOnly: false`
  and show it on any focus.

## AppButtonLayout

`.button`, `.button.primary`, `.button.small`.

```dart
AppButtonLayout({
  required String label,             // already translated
  required VoidCallback? onPressed,  // null → disabled (opacity 0.4)
  AppButtonVariantEnum variant = AppButtonVariantEnum.normal, // normal | primary
  bool isSmall = false,
  IconData? icon,                    // Lucide icon, placed before the label (RTL: right side)
  double? iconSize,                  // default 17 (page actions use 17/18, small uses 15)
  bool expanded = false,             // width:100% cases (.modal>.button, .edit-route-button)
  Widget? trailing,                  // e.g. ChevronLeft after label ("عرض المسارات")
})
```

| State | normal | primary |
|---|---|---|
| rest bg / border / text | #fff / #dfe7e1 / inherit (#17332b) | #2e9d52 / #2e9d52 / #fff, shadow 0 2px 3px #2e9d5212 |
| hover bg | #f3f8f4 | #278947 |
| disabled | opacity 0.4, cursor not-allowed, no hover | same |

Sizes:

| Variant | Padding | Font |
|---|---|---|
| Default | 11px × 14px | 11px |
| ≤1200 | 10px | 10px |
| Small | 7px × 9px | 10px |

All variants share an 8px radius and an 8px gap, and the label never wraps.

## AppTextFieldLayout

`label` + `input`.

```dart
AppTextFieldLayout({
  String? label,                     // 11px #687970, field 7px below
  required String value,
  required ValueChanged<String> onChanged,
  String? placeholder,
  int? maxLength,
  bool autofocus = false,
  TextDirection? textDirection,      // TextDirection.ltr for codes
  bool dense = false,                // .details input: 10px text, 9px padding
  AppTextFieldStyleEnum style = AppTextFieldStyleEnum.outlined, // outlined | bare (.point-top input, .search input)
  String? semanticsLabel,            // aria-label
  ValueChanged<String>? onSubmitted,
})
```

- **Field style**: 1px #e1e7e4 border, 8px radius, 11px padding, white fill, #213d33 text
  (13px). The focus ring shows on any focus.

## AppSelectLayout<T>

`select`, `.city-select select`.

```dart
AppSelectLayout<T>({
  String? label,
  required T value,
  required List<AppSelectItem<T>> items,   // AppSelectItem(value, label)
  required ValueChanged<T> onChanged,
  bool dense = false,
  AppSelectStyleEnum style = AppSelectStyleEnum.bordered, // bordered | bare (transparent, w600, 90px)
  String? semanticsLabel,                  // aria-label "اختر المدينة"
})
```

## AppNumberFieldLayout

`input[type=number]` with the original `onChange` clamp.

```dart
AppNumberFieldLayout({
  String? label,
  required num value,
  required ValueChanged<num> onChanged,  // receives clamp(Number(text)) — never NaN
  num? min, num? max,                    // null → unbounded (e.g. transfer has no JS clamp)
  num step = 1,                          // Arrow Up/Down step
  bool dense = false,
  String? semanticsLabel,
})
```

- **Commit rule**: `AppNumberParser.clamp(AppNumberParser.jsNumber(text), min, max)`. It is
  a pure function and is unit-tested against the JS semantics.
- **Typing**: while the field is focused, the text is not rewritten as long as
  `jsNumber(text)` equals the value.

## AppIconButtonLayout

`.icon-button`, `.danger:hover`.

```dart
AppIconButtonLayout({
  required IconData icon,
  required VoidCallback? onPressed,
  required String tooltip,               // original title=""
  double size = 16,
  bool isDanger = false,                 // hover #c25555
})
```

- **Style**: 5px padding, transparent, #8f9c94, with a hover color transition over
  `hoverDuration`.

## AppPanelLayout

`.panel`.

```dart
AppPanelLayout({required Widget child, EdgeInsetsGeometry? padding, double? maxWidth})
```

- **Style**: padding 24 (15 at ≤650), white, 1px #e0e8e2 border, 12px radius, min height
  300, horizontal scroll inside when the content is wider.
- **`maxWidth`**: used by `.settings` (800).

## AppLiveDotLayout

`.live-dot`, `.save-state i`.

```dart
AppLiveDotLayout({Color color = AppColors.live, double size = 6})
```

## Toasts

`configs/utils/toasts/messages_toasts.dart`

```dart
void showToast(String text);          // .toast, 4s, onlyOne, bottom center 30px, animated
void showSuccessToast(String text);   // alias kept for Mekroo parity (same look: original has one toast style)
```

## Confirmation dialog

`configs/utils/show_alert_dialog.dart`

```dart
Future<bool> showAlertDialog({
  required BuildContext context,
  required String title,                 // e.g. AppStrings.confirmDeleteRoute.tr
  String? content,
  String? defaultActionText,             // default AppStrings.confirmYes.tr
  String? cancelActionText,              // default AppStrings.confirmCancel.tr
})
```

- **Result**: true only when the confirm button is pressed. Esc, the barrier, the X and
  cancel all return false.

## Motion helpers

- `AppFadeSlideIn({int index = 0, required Widget child})`: as in Mekroo, and
  reduced-motion aware.
- `AppSizeFade({required double factor, Axis axis, AlignmentGeometry alignment, required Widget child})`:
  copied as is.
- `extension AppMotionExtension on BuildContext { bool get reduceMotion; Duration motion(int ms); }`:
  `motion(ms)` returns `Duration.zero` when motion is reduced.
