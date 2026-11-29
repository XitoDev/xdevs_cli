import '../datasources/{{feature_name.snakeCase()}}_datasource.dart';
import '../../domain/entities/{{feature_name.snakeCase()}}_entity.dart';
import '../../domain/repositories/{{feature_name.snakeCase()}}_repository.dart';

class {{feature_name.pascalCase()}}RepositoryImpl
    implements {{feature_name.pascalCase()}}Repository {
  {{feature_name.pascalCase()}}RepositoryImpl({this.datasource});

  final {{feature_name.pascalCase()}}Datasource? datasource;

  @override
  Future<{{feature_name.pascalCase()}}Entity> getData() async {
    final source = datasource ?? {{feature_name.pascalCase()}}Datasource();
    final model = await source.fetchData();
    return {{feature_name.pascalCase()}}Entity(data: model.data);
  }
}
