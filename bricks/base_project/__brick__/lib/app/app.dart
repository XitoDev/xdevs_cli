{{#use_material}}import 'package:material_ui/material_ui.dart';{{/use_material}}
{{#use_cupertino}}import 'package:cupertino_ui/cupertino_ui.dart';{{/use_cupertino}}
{{^ui_library}}import 'package:flutter/material.dart';{{/ui_library}}
import 'app_router.dart';
import '../core/themes/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return {{#use_cupertino}}CupertinoApp.router{{/use_cupertino}}{{^use_cupertino}}MaterialApp.router{{/use_cupertino}}(
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: {{#use_cupertino}}AppTheme.cupertino{{/use_cupertino}}{{^use_cupertino}}AppTheme.light{{/use_cupertino}},
      {{#ui_library}}builder: (context, child) {
        {{#use_material}}return MaterialUiCompatibilityBridge(child: child!);{{/use_material}}
        {{#use_cupertino}}return CupertinoUiCompatibilityBridge(child: child!);{{/use_cupertino}}
      },{{/ui_library}}
    );
  }
}
