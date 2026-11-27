{{#use_material}}
import 'package:material_ui/material_ui.dart';
{{/use_material}}
{{#use_cupertino}}
import 'package:cupertino_ui/cupertino_ui.dart';
{{/use_cupertino}}
{{^use_material}}
{{^use_cupertino}}
import 'package:flutter/material.dart';
{{/use_cupertino}}
{{/use_material}}
{{#use_riverpod}}
import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/use_riverpod}}

import 'app/app.dart';

void main() {
  {{#use_riverpod}}
  runApp(ProviderScope(child: const App()));
  {{/use_riverpod}}
  {{^use_riverpod}}
  runApp(const App());
  {{/use_riverpod}}
}
