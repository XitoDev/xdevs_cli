import '../datasources/sample_datasource.dart';
import '../../domain/entities/sample_data.dart';
import '../../domain/repositories/sample_data_repository.dart';

class OnlineSampleDataRepository implements SampleDataRepository {
  OnlineSampleDataRepository({SampleDatasource? datasource})
    : _datasource = datasource ?? SampleDatasource();

  final SampleDatasource _datasource;

  @override
  Future<SampleData> getSampleData() async {
    final onlineData = await _datasource.fetchOnlineData();
    return SampleData(data: onlineData.data);
  }
}
