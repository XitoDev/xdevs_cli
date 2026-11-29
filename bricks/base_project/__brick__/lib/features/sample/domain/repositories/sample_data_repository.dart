import '../entities/sample_data.dart';

abstract class SampleDataRepository {
  Future<SampleData> getSampleData();
}
