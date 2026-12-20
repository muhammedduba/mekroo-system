# UI Contract: Route Editor

Every value comes from `reference/web/app/globals.css` (selector in brackets). "≤W" means the
`@media(max-width:Wpx)` rule; the cascade winner is noted where a less specific rule loses.

## Toolbar [`.toolbar`, `.edit-indicator`]

| Part | Value |
|---|---|
| Row | space between, centered, gap 15; 22 px above (less the 20 / 15 px already above), 16 px below |
| ≤650 | column, stretched, gap 15 |
| Back button | `.button`: ArrowUpRight 17, "العودة إلى عرض المسارات"; 11 × 14 px padding, 11 px (10 / 10 px at ≤1200); full width at ≤650 |
| Indicator | 10 px `#91a095`; 9 px at ≤650 |

## Frame [`.editor`, `.editor.edit-screen`]

| Width | Columns | Frame minimum |
|---|---|---|
| > 1200 | `minmax(350px,1fr) 360px` (also at ≥1550: `.editor.edit-screen` beats `.editor`) | 670; 720 at ≥1550 |
| ≤1200 | `minmax(280px,1fr) 300px` | 670 |
| ≤1000 | `1fr`: map area, then details | 670 |
| ≤650 | `1fr` | 670 |

White, 1 px `#e1e7e3` border, 12 px radius, clipped. Both panes stretch to the row.

## Map area [`.map-area`, `.edit-screen .map`, `.edit-screen .map-area`]

| Width | Map minimum | Area |
|---|---|---|
| > 650 | 650 (`.edit-screen .map` beats the ≤1000 `.map` 500) | the row height |
| ≤650 | 450 | 520 |

Mode: adding while add mode is on, else editable. Bottom bar of phase 006 (time and km hidden at
≤1200).

## Details pane [`.details`, `.edit-screen .details`]

| Width | Value |
|---|---|
| > 1000 | 1 px `#e4eae5` right border, 0 × 18 px padding, `max-height:850px` (beats the ≥1550 `.details` 800), own scroll |
| ≤1000 | full width, 1 px top border, no limit |

## Form

| Part | Value |
|---|---|
| Heading [`.details-heading`] | 18 px vertical padding, 12 px; "تفاصيل المسار" bold; Trash2 16 danger icon button (5 px padding, `#8f9c94`, hover `#c25555`) |
| Name [`.details>label`] | label 11 px `#687970`, field 7 px below; 14 px below; + 10 px above at ≤650 |
| Fields [`.details input, .details select`] | 10 px, 9 px padding, 1 px `#e1e7e4` border, 8 px radius, white |
| Rows [`.two-col`] | 2 × 1fr, gap 10, margin 10 px 0 (collapsing) |
| Colour [`.details input[type=color]`] | 35 px tall, 4 px padding; Chrome swatch wrapper 4 × 2 px; swatch 1 px `#777777` border |
| Status | select: "مسودة" (draft), "نشط" (active) |
| Speed | number, 1–120 |

## Points

| Part | Value |
|---|---|
| Heading [`.points-heading`] | 1 px `#e7ece7` top border, 19 px margin and padding, 11 px; "نقاط المسار" bold + count 9 px `#9aaba0` (5 px after a space) |
| Toggle [`.button.small`] | 7 × 9 px padding, 10 px; Plus 15 "إضافة نقطة" / primary Check 15 "إنهاء الإضافة" |
| Hint [`.hint`] | 8 px, 10 px above, 15 px below |
| List [`.points.bottom-up`] | flex column-reverse, gap 0, one column at every width (beats the ≤1000 / ≤650 `.points` grid) |
| Card [`.point`] | 1 px `#e4eae5` border, 8 px radius, 8 px padding, 8 px margin above and below (no collapse: 16 px between cards) |
| Top row [`.point-top`] | gap 7, centered |
| Badge [`.point-index`] | 20 × 20 circle, 1 px `#d9e8dd` border, Arial 11, route colour |
| Name [`.point-top input`] | bare: no border, transparent, 4 × 0 px padding, 10 px |
| Delete point [`.icon-button`] | X 14, 5 px padding, `#8f9c94` |
| Meta row [`.point-meta`] | 27 px start padding, gap 3; role 8 px `#9ba79e` at the start (`margin-left:auto`) |
| Arrows [`.point-meta button`] | ArrowUp 13 / ArrowDown 13, 3 px padding, `#84998a`; disabled: 40% opacity, not-allowed |
| Disclosure [`.point details`, `.point summary`] | 9 px `#9ba99f`, 8 × 2 × 0 px padding; summary 8 px, pointer; open: `.two-col` lat / lng, then the stop label |
| Note [`.estimate-note`] | flex, gap 8, start-aligned, 17 px vertical margin, `#9bac9f`; Clock 15; text 8 px, line height 1.9 |

## Empty state [`.empty`]

MapPin and "اختر مسارًا أو أنشئ مسارًا جديدًا لبدء الرسم." (the phase 006 `AppEmptyLayout` box).
