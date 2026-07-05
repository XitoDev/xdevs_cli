import 'package:{{project_name.snakeCase()}}/features/sample/data/data.dart';

class SampleDatasource {
  // Simulate fetching data from an API or database
  Future<OnlineData> fetchOnlineData() async {
    await Future<void>.delayed(
      const Duration(seconds: 2),
    ); // Simulate network delay
    return OnlineData(data: 'Made with ❤️ by XitoDev');
  }
}
