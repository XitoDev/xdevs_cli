import 'package:dart_mappable/dart_mappable.dart';

part 'sample_viewmodel.mapper.dart';

@MappableClass()
class SampleViewModel with SampleViewModelMappable {
  const SampleViewModel({
    this.isLoading = false,
  });

  final bool isLoading;
}
