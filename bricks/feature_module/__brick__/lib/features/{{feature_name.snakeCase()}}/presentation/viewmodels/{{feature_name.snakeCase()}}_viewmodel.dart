import 'package:dart_mappable/dart_mappable.dart';

part '{{feature_name.snakeCase()}}_viewmodel.mapper.dart';

@MappableClass()
class {{feature_name.pascalCase()}}ViewModel with {{feature_name.pascalCase()}}ViewModelMappable {
  const {{feature_name.pascalCase()}}ViewModel({
    this.isLoading = false,
  });

  final bool isLoading;
}
