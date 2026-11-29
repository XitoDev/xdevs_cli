{{#is_riverpod}}
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:{{project_name.snakeCase()}}/features/sample/data/data.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/domain/domain.dart';

import 'sample_viewmodel.dart';

part 'sample_state.g.dart';

@riverpod
class Sample extends _$Sample {
  @override
  FutureOr<SampleViewModel> build() async {
    final useCase = ref.read(getSampleDataUseCaseProvider);
    final data = await useCase();
    return SampleViewModel(message: data.data);
  }
}

@riverpod
SampleDataRepository sampleDataRepository(Ref ref) =>
    OnlineSampleDataRepository();

@riverpod
GetSampleDataUseCase getSampleDataUseCase(Ref ref) =>
    GetSampleDataUseCase(ref.read(sampleDataRepositoryProvider));
{{/is_riverpod}}
{{#is_minimal_mvn}}
import 'dart:async';

import 'package:minimal_mvn/minimal_mvn.dart';

import 'package:{{project_name.snakeCase()}}/features/sample/data/data.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/domain/domain.dart';

import 'sample_viewmodel.dart';

class SampleNotifier extends MMNotifier<SampleViewModel> {
  SampleNotifier(this._getSampleData)
    : super(const SampleViewModel(isLoading: true)) {
    unawaited(load());
  }

  final GetSampleDataUseCase _getSampleData;

  Future<void> load() async {
    final data = await _getSampleData();
    notify(SampleViewModel(message: data.data));
  }
}

final MMManager<SampleNotifier> sampleManager = MMManager(
  () => SampleNotifier(GetSampleDataUseCase(OnlineSampleDataRepository())),
  autodispose: true,
);
{{/is_minimal_mvn}}
