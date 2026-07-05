import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:{{project_name.snakeCase()}}/features/sample/data/data.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/domain/domain.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/presentation/viewmodels/sample_viewmodel.dart';

part 'sample_provider.g.dart';

@riverpod
class Sample extends _$Sample {
  @override
  FutureOr<SampleViewModel> build() async {
    final repository = ref.read(sampleDataRepositoryProvider);
    // You can use repository data to populate the viewmodel
    // final sampleData = await repository.getSampleData();
    return const SampleViewModel();
  }
}

@riverpod
SampleDataRepository sampleDataRepository(Ref ref) {
  return OnlineSampleDataRepository();
}
