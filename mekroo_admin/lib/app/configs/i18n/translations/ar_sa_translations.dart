import 'package:mekroo_admin/app/configs/constant/app_strings.dart';

final Map<String, String> arSA = {
  //region Meta
  AppStrings.metaTitle: 'مكروو | إدارة المسارات',
  AppStrings.metaDescription: 'إدارة شبكة النقل والمدن والمسارات ونقاط الخريطة',
  //endregion Meta

  //region General
  AppStrings.appName: 'مكروو',
  AppStrings.avatarInitial: 'م',
  //endregion General

  //region Sidebar
  AppStrings.brandName: 'مكــروو',
  AppStrings.brandCaption: 'لوحة التحكم',
  AppStrings.workspaceName: 'إدارة شبكة النقل',
  AppStrings.workspaceCaption: 'مساحة العمل الرئيسية',
  AppStrings.navLabel: 'مساحة الإدارة',
  AppStrings.navDashboard: 'الرئيسية',
  AppStrings.navRoutes: 'المسارات',
  AppStrings.navCities: 'المدن',
  AppStrings.navSettings: 'إعدادات الرحلات',
  AppStrings.sideTipTitle: 'شبكة أوضح، رحلة أسهل',
  AppStrings.sideTipText: 'كل نقطة تضيفها تساعد المستخدم في الوصول إلى وجهته.',
  AppStrings.sideTipLink: 'عرض تصميم التطبيق',
  AppStrings.profileName: 'مدير الشبكة',
  AppStrings.profileCaption: 'مساحة خاصة وآمنة',
  //endregion Sidebar

  //region Header
  AppStrings.breadcrumbRoot: 'مساحة العمل',
  AppStrings.screenEdit: 'تعديل المسار',
  AppStrings.saveStateUnsaved: 'تغييرات غير محفوظة',
  AppStrings.saveStateSaved: 'كل التغييرات محفوظة',
  AppStrings.saveStateInitial: 'نسخة أولية',
  //endregion Header

  //region Page headings
  AppStrings.eyebrow: 'MEKROO NETWORK',
  AppStrings.headingDashboardTitle: 'نظرة شاملة على الشبكة',
  AppStrings.headingDashboardSubtitle: 'كل ما تحتاج معرفته عن مدنك ومساراتك في مكان واحد.',
  AppStrings.headingEditTitle: 'تعديل المسار',
  AppStrings.headingEditSubtitle: 'ارسم الطريق ورتّب النقاط من الانطلاق في الأسفل إلى الوصول في الأعلى.',
  AppStrings.headingRoutesTitle: 'استعراض المسارات',
  AppStrings.headingRoutesSubtitle: 'استعرض الخطوط وتفاصيل الرحلة، ثم افتح المسار لتعديله.',
  AppStrings.headingCitiesTitle: 'مدن تربطها شبكة واحدة',
  AppStrings.headingCitiesSubtitle: 'أضف المدن وحدّد مركز الخريطة لكل مدينة.',
  AppStrings.headingSettingsTitle: 'إعدادات تقدير الرحلات',
  AppStrings.headingSettingsSubtitle: 'اضبط افتراضات الوقت المستخدمة في تخطيط الرحلة.',
  //endregion Page headings

  //region Actions
  AppStrings.exportData: 'تصدير البيانات',
  AppStrings.saveChanges: 'حفظ التغييرات',
  AppStrings.saving: 'جارٍ الحفظ…',
  //endregion Actions

  //region Banners
  AppStrings.signIn: 'تسجيل الدخول',
  AppStrings.sampleBadge: 'نسخة توضيحية',
  AppStrings.sampleText: 'أسماء الخطوط مستمدة من التصميم، والإحداثيات تقريبية للمراجعة. لا تُعتمد قبل تدقيقها.',
  //endregion Banners

  //region Dashboard stats
  AppStrings.statRoutesLabel: 'إجمالي المسارات',
  AppStrings.statRoutesCaption: 'خطوط النقل',
  AppStrings.statCitiesLabel: 'المدن المضافة',
  AppStrings.statCitiesCaption: 'مدن ضمن الشبكة',
  AppStrings.statPointsLabel: 'نقاط المسارات',
  AppStrings.statPointsCaption: 'نقطة على الخريطة',
  AppStrings.statActiveLabel: 'المسارات النشطة',
  AppStrings.statActiveCaption: 'جاهزة للاستخدام',
  //endregion Dashboard stats

  //region Charts
  AppStrings.chartCitiesTitle: 'توزيع المسارات على المدن',
  AppStrings.chartCitiesSubtitle: 'عدد الخطوط المضافة لكل مدينة',
  AppStrings.chartCitiesAria: '@name: @count مسارات',
  AppStrings.chartAriaSeparator: '، ',
  AppStrings.chartCitiesCaption: 'إجمالي المدن: @count • جميع حالات المسارات',
  AppStrings.chartReadinessTitle: 'جاهزية الشبكة',
  AppStrings.chartReadinessSubtitle: 'المسارات النشطة مقابل المسودات',
  AppStrings.donutAria: '@active مسارات نشطة و@draft مسودات',
  AppStrings.percent: '%',
  AppStrings.donutLabel: 'مسارات نشطة',
  AppStrings.chartReadinessEmpty: 'أضف أول مسار لبدء متابعة الشبكة.',
  AppStrings.chartDurationsTitle: 'مدة المسارات التقديرية',
  AppStrings.chartDurationsSubtitle: 'أطول ٦ مسارات حسب وقت الرحلة بالدقائق',
  AppStrings.chartDurationsAria: '@name: @minutes دقيقة',
  AppStrings.chartDurationsEmpty: 'لا توجد مسارات لعرض مددها بعد.',
  AppStrings.chartDurationsCaption: 'تقديرات تعتمد على النقاط والسرعة والتوقفات، وليست بيانات مرور مباشرة.',
  AppStrings.overviewTitle: 'تفاصيل الشبكة',
  AppStrings.overviewSubtitle: 'مؤشرات محسوبة من بياناتك الحالية',
  AppStrings.overviewTotalLength: 'إجمالي أطوال المسارات',
  AppStrings.overviewAveragePoints: 'متوسط النقاط لكل مسار',
  AppStrings.overviewNeedPoints: 'مسارات تحتاج إضافة نقاط',
  AppStrings.unitKm: 'كم',
  AppStrings.unitPoint: 'نقطة',
  AppStrings.unitRoute: 'مسار',
  AppStrings.openRoutes: 'استعراض المسارات',
  AppStrings.dashboardNote: 'تعكس الإحصائيات البيانات الحالية، بما فيها التعديلات التي لم تُحفظ بعد.',
  //endregion Charts

  //region Routes toolbar & list
  AppStrings.backToRoutes: 'العودة إلى عرض المسارات',
  AppStrings.chooseCity: 'اختر المدينة',
  AppStrings.routesCount: '@count مسارات',
  AppStrings.searchPlaceholder: 'ابحث عن اسم أو رمز المسار…',
  AppStrings.newRoute: 'مسار جديد',
  AppStrings.editIndicator: 'التعديلات تبقى مسودة حتى الضغط على حفظ التغييرات',
  AppStrings.listHeading: 'مسارات @city',
  AppStrings.pointsCount: '@count نقاط',
  AppStrings.minutesApprox: '@minutes دقيقة تقريبًا',
  AppStrings.statusActive: 'نشط',
  AppStrings.statusDraft: 'مسودة',
  AppStrings.routesEmpty: 'لا توجد مسارات. أضف مسارًا جديدًا أو غيّر البحث.',
  AppStrings.listFooter: 'ألوان مطابقة لخطوط التطبيق',
  //endregion Routes toolbar & list

  //region Map
  AppStrings.mapTitle: 'خريطة المسار',
  AppStrings.mapLabelSeparator: '/',
  AppStrings.zoomIn: 'تكبير',
  AppStrings.zoomOut: 'تصغير',
  AppStrings.centerCity: 'توسيط المدينة',
  AppStrings.pinDragHint: '@name — اسحب لتعديل الموقع',
  AppStrings.mapNoteAdd: 'انقر على الخريطة لإضافة نقطة جديدة',
  AppStrings.mapNoteEdit: 'اسحب الخريطة للتنقل • اسحب النقاط لتعديلها',
  AppStrings.mapNoteView: 'اسحب الخريطة للتنقل واستعراض المسار',
  AppStrings.mapTilesError: 'تعذر تحميل بعض أجزاء الخريطة. تحقق من الاتصال بالإنترنت.',
  AppStrings.attribution: '© OpenStreetMap contributors',
  AppStrings.mapBottomMeta: '@code · @count نقاط',
  AppStrings.minutes: '@minutes دقيقة',
  AppStrings.km: '@km كم',
  AppStrings.preview: 'معاينة',
  //endregion Map

  //region Route summary
  AppStrings.summaryTitle: 'ملخص المسار',
  AppStrings.summaryCode: 'رمز الخط',
  AppStrings.summaryTime: 'الوقت المتوقع',
  AppStrings.summaryDistance: 'المسافة التقريبية',
  AppStrings.summaryPoints: 'عدد النقاط',
  AppStrings.editRoute: 'تعديل المسار',
  AppStrings.pointsSequence: 'تسلسل نقاط المسار',
  AppStrings.pointsSequenceHint: 'الانطلاق من الأسفل، والوصول في الأعلى.',
  AppStrings.roleOrigin: 'نقطة الانطلاق',
  AppStrings.roleDestination: 'نقطة الوصول',
  AppStrings.roleStop: 'نقطة مرور',
  AppStrings.noPointsYet: 'لم تضف نقاطًا لهذا المسار بعد.',
  //endregion Route summary

  //region Route editor
  AppStrings.detailsTitle: 'تفاصيل المسار',
  AppStrings.deleteRoute: 'حذف المسار',
  AppStrings.confirmDeleteRoute: 'حذف هذا المسار وجميع نقاطه؟',
  AppStrings.routeName: 'اسم المسار',
  AppStrings.routeCode: 'رمز المسار',
  AppStrings.routeColor: 'لون الخط',
  AppStrings.routeStatus: 'الحالة',
  AppStrings.routeSpeed: 'السرعة (كم/س)',
  AppStrings.activationNeedsPoints: 'أضف نقطتين على الأقل لتفعيل المسار',
  AppStrings.selectRouteEmpty: 'اختر مسارًا أو أنشئ مسارًا جديدًا لبدء الرسم.',
  //endregion Route editor

  //region Points
  AppStrings.routePoints: 'نقاط المسار',
  AppStrings.addPoint: 'إضافة نقطة',
  AppStrings.finishAdding: 'إنهاء الإضافة',
  AppStrings.addHint: 'انقر على الخريطة بالترتيب المطلوب.',
  AppStrings.reorderHint: 'الانطلاق في الأسفل. حرّك النقاط بالأسهم لتغيير ترتيب الرحلة.',
  AppStrings.pointName: 'اسم النقطة',
  AppStrings.deletePoint: 'حذف النقطة',
  AppStrings.moveUp: 'تحريك لأعلى',
  AppStrings.moveDown: 'تحريك لأسفل',
  AppStrings.coordinatesAndStop: 'الإحداثيات ومدة التوقف',
  AppStrings.latitude: 'خط العرض',
  AppStrings.longitude: 'خط الطول',
  AppStrings.stopMinutes: 'التوقف (دقيقة)',
  AppStrings.newPointName: 'نقطة @n',
  AppStrings.estimateNote:
      'التقدير يعتمد على المسافة بين النقاط والسرعة والتوقفات. أضف نقاطًا عند المنعطفات لمطابقة الشوارع.',
  //endregion Points

  //region Modals
  AppStrings.addRouteTitle: 'إضافة مسار جديد',
  AppStrings.cityName: 'اسم المدينة',
  AppStrings.cityNamePlaceholder: 'مثال: حمص',
  AppStrings.routeNamePlaceholder: 'مثال: دائري جنوبي',
  AppStrings.routeCodePlaceholder: 'A/2',
  AppStrings.createCity: 'إنشاء المدينة',
  AppStrings.createRoute: 'إنشاء المسار',
  AppStrings.fieldRequired: 'يُرجى ملء هذا الحقل.',
  AppStrings.fieldBadNumber: 'يُرجى إدخال عدد.',
  AppStrings.fieldRangeOverflow: 'يجب أن تكون القيمة أقل من أو تساوي @limit.',
  AppStrings.fieldRangeUnderflow: 'يجب أن تكون القيمة أكبر من أو تساوي @limit.',
  //endregion Modals

  //region Phone preview
  AppStrings.phoneClock: '9:41',
  AppStrings.previewSummary: '@minutes دقيقة تقريبًا · @km كم',
  AppStrings.previewOrigin: 'الانطلاق',
  AppStrings.previewDestination: 'الوصول',
  AppStrings.previewNote: 'معاينة بيانات المسار — ليست رحلة محسوبة بين وجهتين',
  //endregion Phone preview

  //region Cities
  AppStrings.addCity: 'إضافة مدينة',
  AppStrings.columnCity: 'المدينة',
  AppStrings.columnRoutes: 'عدد المسارات',
  AppStrings.columnCenter: 'مركز الخريطة',
  AppStrings.columnManage: 'إدارة',
  AppStrings.viewRoutes: 'عرض المسارات',
  AppStrings.deleteCity: 'حذف المدينة',
  AppStrings.deleteCityHasRoutes: 'احذف مسارات المدينة أولًا',
  AppStrings.deleteCityLast: 'يجب الإبقاء على مدينة واحدة',
  AppStrings.confirmDeleteCity: 'حذف المدينة؟',
  //endregion Cities

  //region Settings
  AppStrings.transferTitle: 'وقت التبديل بين الخطوط',
  AppStrings.transferText: 'قيمة افتراضية لتطبيق المسارات عند الانتقال من خط إلى آخر.',
  AppStrings.transferLabel: 'مدة التبديل (بالدقائق)',
  AppStrings.infoTitle: 'كيف يُحسب الوقت؟',
  AppStrings.infoFormula: 'وقت المسار = المسافة بين النقاط ÷ متوسط السرعة + مجموع أوقات التوقف.',
  AppStrings.infoTransfer: 'تُصدّر مدة التبديل مع البيانات، ولا تضاف إلى وقت الخط الواحد.',
  AppStrings.mobileTitle: 'الربط مع تطبيق الموبايل',
  AppStrings.mobileText: 'يمكن تصدير المدن والمسارات والنقاط بصيغة JSON. هذه اللوحة مستقلة حاليًا؛ يلزم ربطها بخادم التطبيق لعرض التعديلات للمستخدمين.',
  AppStrings.exportNetwork: 'تصدير شبكة المسارات',
  //endregion Settings

  //region Footer
  AppStrings.footerText: 'مكروو — إدارة شبكة النقل',
  AppStrings.footerTagline: 'صُممت لتجعل التنقل أقرب للجميع',
  //endregion Footer

  //region Toasts & confirmations
  AppStrings.savedSuccessfully: 'تم حفظ شبكة المسارات بنجاح',
  //endregion Toasts & confirmations

  //region Dialog
  // Not in the original: the browser confirm() had its own buttons (in-app dialog deviation).
  AppStrings.confirmYes: 'حذف',
  AppStrings.confirmCancel: 'إلغاء',
  //endregion Dialog

  //region Errors
  AppStrings.loadFailed: 'تعذر تحميل البيانات',

  // Not in the original: fallbacks of typed failures when the server sends no `error` (wording of route.ts where it exists).
  AppStrings.badRequest: 'تعذر حفظ البيانات، تحقق من الحقول وأعد المحاولة',
  AppStrings.unauthorized: 'يرجى تسجيل الدخول',
  AppStrings.forbidden: 'طلب غير مسموح',
  AppStrings.notFound: 'تعذر العثور على البيانات المطلوبة',
  AppStrings.conflict: 'تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ.',
  AppStrings.internalServerError: 'حدث خطأ في الخادم، أعد المحاولة لاحقًا',
  AppStrings.timeout: 'انتهت مهلة الاتصال بالخادم، أعد المحاولة',
  AppStrings.noInternetConnection: 'تعذر الاتصال بالخادم. تحقق من الاتصال بالإنترنت.',
  AppStrings.unknownError: 'حدث خطأ غير متوقع',

  // Server message of route.ts (integrity check), replayed by the demo data source.
  AppStrings.invalidNetwork: 'تحقق من المدن ونقاط المسارات النشطة',
  //endregion Errors
};
