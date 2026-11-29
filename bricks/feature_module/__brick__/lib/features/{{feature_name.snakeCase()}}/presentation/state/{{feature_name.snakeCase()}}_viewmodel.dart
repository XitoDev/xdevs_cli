{{#is_riverpod}}
import 'package:dart_mappable/dart_mappable.dart';

part '{{feature_name.snakeCase()}}_viewmodel.mapper.dart';

@MappableClass()
class {{feature_name.pascalCase()}}ViewModel
    with {{feature_name.pascalCase()}}ViewModelMappable {
  const {{feature_name.pascalCase()}}ViewModel({
    this.isLoading = false,
    this.message = '',
  });

  final bool isLoading;
  final String message;
}
{{/is_riverpod}}
{{#is_minimal_mvn}}
class {{feature_name.pascalCase()}}ViewModel {
  const {{feature_name.pascalCase()}}ViewModel({
    this.isLoading = false,
    this.message = '',
  });

  final bool isLoading;
  final String message;

  {{feature_name.pascalCase()}}ViewModel copyWith({
    bool? isLoading,
    String? message,
  }) {
    return {{feature_name.pascalCase()}}ViewModel(
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
    );
  }
}
{{/is_minimal_mvn}}
