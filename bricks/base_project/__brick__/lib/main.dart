import 'package:flutter/widgets.dart';
{{#is_riverpod}}
import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/is_riverpod}}

import 'features/app/app.dart';

void main() {
{{#is_riverpod}}
  runApp(const ProviderScope(child: App()));
{{/is_riverpod}}
{{^is_riverpod}}
  runApp(const App());
{{/is_riverpod}}
}
