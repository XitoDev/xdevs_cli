import 'package:flutter/material.dart';
{{#use_riverpod}}
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{project_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/presentation/providers/providers.dart';
{{/use_riverpod}}
{{#use_bloc}}
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/presentation/bloc/bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/presentation/viewmodels/viewmodels.dart';
{{/use_bloc}}
{{#use_cubit}}
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/presentation/cubit/cubit.dart';
import 'package:{{project_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/presentation/viewmodels/viewmodels.dart';
{{/use_cubit}}

class {{feature_name.pascalCase()}}Screen extends {{#use_riverpod}}ConsumerWidget{{/use_riverpod}}{{^use_riverpod}}StatelessWidget{{/use_riverpod}} {
  const {{feature_name.pascalCase()}}Screen({super.key});

  @override
  Widget build(BuildContext context{{#use_riverpod}}, WidgetRef ref{{/use_riverpod}}) {
    {{#use_riverpod}}
    final sampleState = ref.watch({{feature_name.camelCase()}}Provider);
    {{/use_riverpod}}

    return Scaffold(
      appBar: AppBar(title: const Text('{{feature_name.pascalCase()}} Screen')),
      body: {{#use_riverpod}}
      sampleState.when(
        data: (viewModel) => _ScreenContent(viewModel: viewModel),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
      {{/use_riverpod}}
      {{#use_cubit}}
      BlocProvider(
        create: (context) => {{feature_name.pascalCase()}}Cubit()..fetchData(),
        child: BlocBuilder<{{feature_name.pascalCase()}}Cubit, {{feature_name.pascalCase()}}ViewModel>(
          builder: (context, state) {
            return _ScreenContent(viewModel: state);
          },
        ),
      ),
      {{/use_cubit}}
      {{#use_bloc}}
      BlocProvider(
        create: (context) => {{feature_name.pascalCase()}}Bloc()..add(const {{feature_name.pascalCase()}}Started()),
        child: BlocBuilder<{{feature_name.pascalCase()}}Bloc, {{feature_name.pascalCase()}}ViewModel>(
          builder: (context, state) {
            return _ScreenContent(viewModel: state);
          },
        ),
      ),
      {{/use_bloc}}
    );
  }
}

class _ScreenContent extends StatelessWidget {
  const _ScreenContent({required this.viewModel});

  final {{feature_name.pascalCase()}}ViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: viewModel.isLoading
          ? const CircularProgressIndicator()
          : const Text('{{feature_name.pascalCase()}} Screen Data'),
    );
  }
}
