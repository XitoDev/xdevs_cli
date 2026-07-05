import 'package:{{project_name.snakeCase()}}/features/sample/domain/entities/sample_data.dart';

abstract class SampleDataRepository {
  Future<SampleData> getSampleData();
}
