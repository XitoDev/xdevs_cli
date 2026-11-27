import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/presentation/viewmodels/viewmodels.dart';

class SampleCubit extends Cubit<SampleViewModel> {
  SampleCubit() : super(const SampleViewModel());

  void fetchData() async {
    emit(state.copyWith(isLoading: true));
    await Future.delayed(const Duration(seconds: 1));
    emit(state.copyWith(isLoading: false));
  }
}
