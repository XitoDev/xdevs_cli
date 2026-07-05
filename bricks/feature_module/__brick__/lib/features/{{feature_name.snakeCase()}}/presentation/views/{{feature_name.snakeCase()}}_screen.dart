import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/{{feature_name.snakeCase()}}_provider.dart';

class {{feature_name.pascalCase()}}Screen extends ConsumerWidget {
  const {{feature_name.pascalCase()}}Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch({{feature_name.camelCase()}}Provider);
    
    return Scaffold(
      appBar: AppBar(title: const Text('{{feature_name.pascalCase()}}')),
      body: Center(
        child: viewModel.isLoading 
          ? const CircularProgressIndicator() 
          : const Text('{{feature_name.pascalCase()}} Screen'),
      ),
    );
  }
}