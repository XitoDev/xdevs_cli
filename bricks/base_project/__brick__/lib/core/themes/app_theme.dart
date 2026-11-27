{{#use_cupertino}}import 'package:flutter/cupertino.dart';{{/use_cupertino}}
import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();
{{#use_cupertino}}
  static CupertinoThemeData get cupertino => const CupertinoThemeData(
        primaryColor: CupertinoColors.activeBlue,
      );
{{/use_cupertino}}{{^use_cupertino}}
  static ThemeData get light => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      );
{{/use_cupertino}}
}
