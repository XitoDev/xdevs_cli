import 'package:flutter_test/flutter_test.dart';
{{#is_riverpod}}
import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/is_riverpod}}

import 'package:{{project_name.snakeCase()}}/features/app/app.dart';

void main() {
  testWidgets('renders the sample screen', (tester) async {
{{#is_riverpod}}
    await tester.pumpWidget(const ProviderScope(child: App()));
{{/is_riverpod}}
{{^is_riverpod}}
    await tester.pumpWidget(const App());
{{/is_riverpod}}
    await tester.pumpAndSettle();

    expect(find.text('Made with xdevs_cli'), findsOneWidget);
  });
}
