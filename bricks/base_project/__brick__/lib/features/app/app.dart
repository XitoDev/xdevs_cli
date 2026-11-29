import 'package:flutter/widgets.dart';
{{#ui_material}}
import 'package:material_ui/material_ui.dart' as material;
{{/ui_material}}
{{#ui_cupertino}}
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
{{/ui_cupertino}}
{{#ui_adaptive}}
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:material_ui/material_ui.dart' as material;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
{{/ui_adaptive}}

import 'app_router.dart';
{{^ui_cupertino}}
import '../../core/themes/app_theme.dart';
{{/ui_cupertino}}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
{{#ui_adaptive}}
    final isCupertino = defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    if (isCupertino) {
      return cupertino.CupertinoApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: appRouter,
      );
    }
{{/ui_adaptive}}
{{#ui_cupertino}}
    return cupertino.CupertinoApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
    );
{{/ui_cupertino}}
{{^ui_cupertino}}
    return material.MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: AppTheme.light,
    );
{{/ui_cupertino}}
  }
}
