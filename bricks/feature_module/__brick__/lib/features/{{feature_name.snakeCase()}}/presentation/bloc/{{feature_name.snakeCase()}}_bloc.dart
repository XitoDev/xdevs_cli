import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/presentation/viewmodels/viewmodels.dart';

abstract class {{feature_name.pascalCase()}}Event {
  const {{feature_name.pascalCase()}}Event();
}

class {{feature_name.pascalCase()}}Started extends {{feature_name.pascalCase()}}Event {
  const {{feature_name.pascalCase()}}Started();
}

class {{feature_name.pascalCase()}}Bloc extends Bloc<{{feature_name.pascalCase()}}Event, {{feature_name.pascalCase()}}ViewModel> {
  {{feature_name.pascalCase()}}Bloc() : super(const {{feature_name.pascalCase()}}ViewModel()) {
    on<{{feature_name.pascalCase()}}Started>((event, emit) async {
      emit(state.copyWith(isLoading: true));
      await Future.delayed(const Duration(seconds: 1));
      emit(state.copyWith(isLoading: false));
    });
  }
}
