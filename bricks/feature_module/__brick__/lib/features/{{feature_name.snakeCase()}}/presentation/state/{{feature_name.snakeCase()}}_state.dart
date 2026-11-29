{{#is_riverpod}}
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:{{project_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/data/data.dart';
import 'package:{{project_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/domain/domain.dart';

import '{{feature_name.snakeCase()}}_viewmodel.dart';

part '{{feature_name.snakeCase()}}_state.g.dart';

@riverpod
class {{feature_name.pascalCase()}} extends _${{feature_name.pascalCase()}} {
  @override
  FutureOr<{{feature_name.pascalCase()}}ViewModel> build() async {
    final useCase = ref.read(get{{feature_name.pascalCase()}}DataUseCaseProvider);
    final data = await useCase();
    return {{feature_name.pascalCase()}}ViewModel(message: data.data);
  }
}

@riverpod
{{feature_name.pascalCase()}}Repository
    {{feature_name.camelCase()}}Repository(Ref ref) =>
        {{feature_name.pascalCase()}}RepositoryImpl();

@riverpod
Get{{feature_name.pascalCase()}}DataUseCase
    get{{feature_name.pascalCase()}}DataUseCase(Ref ref) =>
        Get{{feature_name.pascalCase()}}DataUseCase(
          ref.read({{feature_name.camelCase()}}RepositoryProvider),
        );
{{/is_riverpod}}
{{#is_minimal_mvn}}
import 'dart:async';

import 'package:minimal_mvn/minimal_mvn.dart';

import 'package:{{project_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/data/data.dart';
import 'package:{{project_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/domain/domain.dart';

import '{{feature_name.snakeCase()}}_viewmodel.dart';

class {{feature_name.pascalCase()}}Notifier
    extends MMNotifier<{{feature_name.pascalCase()}}ViewModel> {
  {{feature_name.pascalCase()}}Notifier(this._get{{feature_name.pascalCase()}}Data)
    : super(const {{feature_name.pascalCase()}}ViewModel(isLoading: true)) {
    unawaited(load());
  }

  final Get{{feature_name.pascalCase()}}DataUseCase
      _get{{feature_name.pascalCase()}}Data;

  Future<void> load() async {
    final data = await _get{{feature_name.pascalCase()}}Data();
    notify({{feature_name.pascalCase()}}ViewModel(message: data.data));
  }
}

final MMManager<{{feature_name.pascalCase()}}Notifier>
    {{feature_name.camelCase()}}Manager = MMManager(
  () => {{feature_name.pascalCase()}}Notifier(
    Get{{feature_name.pascalCase()}}DataUseCase(
      {{feature_name.pascalCase()}}RepositoryImpl(),
    ),
  ),
  autodispose: true,
);
{{/is_minimal_mvn}}
