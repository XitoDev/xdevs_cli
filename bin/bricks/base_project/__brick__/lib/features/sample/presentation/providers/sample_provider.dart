import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:{{project_name.snakeCase()}}/features/sample/data/data.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/domain/domain.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/presentation/viewmodels/sample_state.dart';

part 'sample_provider.g.dart';

@riverpod
class Sample extends _$Sample {
  @override
  FutureOr<SampleState> build() async {
    final repository = ref.read(sampleDataRepositoryProvider);
    final sampleData = await repository.getSampleData();
    return SampleState(sampleData: sampleData.data);
  }
}

@riverpod
SampleDataRepository sampleDataRepository(Ref ref) {
  return OnlineSampleDataRepository();
}
