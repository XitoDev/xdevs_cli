import 'package:flutter/material.dart';
{{#use_riverpod}}
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/presentation/providers/providers.dart';
{{/use_riverpod}}
{{#use_bloc}}
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/presentation/bloc/bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/presentation/viewmodels/viewmodels.dart';
{{/use_bloc}}
{{#use_cubit}}
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/presentation/cubit/cubit.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/presentation/viewmodels/viewmodels.dart';
{{/use_cubit}}

class SampleScreen extends {{#use_riverpod}}ConsumerWidget{{/use_riverpod}}{{^use_riverpod}}StatelessWidget{{/use_riverpod}} {
  const SampleScreen({super.key});

  @override
  Widget build(BuildContext context{{#use_riverpod}}, WidgetRef ref{{/use_riverpod}}) {
    {{#use_riverpod}}
    final sampleState = ref.watch(sampleProvider);
    {{/use_riverpod}}

    return Scaffold(
      appBar: AppBar(title: const Text('Sample Screen')),
      body: {{#use_riverpod}}
      sampleState.when(
        data: (viewModel) => _SampleContent(viewModel: viewModel),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
      {{/use_riverpod}}
      {{#use_cubit}}
      BlocProvider(
        create: (context) => SampleCubit()..fetchData(),
        child: BlocBuilder<SampleCubit, SampleViewModel>(
          builder: (context, state) {
            return _SampleContent(viewModel: state);
          },
        ),
      ),
      {{/use_cubit}}
      {{#use_bloc}}
      BlocProvider(
        create: (context) => SampleBloc()..add(const SampleStarted()),
        child: BlocBuilder<SampleBloc, SampleViewModel>(
          builder: (context, state) {
            return _SampleContent(viewModel: state);
          },
        ),
      ),
      {{/use_bloc}}
    );
  }
}

class _SampleContent extends StatelessWidget {
  const _SampleContent({required this.viewModel});

  final SampleViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: viewModel.isLoading
          ? const CircularProgressIndicator()
          : const Text('Sample Screen Data'),
    );
  }
}
