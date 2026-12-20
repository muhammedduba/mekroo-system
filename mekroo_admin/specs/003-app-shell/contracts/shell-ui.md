# Contract: Shell UI (parity with `Home()` frame)

Each row maps a part of the original to the widget that owns it. The values come from the
`globals.css` rules named in the first column.

| CSS / JSX | Owner | Content |
|---|---|---|
| `aside.sidebar` | `ShellSidebarView` | white, 1 px #e5eae7 left border, fixed right, full height, z above main |
| `.brand` / `.brand-icon` | `ShellSidebarView` (`_Brand`) | 42×48 gradient 150° #7fd670 → #28b790, radius 14, rotated −4°, BusFront 27 px. Title "مكــروو" 30 px (25 at ≤1200), letter spacing −1. Caption "لوحة التحكم" 10 px #8d9993, 5 px top margin. |
| `.workspace` | `_WorkspaceCard` | border #e8eeea, radius 10, padding 12×8, gap 9. Icon 30×32 radius 7 #eef4f0 / #3c7558 "م". Text 11 px (9 at ≤1200) with a 9 px caption #99a39e. ChevronLeft 16. |
| `.nav-label` | sidebar | "مساحة الإدارة" 10 px #a0aaa4, margin 32 14 13 |
| `nav button` | `ShellNavItemView` | padding 15×13 (16 at ≤1000, centered, icon only), radius 9, margin 4 0, gap 12, 12 px #738179. Active: background #eaf6ee, #258549, weight 600. Dot 6 px #34a853, at the far left. |
| `.side-tip` | `_SideTip` | margin-top auto, padding 21×14, gradient 140° #eff8f2 → #f6f9f5, border #e6efe7, radius 13. Layers 22 #4d9a68. Title 11 px with 12 px vertical margins. Text 10 px. Link 10 px #31864b with ArrowUpRight 15, gap 10. |
| `.profile` | `_Profile` | margin 23 3 0, gap 10, 11 px. Avatar 34 px (shared). Name with a 9 px caption. Live dot at the far left. |
| `header` | `ShellHeaderView` | height 76 (60), white, bottom border #e6ebe8, x-padding 32 (18) |
| `.breadcrumb` | header | "مساحة العمل", ChevronLeft 14, then the screen name. Gap 12, 11 px #9aa49f. The name is #4c6459 weight 400. |
| `.save-state` | `_SaveStatePill` | 10 px (8 at ≤650) #7d8d82, gap 7. Dot 6 px #39aa65, or #d99936 when unsaved. |
| `.avatar` | `_Avatar` | 34 px circle, background #e7f0e9, 3 px white border, 1 px #dce6df ring, "م" #668475 |
| `.page-heading` | `ShellPageHeadingView` | gap 18, margin-bottom 20. Eyebrow 10 px Arial, letter spacing 2, #8c9d92, mb 12. h1 27 (22) weight 600, letter spacing −1, mb 10. Subtitle 11 px, line height 1.9, #84918b. |
| `.actions` | heading | Export (Download 17) and Save (Save 17, primary). Gap 10 (6). |
| `.error` | `ShellBannersView` | padding 14, background #fff0ed, border #edcfc8, color #a34e40, radius 7, 11 px, mb 15. Link underlined, start margin 20. |
| `.sample` | `ShellBannersView` | background #f1f7f0, border #e4ecdf, radius 7, padding 10×12, #7b8873, 10 px, line height 1.7, mb 20. Badge #557d4b on #e4eedf, radius 4, padding 4×7, end margin 9. |
| `footer` | `ShellFooterView` | space-between, 9 px #a7b0aa, padding 25 0. The second text is hidden at ≤650. |
| `.toast` | 001 `showToast` | unchanged |

## Interaction

| Element | Cursor | Focus ring | Press feedback | Semantics |
|---|---|---|---|---|
| brand | pointer | yes | yes | link "مكــروو لوحة التحكم" |
| nav item | pointer | yes | yes | button, selected when active, label = name |
| side-tip link | pointer | yes | yes | link |
| export / save | pointer (not-allowed when disabled) | yes | yes | button, disabled state |
| sign-in link | pointer | yes | yes | link |
| workspace card, avatar, pill | default | no | no | text only |
