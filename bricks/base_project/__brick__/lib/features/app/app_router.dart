import 'package:go_router/go_router.dart';

import 'package:{{project_name.snakeCase()}}/features/features_screens.dart';

final appRouter = GoRouter(
  routes: [GoRoute(path: '/', builder: (_, _) => const SampleScreen())],
);
