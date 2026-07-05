import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../viewmodels/{{feature_name.snakeCase()}}_viewmodel.dart';

part '{{feature_name.snakeCase()}}_provider.g.dart';

@riverpod
class {{feature_name.pascalCase()}} extends _${{feature_name.pascalCase()}} {
  @override
  {{feature_name.pascalCase()}}ViewModel build() {
    return const {{feature_name.pascalCase()}}ViewModel();
  }

  // Add business logic methods here
}
