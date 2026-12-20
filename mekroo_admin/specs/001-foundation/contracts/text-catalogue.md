# Contract: Text catalogue

The catalogue lives in `lib/app/configs/constant/app_strings.dart` (keys) and
`lib/app/configs/i18n/translations/ar_sa_translations.dart` (`arSA` values).

## Rules

1. **Key naming**: each key is camelCase and named after its role, not its words. For
   example, `navDashboard` = "الرئيسية" and `headingRoutesTitle` = "استعراض المسارات".
   `static const String x = 'x';` repeats the key as the value, as in Mekroo.
2. **Regions**: keys are grouped in this order:
   - `//region Meta`
   - `General`
   - `Sidebar`
   - `Header`
   - `Page headings`
   - `Actions`
   - `Banners`
   - `Dashboard stats`
   - `Charts`
   - `Routes toolbar & list`
   - `Map`
   - `Route summary`
   - `Route editor`
   - `Points`
   - `Modals`
   - `Phone preview`
   - `Cities`
   - `Settings`
   - `Footer`
   - `Toasts & confirmations`
   - `Dialog`
   - `Errors`

   `arSA` uses the same regions in the same order.
3. **Exact values**: every value is character-identical to the original, including:
   - the tatweel in "مكــروو";
   - "…" (U+2026);
   - "٦";
   - "،";
   - "؛";
   - "—";
   - "•";
   - "·";
   - the non-Arabic "MEKROO NETWORK", "9:41", "© OpenStreetMap contributors", "%" and
     "كم".
4. **Dynamic texts**: parameters are written `@name` and resolved with `.trParams`. The
   rendered string must equal the original JSX output. Expected keys:

| Original JSX | Value |
|---|---|
| `{routes.length} مسارات` | `@count مسارات` |
| `مسارات {city.name}` | `مسارات @city` |
| `{n} نقاط` | `@count نقاط` |
| `{min} دقيقة تقريبًا` | `@minutes دقيقة تقريبًا` |
| `{minutes} دقيقة` | `@minutes دقيقة` |
| `{km} كم` | `@km كم` |
| `{code} · {n} نقاط` | `@code · @count نقاط` |
| `نقطة {n}` | `نقطة @n` |
| `{p.name} — اسحب لتعديل الموقع` | `@name — اسحب لتعديل الموقع` |
| `{name}: {count} مسارات` (+ joined with `، `) | `@name: @count مسارات` |
| `{name}: {minutes} دقيقة` | `@name: @minutes دقيقة` |
| `{active} مسارات نشطة و{draft} مسودات` | `@active مسارات نشطة و@draft مسودات` |
| `إجمالي المدن: {n} • جميع حالات المسارات` | `إجمالي المدن: @count • جميع حالات المسارات` |
| `{minutes} دقيقة تقريبًا · {km} كم` | `@minutes دقيقة تقريبًا · @km كم` |
| `إنشاء {المدينة/المسار}` | two keys: `createCity` "إنشاء المدينة", `createRoute` "إنشاء المسار" |

5. **Additions not in the original**: each one must carry a `// Not in the original: <reason>`
   comment.
   - Dialog buttons: `confirmYes` "حذف" and `confirmCancel` "إلغاء", required by the in-app
     dialog deviation.
   - Failure fallbacks: `badRequest`, `unauthorized`, `forbidden`, `notFound`, `conflict`,
     `internalServerError`, `timeout`, `noInternetConnection` and `unknownError`.

## Verification (tests)

- **Coverage**: every Arabic run extracted from `reference/web/app/page.tsx` and
  `reference/web/app/layout.tsx` is a substring of at least one `arSA` value. Placeholders
  are removed before the comparison.
- **Key set**: `AppStrings` keys == `arSA` keys. The test parses `app_strings.dart` for
  `static const String`.
- **Templates**: each dynamic key run through `trParams` with sample values equals the
  original template output.
