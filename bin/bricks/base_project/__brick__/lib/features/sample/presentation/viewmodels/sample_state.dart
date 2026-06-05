import 'package:freezed_annotation/freezed_annotation.dart';

part 'sample_state.freezed.dart';
part 'sample_state.g.dart';

@freezed
abstract class SampleState with _$SampleState {
  factory SampleState({required String sampleData}) = _SampleState;

  factory SampleState.fromJson(Map<String, Object?> json) =>
      _$SampleStateFromJson(json);
}
