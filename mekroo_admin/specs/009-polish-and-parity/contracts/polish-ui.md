# UI Contract: Polish and Parity

Values come from `globals.css` when it defines them. Rows marked **D1** are deviations of this
phase.

## 1. Interaction inventory

**Shared behaviour of every row**:
- **Cursor**: pointer when enabled, "not allowed" when disabled. Fields keep Chrome's own cursors: the text cursor in text and number fields, the default arrow on a select (`cursor:pointer` is set on buttons only).
- **Disabled look**: opacity 0.4 with no hover or press change (`button:disabled`).
- **Keyboard focus**: a 2 px `#34a853` ring (`outline-color`) drawn outside the box and never
  clipped.
- **Press**: scale 0.97 for `pressScale` ms, skipped with reduced motion.

| Element | Rest | Hover | Focus ring | Accessible role / name |
|---|---|---|---|---|
| `.button` | white, border `#dfe7e1` | background `#f3f8f4` | keyboard only | button / its text |
| `.button.primary` | `#2e9d52` | `#278947` | keyboard only | button / its text |
| `.button.small` (editor) | as `.button` / primary | as `.button` / primary | keyboard only | button / its text |
| Danger icon button (route and city delete) | `#8f9c94` | icon `#c25555` | keyboard only | button / `title` |
| Plain icon button (modal X, preview X, point delete "حذف النقطة") | `#8f9c94` | icon `#17332b` (**D1**) | keyboard only | button / "إلغاء" or `title` |
| Point arrows | `#84998a` | icon `#17332b` (007 D3) | keyboard only | button / `title` |
| Nav item, not active | transparent | background `#f3f8f4` (**D1**) | keyboard only | button, selected state / its text |
| Nav item, active | `.nav button.active` | unchanged | keyboard only | button, selected / its text |
| Route card | white | background `#f3f8f4` (006 D5) | keyboard only | button / its text |
| Map tool | white | background `#f3f8f4` (005 D2) | keyboard only | button / `title` |
| Disclosure summary | `#9ba99f` | text `#17332b` (007 D3) | keyboard only | button, expanded state / its text |
| Brand link | as drawn | 85 % opacity (**D1**) | keyboard only | link / "مكروو" |
| "تسجيل الدخول" (underlined at rest by `.error a`) | as drawn | 85 % opacity (**D1**) | keyboard only | link / its text |
| "عرض تصميم التطبيق", attribution | as drawn | text underlined (**D1**) | keyboard only | link / its text |
| Text and number fields | `input` | none (as Chrome) | on any focus | text field / its label |
| Select | `select` | none (as Chrome) | on any focus | pop-up button / its label |
| Colour field | Chrome colour input (007 D2) | none | on any focus | button / "لون الخط" |
| Map surface | grab, or crosshair while adding | none | not focusable | — |
| Map pin | move cursor in the editor, default in the read-only view | none | not focusable | — |

## 2. Tab order (measured on the running original at 1600)

**Common start** (every screen):
1. the brand link "مكروو";
2. the nav items "الرئيسية", "المسارات", "المدن", "إعدادات الرحلات";
3. the link "عرض تصميم التطبيق";
4. "تصدير البيانات";
5. "حفظ التغييرات".

At ≤650 the sidebar is `display:none`, so stops 1–3 are left out and the order starts at "تصدير البيانات". If the error banner is shown, its "تسجيل الدخول" link follows. The rest of each screen continues
below.

| Screen | Continues with |
|---|---|
| Dashboard | "استعراض المسارات" |
| Routes | city select "اختر المدينة" → search → "مسار جديد" → each route card in list order → "تكبير" → "تصغير" → "توسيط المدينة" → attribution → "معاينة" → "تعديل المسار" |
| Editor | "العودة إلى عرض المسارات" → map tools (3) → attribution → "معاينة" → "حذف المسار" → name → code → colour → status → speed → "إضافة نقطة" → for each point from `nodes[0]` (bottom) upward: name, "حذف النقطة", "تحريك لأعلى" (not on the last point), "تحريك لأسفل" (not on the first point), "الإحداثيات ومدة التوقف" (and lat, lng, stop when open) |
| Cities | "إضافة مدينة" → per city row: name, lat, lng, "عرض المسارات", "حذف المدينة" |
| Settings | transfer field → "تصدير شبكة المسارات" |
| New-route modal | starts on the name field; X before it; name → code → "إنشاء المسار" → wraps to X (**D2**) |
| New-city modal | starts on the name field; X → name → lat → lng → "إنشاء المدينة" → wraps (**D2**) |
| Confirmation | starts on cancel (D4); Tab goes through its buttons in their visual order and wraps (**D2**) |
| Phone preview | starts on its X, which is the only control; Tab stays on it (**D2**) |

