{{#is_riverpod}}
import 'package:dart_mappable/dart_mappable.dart';

part 'sample_viewmodel.mapper.dart';

@MappableClass()
class SampleViewModel with SampleViewModelMappable {
  const SampleViewModel({this.isLoading = false, this.message = ''});

  final bool isLoading;
  final String message;
}
{{/is_riverpod}}
{{#is_minimal_mvn}}
class SampleViewModel {
  const SampleViewModel({this.isLoading = false, this.message = ''});

  final bool isLoading;
  final String message;

  SampleViewModel copyWith({bool? isLoading, String? message}) {
    return SampleViewModel(
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
    );
  }
}
{{/is_minimal_mvn}}
