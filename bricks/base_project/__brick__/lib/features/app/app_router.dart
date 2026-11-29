import 'package:go_router/go_router.dart';

import 'package:{{project_name.snakeCase()}}/features/sample/presentation/views/sample_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const SampleScreen()),
  ],
);