## 3. Motion inventory

**Duration constants**: every row's duration comes from `AppConstants`.

**Reduced-motion result**: the "Reduced" column gives the result with reduced motion on:
- **"final"**: the end state on the first frame;
- **"fade"**: opacity only, within `reducedFadeDuration`.

| # | Animation | Normal | Reduced |
|---|---|---|---|
| 1 | Screen change (fade-through) | fade + rise | fade |
| 2 | Sidebar width, brand text, collapsible parts | size + fade | final |
| 3 | Nav dot | size + fade | final |
| 4 | Banners (error, sample) | size + fade | final |
| 5 | Save-state pill | colour + text cross-fade | fade |
| 6 | Dashboard cards and panels stagger | fade + rise | final |
| 7 | Dashboard count-ups | count | final |
| 8 | Bars grow / donut sweep | grow / sweep | final |
| 9 | Route cards stagger, selection | fade + rise / colour | final / fade |
| 10 | Summary cross-fade | fade | fade |
| 11 | Map camera glide | glide | final (jump) |
| 12 | Map tile fade-in | fade | final |
| 13 | Point cards add / delete / reorder | size + fade / slide | final |
| 14 | Disclosure open / close | size + fade, turning marker | final |
| 15 | City rows add / delete / stagger | size + fade | final |
| 16 | Modals, preview, confirmation | fade + scale + blur | fade + blur |
| 17 | Toasts | fade + slide | fade |
| 18 | Hover colours | colour | fade |
| 19 | Press scale | scale | none |
| 20 | Field bubble | fade | fade |

## 4. Parity regions (per screen, at 650 / 1000 / 1200 / 1600)

**Frame regions** (on every screen):
- sidebar: width, brand, nav items, tip card, profile;
- header: height, breadcrumb, user chip;
- page heading: eyebrow, h1, p, actions;
- sample banner;
- footer.

| Screen | Regions |
|---|---|
| Dashboard | stat cards (4), chart panels (4: heading, bars or donut, caption), overview metrics, the note |
| Routes | toolbar (select, search, button), list heading and cards, map area and bottom bar, details pane (heading, title, summary, button, points) |
| Editor | toolbar (back button, edit indicator), map, details (heading, fields grid, points heading, point cards, estimate note) |
| Cities | panel heading, table header, rows (fields, buttons) |
| Settings | panel, field, info box, export section |
| Overlays | new-route modal, new-city modal, confirmation, phone preview, toast, error banner |

## 5. Golden images

**Files**: `test/goldens/<screen>_<width>.png`.

| Group | Widths | Viewport heights |
|---|---|---|
| dashboard, routes (A/1 selected), editor (A/1), cities, settings | 650, 1000, 1200, 1600 | 1200 |
| new-route modal, new-city modal, confirmation (delete route), phone preview, error banner, toast | 650, 1600 | 900 |

## 6. Behaviour checklist expectations

The values below come from the running original with the demo data.

| # | Item | Expected |
|---|---|---|
| 1 | A/1 minutes and km | 29 minutes and 8.3 km on the card, summary, bottom bar and preview. On the dashboard, A/1 is 29 in the durations chart, and the total length is 13.2 km. |
| 2 | Reorder | "تحريك لأعلى" on point *i* swaps `nodes[i]` and `nodes[i+1]` in the stored and exported order |
| 3 | Delete to draft | deleting a point of an active route that leaves fewer than 2 points sets the status to draft |
| 4 | Activation guard | choosing "نشط" with fewer than 2 points keeps it a draft and shows the toast "أضف نقطتين على الأقل لتفعيل المسار" |
| 5 | City guards | "احذف مسارات المدينة أولًا" for a city with routes; "يجب الإبقاء على مدينة واحدة" for the last city |
| 6 | Save-state pill | shows unsaved changes after any edit; returns to saved after a successful save |
| 7 | Leave warning | the browser warning is on while there are unsaved changes, off after saving |
| 8 | Save revision + 1 | PUT carries revision *n*; after the 200 answer the next PUT carries *n*+1 |
| 9 | 409 message | "تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ." shown in the error banner; still unsaved |
| 10 | Export | `mekroo-network.json` byte-identical to the original's download for the same data |
