# Parity Record: Polish and Parity (FR-015)

**What this is**: the measured comparison of every screen, overlay and state with the running original, at
650, 1000, 1200 and 1600 px wide (1200 px tall), done on 2026-10-23. It is a verification record, not a
requirements checklist.

## Method

- **The original**: `reference/web/app/page.tsx` and `globals.css`, unchanged, built with esbuild (React
  19.2.0, `lucide-react` 1.60.0, the same glyphs as `lucide_icons_flutter` 4.0.1) and run in headless
  Chrome. Its `/api/network` is answered "nothing saved", so it shows its demo data (research R1).
  - Fonts: the bundled Alexandria; Arimo for Arial (001 deviation).
  - Map tiles are blocked in both apps, so both show the tile error banner.
- **This app**: the release build of `test/manual/parity_main.dart`, which is the real app plus a read-out
  of its render tree.
- **What is compared**:
  - **Texts**: every text node of the original (`Range.getClientRects`, one box per line) is matched to
    this app's text span with the same text, closest first. The vertical center, the edges and the width of
    the first line are compared.
    - Pass: center within 1 px, one edge within 1 px, width within 1 px (or 0.5 %), same line count.
  - **Boxes**: every element with a background or a border is matched to this app's box with the same
    colors (closest first), and all four sides are compared.
    - Pass: each side within 1 px.
- **Overlays**: each is opened by a click (the DOM `click()` in the original; a real pointer click in this
  app):
  - the new-route modal;
  - the new-city modal;
  - the phone preview;
  - a toast (deleting Aleppo).

  The confirmation dialog is not compared: the original's is the browser's own `confirm()`, and ours is the
  in-app dialog of deviation 1 (phase 001).
- The scripts are `parity_probe.mjs`, `cdp.mjs`, `orig/` and `pair.mjs` (side-by-side crops) in the session
  scratchpad.

## Results (final run)

**How to read the table**:
- "Texts" is the number of texts matched; "off" is how many failed before the notes below.
- A "—" in a "remaining" column means none: everything that failed is explained by the notes below the
  table.

| Screen / overlay | Width | Texts | Off | Remaining text differences | Boxes | Remaining box differences |
|---|---|---|---|---|---|---|
| dashboard | 650 | 57 | 0 | — | 34 | — |
| dashboard | 1000 | 58 | 0 | — | 36 | — |
| dashboard | 1200 | 74 | 0 | — | 42 | — |
| dashboard | 1600 | 78 | 0 | — | 42 | — |
| routes | 650 | 70 | 35 | — (all D4 of 006, note 2) | 49 | `.editor`, `.map-area` 9 px taller (D4 of 006) |
| routes | 1000 | 73 | 1 | — (select, note 1) | 52 | — |
| routes | 1200 | 89 | 1 | — (select, note 1) | 58 | — |
| routes | 1600 | 89 | 1 | — (select, note 1) | 58 | — |
| editor | 650 | 64 | 1 | — (select, note 1) | 51 | — |
| editor | 1000 | 65 | 1 | — (select, note 1) | 53 | — |
| editor | 1200 | 81 | 1 | — (select, note 1) | 58 | — |
| editor | 1600 | 81 | 1 | — (select, note 1) | 58 | — |
| cities | 650 | 26 | 0 | — | 16 | — |
| cities | 1000 | 27 | 0 | — | 18 | — |
| cities | 1200 | 43 | 0 | — | 24 | — |
| cities | 1600 | 43 | 0 | — | 24 | — |
| settings | 650 | 21 | 0 | — | 10 | — |
| settings | 1000 | 22 | 0 | — | 12 | — |
| settings | 1200 | 38 | 0 | — | 18 | — |
| settings | 1600 | 38 | 0 | — | 18 | — |
| new-route modal | 650 | 73 | 35 | — (the routes screen behind it, note 2) | 54 | the screen behind it (D4) |
| new-route modal | 1000 | 76 | 1 | — (select, note 1) | 57 | — |
| new-route modal | 1200 | 92 | 1 | — (select, note 1) | 63 | — |
| new-route modal | 1600 | 92 | 1 | — (select, note 1) | 63 | — |
| new-city modal | 650 | 30 | 0 | — | 22 | — |
| new-city modal | 1000 | 31 | 0 | — | 24 | — |
| new-city modal | 1200 | 47 | 0 | — | 30 | — |
| new-city modal | 1600 | 47 | 0 | — | 30 | — |
| phone preview | 650 | 90 | 36 | the sheet's last line 1.29 px wider (note 3); the rest is the screen behind it | 71 | the screen behind it (D4) |
| phone preview | 1000 | 93 | 2 | the sheet's last line 1.29 px wider (note 3) | 73 | — |
| phone preview | 1200 | 109 | 2 | the sheet's last line 1.29 px wider (note 3) | 80 | — |
| phone preview | 1600 | 109 | 2 | the sheet's last line 1.29 px wider (note 3) | 80 | — |
| toast | 650 | 27 | 0 | — | 17 | — |
| toast | 1000 | 28 | 0 | — | 19 | — |
| toast | 1200 | 44 | 0 | — | 25 | — |
| toast | 1600 | 44 | 0 | — | 25 | — |

