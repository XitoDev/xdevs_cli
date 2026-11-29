import '../models/online_data.dart';

class SampleDatasource {
  Future<OnlineData> fetchOnlineData() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return const OnlineData(data: 'Made with xdevs_cli');
  }
}
