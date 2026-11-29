import '../entities/{{feature_name.snakeCase()}}_entity.dart';
import '../repositories/{{feature_name.snakeCase()}}_repository.dart';

class Get{{feature_name.pascalCase()}}DataUseCase {
  const Get{{feature_name.pascalCase()}}DataUseCase(this._repository);

  final {{feature_name.pascalCase()}}Repository _repository;

  Future<{{feature_name.pascalCase()}}Entity> call() => _repository.getData();
}