**Notes**:
1. **Select text**: a native `<select>` draws its text where the DOM cannot measure it, so the probe
   compares against an estimated box. Side-by-side crops at 4× (`pair.mjs`) show that the text, the arrow
   and the box of both selects match to the pixel after this phase's select fix.
2. **Deviation D4 of phase 006**: at ≤650 the map area grows to fit the map and its bottom bar. In the
   original, the bar overflows the 500 px box by 9 px and covers the top of the details pane. Everything
   under the map is therefore 9 px lower here, and it is otherwise identical.
3. **Text shaping**: the em dash in "معاينة بيانات المسار — ليست رحلة محسوبة بين وجهتين" makes that 220 px
   line 1.29 px wider (0.6 %) in Flutter's text shaper. Every other text is within 1 px or 0.5 %.

**Not counted as differences** (the probe lists them, they are measuring limits):
- **Texts split differently**: the original splits some texts into several DOM nodes ("7" + " نقاط") where
  this app draws one span. They are reported as "missing" and checked on the crops instead.
- **Fields**: this app's field borders are painted by the field itself, not by a box the probe reads.
- **The 650 px sidebar**: at 650 px it is drawn 0 px wide and clipped, but its boxes still exist in the
  tree.

## What this phase fixed

Each fix was found by this comparison:

| Area | Difference found | Fix |
|---|---|---|
| Every text | Lines taller than Chrome's `line-height:normal`, about 1 px per line | Chrome's normal line for Alexandria and Arimo (Arial) on every catalogue style (`AppTextStyle.normalLine`, R6) |
| Paragraphs with a fractional line height (`p` 22.8 px at 12 px…) | Flutter rounds each line to whole pixels (+0.2 px per paragraph), and splits the leading evenly where Chrome floors the top half | `AppCssLineLayout`: the CSS height and Chrome's text position |
| Sidebar | Content 1 px too wide (border-box); nav items 4 px apart too much (collapsing margins); the tip 3 px short (inline icon strut) | border inset, collapsed margins, the strut descent |
| Sidebar at 1001–1200 | The brand and workspace icons do not shrink (CSS `flex-shrink`); "إعدادات الرحلات" does not wrap | `AppFlexShrinkRowLayout`, a wrapping nav label |
| Sample banner | 4 px taller: the inline badge's vertical padding grew the line | the badge painted as an inline background |
| `h1` | 2–3 px wider: Chrome applies `letter-spacing` to the spaces of Arabic text only | `AppTextStyle.arabicLetterSpacing` |
| Arial (Arimo) texts | About 0.25 px wider per glyph at small sizes (Flutter rounds the glyph widths when there is no spacing) | an invisible letter spacing that switches Flutter to exact glyph widths |
| Profile avatar | 13 px letter instead of the inherited 11 px | `AppAvatarLayout(fontSize)` |
| Route cards at ≤1200 | Text block 1.5 px high: the `<b>` line keeps the 13 px strut | `AppTextStyle.bodyStrut` |
| List heading count | 1.5 px low: flex `align-items:stretch` puts it at the top | top alignment |
| Read points | 15 px low: the hint's and the list's margins collapse | the collapsed margin |
| Details pane at ≤1000 | Its right border was missing | both borders |
| Map | The error banner was under the tools, and pins were under every overlay (`.pin {z-index:3}`) | the original's DOM order, pins on top, with tool presses kept apart from map presses |
| Modals | 10–20 px short: the inline button's margin does not collapse | the extra margin |
| Phone preview at ≤650 | 800 px instead of `85vh` | `85vh` at ≤650 |
| Preview tags | 11 px instead of `font-size:smaller` (9.17 px) | the smaller size |
| Selects | Lucide chevron instead of Chrome's arrow; text 4 px off; pointer cursor | Chrome's arrow, its 4 px inner start, the default cursor |
| Button focus ring | A ring after a mouse click moved the focus by code (Chrome shows none) | the ring only for focus that comes with a key |
