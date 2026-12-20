# التشغيل المحلي

## المتطلبات

- Node.js 22.13.0 أو أحدث متوافق مع الاعتماديات.
- pnpm 11.25.0 كما هو محدد في package.json.
- اتصال إنترنت لتنزيل الاعتماديات وخط Alexandria وخرائط OpenStreetMap.
- التنفيذ الحالي React 19 + TypeScript + Vinext/Vite، ويستخدم Cloudflare Workers وD1. وجود next ضمن الاعتماديات لا يعني أن التشغيل يتم عبر `next dev`.

## الأوامر

افتح مجلد `source` في الطرفية:

```sh
pnpm install --frozen-lockfile
pnpm run typecheck
pnpm run build
```

بعد أول بناء، أنشئ جدول قاعدة البيانات المحلية بتنفيذ الترحيل مرة واحدة:

```sh
node --import ./scripts/sites-env.mjs ./node_modules/wrangler/bin/wrangler.js d1 execute DB --local --config dist/server/wrangler.json --persist-to .wrangler/state --file drizzle/0000_lucky_starfox.sql
```

ثم:

```sh
pnpm run dev
```

افتح العنوان الذي يظهر في الطرفية؛ الوضع المحلي portable يستخدم عادة المنفذ 5173. لا تضبط `SITES_MANAGED_LINUX_CONTAINER=1` على جهاز المبرمج. إعدادات `.sites-runtime` الخاصة ببيئة الإنشاء غير مضمنة.

## تسجيل الدخول المحلي

دعم محاكاة الهوية موجود في إضافات البناء ومفعّل فقط في وضع التطوير portable على loopback. افتح من المتصفح:

```
http://localhost:5173/signin-with-chatgpt?return_to=/
```

هذا حساب محلي اختباري، وليس حساب المالك أو بياناته المنشورة. بيانات D1 المحلية منفصلة عن قاعدة الإنتاج. المحاكاة ليست نظام تسجيل دخول جاهزًا للنشر الخارجي.

## معاينة نسخة البناء

```sh
pnpm run start
```

هذا يشغّل Worker محليًا، ولا ينشره. لا يحاكي تسجيل الدخول؛ استخدم dev لتطوير واجهة تسجيل الدخول المحلية.

## النقل إلى خادم آخر

النسخة ليست تطبيق React ثابتًا مستقلًا فقط. المسار الأسرع للربط هو الحفاظ على الواجهة واستبدال GET/PUT الحاليين بخادمك، واستبدال هوية ChatGPT بنظام جلسات وصلاحيات مناسب.

إذا قررت استخدام Node أو Laravel أو NestJS أو غيره للخادم، انقل الحفظ والتحقق إليه. `cloudflare:workers` وD1 لا يعملان مباشرة على أي خادم Node عادي. يمكن للمبرمج فصل الواجهة إلى Vite SPA، لكن هذا عمل نقل مطلوب وليس إعدادًا منفذًا في هذه الحزمة.

راجع `source/README-STARTER.md` للتفاصيل التقنية الأصلية. بعض أوامر التثبيت فيه تخص القالب؛ اعتمد pnpm والـlockfile المرفقين هنا.
