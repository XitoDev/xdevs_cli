import '../models/{{feature_name.snakeCase()}}_model.dart';

class {{feature_name.pascalCase()}}Datasource {
  Future<{{feature_name.pascalCase()}}Model> fetchData() async {
    return const {{feature_name.pascalCase()}}Model(
      data: '{{feature_name.pascalCase()}} data',
    );
  }
}
