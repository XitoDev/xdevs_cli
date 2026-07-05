import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:{{project_name.snakeCase()}}/features/sample/presentation/providers/providers.dart';

class SampleScreen extends ConsumerWidget {
  const SampleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sampleState = ref.watch(sampleProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Sample Screen')),
      body: sampleState.when(
        data: (viewModel) => Center(
          child: viewModel.isLoading
              ? const CircularProgressIndicator()
              : const Text('Sample Screen Data'),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
