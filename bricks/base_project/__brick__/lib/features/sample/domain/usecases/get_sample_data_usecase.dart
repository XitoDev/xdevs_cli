import '../entities/sample_data.dart';
import '../repositories/sample_data_repository.dart';

class GetSampleDataUseCase {
  const GetSampleDataUseCase(this._repository);

  final SampleDataRepository _repository;

  Future<SampleData> call() => _repository.getSampleData();
}
