import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'ui/app_theme.dart';
import 'ui/project_home_screen.dart';
import 'ui/workspace/workspace_screen.dart';

class WorldWeaverApp extends StatefulWidget {
  const WorldWeaverApp({super.key});

  @override
  State<WorldWeaverApp> createState() => _WorldWeaverAppState();
}

class _WorldWeaverAppState extends State<WorldWeaverApp> {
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
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '世界织机',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}
