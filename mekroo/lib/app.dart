import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/i18n/app_translations.dart';
import 'package:mekroo/app/configs/theme/app_theme.dart';
import 'package:mekroo/app/routes/app_pages.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _appRouter = Get.find<AppPages>();

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        final botToastBuilder = BotToastInit();
        return GetMaterialApp.router(
          title: AppStrings.welcome.tr,
          debugShowCheckedModeBanner: false,

          /// AutoRoute Config
          routerDelegate: _appRouter.delegate(),
          routeInformationParser: _appRouter.defaultRouteParser(),

          /// Theme
          theme: AppTheme.lightTheme,
          themeMode: ThemeMode.system,
          darkTheme: AppTheme.darkTheme,

          /// Translations (Material/Widgets localizations give RTL layout for Arabic)
          translations: AppTranslations(),
          locale: AppTranslations.getAppLocale(),
          fallbackLocale: AppTranslations.fallbackLocale,
          supportedLocales: AppTranslations.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,

          /// Builder for BotToast & ScreenUtil
          builder: (context, child) {
            return botToastBuilder(
              context,
              MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.0)),
                child: child!,
              ),
            );
          },
        );
      },
    );
  }
}
