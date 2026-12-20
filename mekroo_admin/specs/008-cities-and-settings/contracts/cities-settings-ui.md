# UI Contract: Cities and Settings

Values from `reference/web/app/globals.css`, checked against a render of the original markup in
headless Chrome. Positions are relative to the panel's top-right corner (`top`, `rOff` = distance
from the panel's right edge), in CSS px.

## Cities panel

| Item | Rule | Value |
|---|---|---|
| Panel | `.panel` | white, 1 px `#e0e8e2`, radius 12, padding 24 (15 at ≤650), min height 300, `overflow:auto` |
| Heading | `.panel-heading` | space between, centred, 20 below; h2 19 px bold, no margin; primary button + Plus 18 |
| Table | `table` | width 100%, collapsed borders, right-aligned |
| Header cell | `th` | 10 px bold `#98a49b`, padding 15, bottom border 1 px `#e6ece7`, middle |
| Body cell | `td` | padding 18 × 15, bottom border 1 px `#edf1ed`, middle |
| Name field | `td input` | 13 px, padding 11, 40 tall, `min(cell, 180)` |
| Coordinates | `.two-col` | 2 × 1fr, gap 10, margin 10 0; labels 11 px `#687970`; fields 11 px, 38 tall, ≤180, 7 above |
| View button | `.button`, `td .button` | 11 px, padding 11 × 14 (10 / 10 px at ≤1200), ChevronLeft 14 after the text, margin-left 10 |
| Delete | `.icon-button.danger` | padding 5, Trash2 16, `#8f9c94`, hover `#c25555` |

### Measured geometry (demo network: حلب, دمشق)

| Width | Panel w × h | Table w × h | Header h | Row h | Columns (content + 30) |
|---|---|---|---|---|---|
| 1550 | 1251 × 360 | 1201 × 248 | 43.5 | 102 | 262.38 / 120.73 / 579.73 / 238.16 |
| 1200 | 964 × 399 | 914 × 289 | 56.5 | 116 | 201.48 / 95.36 / 442.67 / 174.48 |
| 1000 | 875 × 399 | 825 × 289 | 56.5 | 116 | 178.30 / 91.89 / 384.53 / 170.28 |
| 650 | 611 × 381 | 579 × 289 | 56.5 | 116 | 114.20 / 82.28 / 223.84 / 158.67 |
| 360 | 321 × 424 (scrolls: 426 wide) | 395.67 × 317 | 56.5 | 130 | 66.44 / 75.14 / 104.09 / 150.00 |

First row details (top / height / width / rOff):

| Width | Name field | Lat label | Lat field | View button | Delete |
|---|---|---|---|---|---|
| 1550 | 161.5 / 40 / 180 / 40 | 159 / 45 / 269.86 / 423.11 (text 178) | 166 / 38 / 180 / 476.11 | 162.5 / 38 / 124.59 / 1002.84 | 164.5 / 26 / 26 / 1137.44 |
| 1200 | 179.5 / 40 / 171.48 / 40 | 170 / 59 / 201.33 / 336.84 | 191 / 38 / 180 / 336.84 | 168.5 / 36 / 110 / 779.52 | 204.5 / 26 / 26 / 779.52 |
| 1000 | 179.5 / 40 / 148.30 / 40 | 170 / 59 / 172.27 / 310.19 | 191 / 38 / 172.27 / 310.19 | 168.5 / 36 / 110 / 694.72 | 204.5 / 26 / 26 / 694.72 |
| 650 | 170.5 / 40 / 84.20 / 31 | 161 / 59 / 91.92 / 227.48 | 182 / 38 / 91.92 / 227.48 | 159.5 / 36 / 110 / 451.33 | 195.5 / 26 / 26 / 451.33 |
| 360 | 177.5 / 40 / 36.44 / 31 | 161 / 73 / 33.23 / 172.58 | 196 / 38 / 33.23 / 172.58 | 166.5 / 36 / 110 / 276.67 | 202.5 / 26 / 26 / 276.67 |

Tolerance: 1 px (text metrics).

## City modal

| Item | Value (1550; ≤650 in brackets) |
|---|---|
| Modal | 440 wide, padding 30 [22], radius 18, `0 20px 80px #0002` |
| Heading | top 30 [22], 34 tall; h2 "إضافة مدينة"; X 24 |
| Name label | top 84 [76], 59 tall (field 38 at 105 [97]) |
| Two-col | top 163 [155], 59 tall; fields 185 [193] wide, 10 apart |
| Button | top 252 [244], full width, 38 (35 at ≤1200) |
| Modal height | 320 (317 at ≤1200, 301 at ≤650) |

Messages (Arabic Chrome): "يُرجى ملء هذا الحقل.", "يُرجى إدخال عدد.",
"يجب أن تكون القيمة أقل من أو تساوي {٨٥|١٨٠}.", "يجب أن تكون القيمة أكبر من أو تساوي {-٨٥|-١٨٠}.".

## Settings panel

| Item | top / height / width (1550) | Notes |
|---|---|---|
| Panel | — / 503.16 / 800 | `.settings` max 800 (fills below 850); ≤650: 611 wide, 505.95 tall |
| h2 | 25 / 23 / 750 | 19 px bold |
| p | 63.77 / 22.8 | 12 px, line 1.9, `#84918b` |
| label + field | 111.56 / 59 / 280; field 132.56 / 38 | 11 px |
| info box | 198.56 / 141.59 / 750 | padding 20, radius 10, `#f3f8f2` |
| info h3 / p / p | 218.56 / 250.56 / 285.36 | h3 14 px bold, 18 tall |
| h3 mobile | 368.16 / 19 | 15.21 px bold |
| p mobile | 402.36 / 22.8 (45.59 at 650) | |
| export button | 437.16 / 41 (39 at ≤1200) / 160.36 (142.78) | Download 17 |
