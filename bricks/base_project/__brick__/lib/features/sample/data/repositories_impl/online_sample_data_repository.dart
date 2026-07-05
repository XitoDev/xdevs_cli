import 'package:{{project_name.snakeCase()}}/features/sample/data/data.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/domain/domain.dart';

// Could be named SampleDataRepositoryImpl if it's the only implementation
class OnlineSampleDataRepository implements SampleDataRepository {
  OnlineSampleDataRepository([SampleDatasource? datasource])
    : datasource = datasource ?? SampleDatasource();

  final SampleDatasource datasource;

  @override
  Future<SampleData> getSampleData() async {
    final onlineData = await datasource.fetchOnlineData();
    return SampleData(data: onlineData.data);
  }
}
