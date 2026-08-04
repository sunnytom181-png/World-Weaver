import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'domain/appearance.dart';
import 'localization/app_locale.dart';
import 'state/providers.dart';
import 'ui/app_theme.dart';
import 'ui/project_home_screen.dart';
import 'ui/world_weaver_theme.dart';
import 'ui/workspace/workspace_screen.dart';

class WorldWeaverApp extends ConsumerStatefulWidget {
  const WorldWeaverApp({super.key});

  @override
  ConsumerState<WorldWeaverApp> createState() => _WorldWeaverAppState();
}

class _WorldWeaverAppState extends ConsumerState<WorldWeaverApp> {
  final _localeStorage = AppLocaleStorage();
  var _language = AppLanguage.simplifiedChinese;

  late final GoRouter _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const ProjectHomeScreen(),
      ),
      GoRoute(
        path: '/world/:projectId',
        builder: (context, state) => WorkspaceScreen(
          projectId: state.pathParameters['projectId']!,
          startTutorial: state.uri.queryParameters['tutorial'] == '1',
        ),
      ),
    ],
  );

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    try {
      final language = await _localeStorage.read();
      if (!mounted || language == _language) return;
      setState(() => _language = language);
    } on Object {
      // The platform store can be unavailable in tests or on first startup.
    }
  }

  void _setLanguage(AppLanguage language) {
    if (language == _language) return;
    setState(() => _language = language);
    unawaited(_localeStorage.write(language).catchError((_) {}));
  }

  @override
  Widget build(BuildContext context) {
    final profile =
        ref.watch(globalAppearanceProvider).value ?? AppearanceProfile.defaults;
    return AppLocaleScope(
      language: _language,
      onLanguageChanged: _setLanguage,
      child: MaterialApp.router(
        title: _language == AppLanguage.english ? 'World-Weaver' : '世界织机',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(profile, Brightness.light),
        darkTheme: AppTheme.build(profile, Brightness.dark),
        themeMode: switch (profile.brightnessMode) {
          AppearanceBrightnessMode.native =>
            WorldWeaverThemeFactory.nativeBrightness(profile.themeId) ==
                    Brightness.dark
                ? ThemeMode.dark
                : ThemeMode.light,
          AppearanceBrightnessMode.system => ThemeMode.system,
          AppearanceBrightnessMode.light => ThemeMode.light,
          AppearanceBrightnessMode.dark => ThemeMode.dark,
        },
        builder: (context, child) => WorldWeaverThemeScope(
          profile: profile,
          child: child ?? const SizedBox.shrink(),
        ),
        locale: _language.locale,
        supportedLocales: AppLanguage.values
            .map((language) => language.locale)
            .toList(growable: false),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: _router,
      ),
    );
  }
}
