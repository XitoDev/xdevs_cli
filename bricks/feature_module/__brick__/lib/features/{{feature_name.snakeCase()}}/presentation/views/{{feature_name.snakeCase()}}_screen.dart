import 'package:flutter/widgets.dart';
{{#is_riverpod}}
import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/is_riverpod}}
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

import 'package:{{project_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/presentation/state/state.dart';

{{#is_riverpod}}
class {{feature_name.pascalCase()}}Screen extends ConsumerWidget {
  const {{feature_name.pascalCase()}}Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch({{feature_name.camelCase()}}Provider);
    final content = state.when(
      data: (viewModel) =>
          viewModel.isLoading ? _indicator() : _message(viewModel.message),
      loading: _indicator,
      error: (error, _) => _message('Error: $error'),
    );
    return _AdaptiveScaffold(child: content);
  }
}
{{/is_riverpod}}
{{#is_minimal_mvn}}
class {{feature_name.pascalCase()}}Screen extends StatelessWidget {
  const {{feature_name.pascalCase()}}Screen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = {{feature_name.camelCase()}}Manager.notifier;
    return _AdaptiveScaffold(
      child: ListenableBuilder(
        listenable: notifier,
        builder: (context, _) {
          final viewModel = notifier.state;
          return viewModel.isLoading
              ? _indicator()
              : _message(viewModel.message);
        },
      ),
    );
  }
}
{{/is_minimal_mvn}}

{{> adaptive_widgets.dart }}
