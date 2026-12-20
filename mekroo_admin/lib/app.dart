import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/i18n/app_translations.dart';
import 'package:mekroo_admin/app/configs/theme/app_theme.dart';
import 'package:mekroo_admin/app/configs/utils/app_document_order_traversal_policy.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _appRouter = Get.find<AppPages>();
  final _botToastBuilder = BotToastInit();

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp.router(
      /// Browser tab title, resolved once translations are registered
      onGenerateTitle: (context) => AppStrings.metaTitle.tr,
      debugShowCheckedModeBanner: false,

      /// AutoRoute Config (its information provider honors auto_route's history replacements)
      routerDelegate: _appRouter.delegate(),
      routeInformationParser: _appRouter.defaultRouteParser(),
      routeInformationProvider: _appRouter.routeInfoProvider(),

      /// Theme (light only, like the original)
      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,

      /// Translations (Material/Widgets localizations give RTL layout for Arabic)
      translations: AppTranslations(),
      locale: AppTranslations.getAppLocale(),
      fallbackLocale: AppTranslations.fallbackLocale,
      supportedLocales: AppTranslations.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,

      /// Builder for BotToast, with CSS px = logical px (no text scaling)
      builder: (context, child) {
        return _botToastBuilder(
          context,
          MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
            // Tab follows the document order (the widget tree mirrors the original's DOM), like the browser
            child: FocusTraversalGroup(policy: AppDocumentOrderTraversalPolicy(), child: child!),
          ),
        );
      },
    );
  }
}
