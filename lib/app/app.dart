import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'di/app_dependencies.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class VerbumApp extends StatelessWidget {
  const VerbumApp({super.key});

  static final AppDependencies _dependencies = AppDependencies.create();
  static final AppRouter _router = AppRouter(_dependencies);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Verbum - Bíblia Sagrada',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.systemUiOverlayStyle(Theme.of(context)),
        child: child ?? const SizedBox.shrink(),
      ),
      initialRoute: AppRouter.splashRoute,
      onGenerateRoute: _router.onGenerateRoute,
    );
  }
}
